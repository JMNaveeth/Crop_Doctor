import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../models/weather_risk.dart';
import '../providers/scan_provider.dart';
import '../providers/voice_language_provider.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import 'history_screen.dart';
import 'result_screen.dart';
import 'voice_language_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedRegion = 'Kandy';
  bool _useCurrentLocation = false;
  double? _currentLat;
  double? _currentLon;
  String? _currentPlaceName;
  WeatherRisk? _weatherRisk;
  bool _isLoadingWeather = false;

  @override
  void initState() {
    super.initState();
    _loadWeatherRisk(_selectedRegion);
  }

  Future<void> _loadWeatherRisk(String region) async {
    if (!mounted) return;
    setState(() {
      _isLoadingWeather = true;
    });
    final risk = await ApiService.fetchWeatherRisk(
      region: _useCurrentLocation ? (_currentPlaceName ?? 'My Location') : region,
      lat: _useCurrentLocation ? _currentLat : null,
      lon: _useCurrentLocation ? _currentLon : null,
      isCurrentLocation: _useCurrentLocation,
    );
    if (!mounted) return;
    setState(() {
      _weatherRisk = risk;
      _isLoadingWeather = false;
    });
  }

  Future<void> _enableCurrentLocation() async {
    if (!mounted) return;
    setState(() {
      _isLoadingWeather = true;
    });

    final loc = await LocationService.getCurrentLocation();
    if (!mounted) return;

    if (loc.status == LocationFetchStatus.success &&
        loc.latitude != null &&
        loc.longitude != null) {
      setState(() {
        _useCurrentLocation = true;
        _currentLat = loc.latitude;
        _currentLon = loc.longitude;
        _currentPlaceName = loc.placeName;
      });
      final risk = await ApiService.fetchWeatherRisk(
        region: loc.placeName,
        lat: loc.latitude,
        lon: loc.longitude,
        isCurrentLocation: true,
      );
      if (!mounted) return;
      setState(() {
        _weatherRisk = risk;
        _isLoadingWeather = false;
      });
      return;
    }

    setState(() {
      _isLoadingWeather = false;
    });

    if (loc.status == LocationFetchStatus.serviceDisabled) {
      _showLocationEnableDialog(
        title: 'Location Services Disabled',
        message:
            'Please turn on GPS / Location on your device to get live weather and disease outbreak risk for your exact location.',
        actionLabel: 'Turn On Location',
        onAction: () => LocationService.openLocationSettings(),
      );
    } else if (loc.status == LocationFetchStatus.permissionDeniedForever) {
      _showLocationEnableDialog(
        title: 'Location Permission Needed',
        message:
            'Location permission is disabled for Crop Doctor. Open App Settings to allow location access while using the app.',
        actionLabel: 'Open App Settings',
        onAction: () => LocationService.openPermissionSettings(),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.errorMessage ?? 'Unable to detect your current location.'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _disableCurrentLocation() {
    setState(() {
      _useCurrentLocation = false;
    });
    _loadWeatherRisk(_selectedRegion);
  }

  void _showLocationEnableDialog({
    required String title,
    required String message,
    required String actionLabel,
    required Future<void> Function() onAction,
  }) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          icon: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.location_on_outlined, color: AppTheme.primary, size: 32),
          ),
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primary),
              onPressed: () async {
                Navigator.pop(dialogCtx);
                await onAction();
              },
              icon: const Icon(Icons.settings_outlined, size: 17),
              label: Text(actionLabel),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleImageSelection(ImageSource source) async {
    final scanProvider = Provider.of<ScanProvider>(context, listen: false);
    final voiceProvider = Provider.of<VoiceLanguageProvider>(context, listen: false);

    final result = await scanProvider.pickAndScanImage(
      source: source,
      voiceLanguage: voiceProvider.voiceLanguage,
      context: context,
    );

    if (!mounted) return;

    if (result != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(result: result),
        ),
      );
    } else if (scanProvider.errorMessage != null) {
      final msg = scanProvider.errorMessage!;
      scanProvider.clearError();

      if (msg == AppConstants.errNonPlantImage) {
        _showNonPlantDialog(context, source);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _showNonPlantDialog(BuildContext context, ImageSource originalSource) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.filter_vintage_outlined,
              color: Colors.amber,
              size: 40,
            ),
          ),
          title: const Text(
            'No Plant Leaf Detected',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryDark,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'The AI analyzed your photo and could not detect a valid crop leaf, stem, or fruit.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.4),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ensure you take a well-lit photo focused on a crop leaf rather than furniture, people, or background objects.',
                        style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.pop(dialogCtx);
                _handleImageSelection(originalSource);
              },
              icon: const Icon(Icons.camera_alt_outlined, size: 18),
              label: const Text('Retake Photo'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ScanProvider>(
      builder: (context, scanProvider, child) {
        return PopScope(
          // Disable back navigation while actively analyzing
          canPop: !scanProvider.isAnalyzing,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF2E7D32),
              title: const Text('Crop Doctor'),
              actions: [
                IconButton(
                  tooltip: 'Voice Explanation Language',
                  icon: const Icon(Icons.record_voice_over_outlined),
                  onPressed: scanProvider.isAnalyzing
                      ? null
                      : () {
                          VoiceLanguageScreen.showAsBottomSheet(context);
                        },
                ),
                IconButton(
                  tooltip: 'Scan History',
                  icon: const Icon(Icons.history_outlined),
                  onPressed: scanProvider.isAnalyzing
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HistoryScreen(),
                            ),
                          );
                        },
                ),
                IconButton(
                  tooltip: 'Server Settings',
                  icon: const Icon(Icons.settings_ethernet_outlined),
                  onPressed: scanProvider.isAnalyzing
                      ? null
                      : () => _showServerSettingsDialog(context),
                ),
              ],
            ),
            body: Stack(
              children: [
                // Scrollable main body
                SafeArea(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Hero Banner with green gradient & rounded lower corners
                        _buildHeroBanner(),
                        const SizedBox(height: 20),

                        // Current Voice Language Indicator Pill
                        _buildVoiceStatusPill(),
                        const SizedBox(height: 20),

                        // 2. Image Source Buttons (Camera & Gallery)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildSourceCard(
                                  title: 'Camera',
                                  subtitle: 'Snap live leaf',
                                  icon: Icons.camera_alt_rounded,
                                  onTap: () => _handleImageSelection(ImageSource.camera),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildSourceCard(
                                  title: 'Gallery',
                                  subtitle: 'Choose photo',
                                  icon: Icons.photo_library_rounded,
                                  onTap: () => _handleImageSelection(ImageSource.gallery),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Proactive Weather-Aware Outbreak Risk Monitor
                        _buildWeatherRiskCard(),
                        const SizedBox(height: 28),

                        // 3. Supported Crops
                        _buildSupportedCrops(),
                        const SizedBox(height: 28),

                        // 4. How It Works
                        _buildHowItWorks(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),

                // Blocking Loading Overlay during active analysis
                if (scanProvider.isAnalyzing) _buildLoadingOverlay(scanProvider.analysisSeconds),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      child: Column(
        children: [
          // Looping plant/leaf Lottie animation (~150px high)
          SizedBox(
            height: 150,
            child: Lottie.asset(
              'assets/animations/plant_leaf.json',
              repeat: true,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  child: const Icon(
                    Icons.spa_rounded,
                    size: 60,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          const Text(
            'Take a photo of your crop leaf',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            'Instantly detect plant diseases, view symptoms, and get treatment & prevention tips.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceStatusPill() {
    return Consumer<VoiceLanguageProvider>(
      builder: (context, voiceProvider, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.primaryLight, width: 1.2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.record_voice_over_outlined, color: AppTheme.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Voice Explanation Language',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${voiceProvider.displayName} (Spoken only)',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => VoiceLanguageScreen.showAsBottomSheet(context),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  ),
                  child: const Text('Change', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSourceCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.15), width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppTheme.primaryDark, size: 28),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherRiskCard() {
    final risk = _weatherRisk ?? WeatherRisk.offlineFallback(_selectedRegion);
    final Color riskColor;
    final Color riskBg;
    final String riskLabel;

    switch (risk.overallRisk.toLowerCase()) {
      case 'high':
        riskColor = const Color(0xFFC62828);
        riskBg = const Color(0xFFFFEBEE);
        riskLabel = 'HIGH RISK';
        break;
      case 'medium':
        riskColor = const Color(0xFFEF6C00);
        riskBg = const Color(0xFFFFF3E0);
        riskLabel = 'MODERATE RISK';
        break;
      default:
        riskColor = const Color(0xFF2E7D32);
        riskBg = const Color(0xFFE8F5E9);
        riskLabel = 'LOW RISK';
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        key: const Key('weather_risk_card'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: riskColor.withValues(alpha: 0.3), width: 1.4),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: riskBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.thunderstorm_outlined, color: riskColor, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Outbreak Risk Monitor',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      if (risk.latitude != null && risk.longitude != null)
                        Text(
                          '${risk.region} (${risk.latitude!.toStringAsFixed(2)}°N, ${risk.longitude!.toStringAsFixed(2)}°E)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh Weather Risk',
                  visualDensity: VisualDensity.compact,
                  icon: _isLoadingWeather
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 18, color: AppTheme.primary),
                  onPressed: _isLoadingWeather
                      ? null
                      : () => _useCurrentLocation
                          ? _enableCurrentLocation()
                          : _loadWeatherRisk(_selectedRegion),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Location Source Controls: GPS Current Location vs Manual District
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                InkWell(
                  key: const Key('use_current_location_btn'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: _isLoadingWeather
                      ? null
                      : () {
                          if (_useCurrentLocation) {
                            _disableCurrentLocation();
                          } else {
                            _enableCurrentLocation();
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _useCurrentLocation
                          ? AppTheme.primary
                          : AppTheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: _useCurrentLocation ? 1.0 : 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _useCurrentLocation ? Icons.gps_fixed : Icons.my_location,
                          size: 14,
                          color: _useCurrentLocation ? Colors.white : AppTheme.primaryDark,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _useCurrentLocation
                              ? 'GPS: ${_currentPlaceName ?? risk.region}'
                              : 'Use My Location',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _useCurrentLocation ? Colors.white : AppTheme.primaryDark,
                          ),
                        ),
                        if (_useCurrentLocation) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.close, size: 13, color: Colors.white70),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!_useCurrentLocation)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedRegion,
                        isDense: true,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryDark,
                        ),
                        items: kSriLankaRegions
                            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null && val != _selectedRegion) {
                            setState(() => _selectedRegion = val);
                            _loadWeatherRisk(val);
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: riskBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$riskLabel (${risk.riskScore}/100)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: riskColor,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    risk.isLiveWeather
                        ? 'Live Weather${risk.updatedAt != null ? ' • ${DateFormat('h:mm a').format(risk.updatedAt!)}' : ''}'
                        : 'Seasonal Baseline',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                _buildWeatherMetricChip(Icons.thermostat_outlined, '${risk.temperatureC.toStringAsFixed(1)}°C'),
                const SizedBox(width: 8),
                _buildWeatherMetricChip(Icons.water_drop_outlined, '${risk.humidityPct.toStringAsFixed(0)}% RH'),
                const SizedBox(width: 8),
                _buildWeatherMetricChip(Icons.umbrella_outlined, '${risk.precipitationMm.toStringAsFixed(1)} mm'),
              ],
            ),
            const SizedBox(height: 10),

            Text(
              risk.primaryThreat,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: riskColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              risk.preventiveAdvisory,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: risk.highRiskDiseases
                  .map(
                    (d) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: riskBg.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: riskColor.withValues(alpha: 0.25)),
                      ),
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: riskColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherMetricChip(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: AppTheme.primaryDark),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportedCrops() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Supported Crops',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryDark,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: AppConstants.supportedCrops.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final crop = AppConstants.supportedCrops[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.primaryLight, width: 1.5),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.eco_outlined, size: 16, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      crop,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHowItWorks() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How It Works',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildStepItem(
                  number: '1',
                  title: 'Take a Photo',
                  subtitle: 'Capture clear leaf',
                  icon: Icons.camera_alt_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStepItem(
                  number: '2',
                  title: 'AI Analysis',
                  subtitle: 'Instant diagnosis',
                  icon: Icons.psychology_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStepItem(
                  number: '3',
                  title: 'Get Results',
                  subtitle: 'Cure & voice guide',
                  icon: Icons.health_and_safety_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required String number,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppTheme.primaryLight.withValues(alpha: 0.3),
            child: Icon(icon, size: 20, color: AppTheme.primaryDark),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay(int seconds) {
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Scanner / Analysis Lottie Animation
              SizedBox(
                width: 140,
                height: 140,
                child: Lottie.asset(
                  'assets/animations/analyzing.json',
                  repeat: true,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        strokeWidth: 4,
                        color: AppTheme.primary,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Analyzing your crop...',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Detecting plant conditions ($seconds s)',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 16),
              const LinearProgressIndicator(
                backgroundColor: AppTheme.primaryLight,
                color: AppTheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showServerSettingsDialog(BuildContext context) async {
    final currentUrl = await ApiService.getBaseUrl();
    final controller = TextEditingController(text: currentUrl);

    if (!context.mounted) return;

    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.dns_outlined, color: AppTheme.primary),
              SizedBox(width: 8),
              Text('Server Settings', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter Backend API Base URL:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'http://10.0.2.2:8000',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tips:\n• Emulator: http://10.0.2.2:8000\n• Physical Phone: http://<PC-IP>:8000\n• Windows/Web: http://localhost:8000',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                  height: 1.3,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await ApiService.setBaseUrl('');
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: const Text('Reset'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primary),
              onPressed: () async {
                await ApiService.setBaseUrl(controller.text.trim());
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
