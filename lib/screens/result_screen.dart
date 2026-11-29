import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/disease_result.dart';
import '../providers/voice_language_provider.dart';
import '../services/api_service.dart';
import '../services/tts_service.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/result_card.dart';
import '../widgets/severity_badge.dart';
import 'voice_language_screen.dart';

class ResultScreen extends StatefulWidget {
  final DiseaseResult result;

  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final TtsService _ttsService = TtsService();
  bool _hasAutoPlayed = false;
  Timer? _autoPlayTimer;
  bool _showHeatmap = false;
  bool _feedbackSubmitted = false;
  bool _feedbackAccurate = true;
  bool _isSubmittingFeedback = false;

  @override
  void initState() {
    super.initState();

    _ttsService.onErrorCallback = (String message) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppTheme.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    };

    // Auto-play voice explanation once after 800ms delay on initial screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoPlayTimer = Timer(const Duration(milliseconds: 800), () {
        if (mounted && !_hasAutoPlayed) {
          _hasAutoPlayed = true;
          _speakCurrentVoice();
        }
      });
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    // Stop active speech before leaving the page
    _ttsService.stop();
    _ttsService.onErrorCallback = null;
    super.dispose();
  }

  void _speakCurrentVoice() {
    final voiceLang = Provider.of<VoiceLanguageProvider>(context, listen: false).voiceLanguage;
    final textToSpeak = widget.result.voiceTextFor(voiceLang);
    _ttsService.speak(textToSpeak, voiceLang);
  }

  void _stopSpeaking() {
    _ttsService.stop();
  }

  void _shareResult() {
    final text = '''
Crop Doctor Diagnostic Report:
Crop Disease: ${widget.result.englishName}
Confidence: ${widget.result.confidence.toStringAsFixed(1)}%
Severity: ${widget.result.severity.toUpperCase()}

Symptoms:
${widget.result.englishSymptoms}

Treatment:
${widget.result.englishSolution}

Prevention Tips:
${widget.result.englishPrevention.map((p) => '- $p').join('\n')}

Disclaimer: ${AppConstants.disclaimerText}
''';

    if (widget.result.imagePath.isNotEmpty && File(widget.result.imagePath).existsSync()) {
      // ignore: deprecated_member_use
      Share.shareXFiles(
        [XFile(widget.result.imagePath)],
        text: text,
        subject: 'Crop Doctor Result: ${widget.result.englishName}',
      );
    } else {
      // ignore: deprecated_member_use
      Share.share(
        text,
        subject: 'Crop Doctor Result: ${widget.result.englishName}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final voiceProvider = Provider.of<VoiceLanguageProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _ttsService.stop();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            tooltip: 'Share Report',
            icon: const Icon(Icons.share_outlined),
            onPressed: _shareResult,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Photo and Diagnosis Card
              _buildDiagnosisCard(widget.result),
              const SizedBox(height: 16),

              // 2. Symptoms Card (Light blue tint)
              ResultCard(
                title: 'Symptoms',
                icon: Icons.search_rounded,
                tintColor: const Color(0xFFE1F5FE), // Light blue
                iconColor: const Color(0xFF0288D1),
                content: widget.result.englishSymptoms,
              ),
              const SizedBox(height: 14),

              // 3. Treatment Card (Light green tint)
              ResultCard(
                title: 'Treatment',
                icon: Icons.healing_rounded,
                tintColor: const Color(0xFFE8F5E9), // Light green
                iconColor: const Color(0xFF2E7D32),
                content: widget.result.englishSolution,
              ),
              const SizedBox(height: 14),

              // 4. Prevention Tips Card
              ResultCard(
                title: 'Prevention Tips',
                icon: Icons.shield_outlined,
                tintColor: const Color(0xFFFFF8E1), // Light amber tint
                iconColor: const Color(0xFFF57F17),
                bulletPoints: widget.result.englishPrevention,
              ),
              const SizedBox(height: 16),

              // 5. Differential Diagnosis & Model Uncertainty Card
              if (widget.result.topPredictions.isNotEmpty) ...[
                _buildDifferentialCard(widget.result),
                const SizedBox(height: 16),
              ],

              // 6. Voice Controls Card
              _buildVoiceControlsCard(voiceProvider),
              const SizedBox(height: 16),

              // 7. Human-in-the-Loop Feedback Card
              _buildFeedbackCard(widget.result),
              const SizedBox(height: 16),

              // 8. Scan Again Button
              OutlinedButton.icon(
                onPressed: () {
                  _ttsService.stop();
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Scan Again'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary, width: 2),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Advisory Disclaimer
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 18, color: Colors.grey.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppConstants.disclaimerText,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiagnosisCard(DiseaseResult result) {
    final imageFile = File(result.imagePath);
    final bool hasImage = result.imagePath.isNotEmpty && imageFile.existsSync();
    final bool hasHeatmap = result.gradCamBase64 != null && result.gradCamBase64!.isNotEmpty;

    Widget visualWidget;
    if (_showHeatmap && hasHeatmap) {
      try {
        visualWidget = Image.memory(
          base64Decode(result.gradCamBase64!),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
        );
      } catch (_) {
        visualWidget = _buildPlaceholderImage();
      }
    } else if (hasImage) {
      visualWidget = Image.file(
        imageFile,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
      );
    } else {
      visualWidget = _buildPlaceholderImage();
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Analyzed Image full width, 220px high, rounded
          Stack(
            children: [
              Container(
                height: 220,
                width: double.infinity,
                color: Colors.grey.shade200,
                child: visualWidget,
              ),

              if (hasHeatmap)
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildViewToggleChip(
                          label: 'Original',
                          selected: !_showHeatmap,
                          onTap: () => setState(() => _showHeatmap = false),
                        ),
                        _buildViewToggleChip(
                          label: 'AI Heatmap',
                          selected: _showHeatmap,
                          onTap: () => setState(() => _showHeatmap = true),
                        ),
                      ],
                    ),
                  ),
                ),

              // Bottom right confidence badge overlay
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${result.confidence.toStringAsFixed(1)}% confidence',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          if (hasHeatmap && _showHeatmap)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: const Color(0xFF1B5E20).withValues(alpha: 0.08),
              child: Row(
                children: [
                  const Text(
                    'Low Focus',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Colors.blue),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: const LinearGradient(
                          colors: [Colors.blue, Colors.cyan, Colors.yellow, Colors.red],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Disease Focus',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Colors.red),
                  ),
                  if (result.xaiMethod != null) ...[
                    const SizedBox(width: 10),
                    Text(
                      result.xaiMethod!,
                      style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700),
                    ),
                  ],
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // English Name in large bold dark green
                Text(
                  result.englishName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    SeverityBadge(severity: result.severity),
                    const Spacer(),
                    if (result.inferenceTimeMs != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Text(
                          '${result.inferenceTimeMs!.toStringAsFixed(0)} ms',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ),
                    Text(
                      'Confidence: ${result.confidence.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),

                if (result.infectedAreaPercent != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Infected Leaf Area: ${result.infectedAreaPercent!.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                            if (result.severityStage != null)
                              Text(
                                result.severityStage!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (result.infectedAreaPercent! / 100.0).clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: Colors.grey.shade200,
                            color: result.infectedAreaPercent! >= 40
                                ? AppTheme.error
                                : (result.infectedAreaPercent! >= 15
                                    ? Colors.orange.shade700
                                    : AppTheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggleChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _buildDifferentialCard(DiseaseResult result) {
    final certainty = result.certaintyLevel ?? 'High Certainty';
    final isHighCertainty = certainty.toLowerCase().contains('high');
    final certaintyColor = isHighCertainty ? const Color(0xFF2E7D32) : Colors.orange.shade800;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: AppTheme.primary, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Top-3 Differential Diagnosis',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: certaintyColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  certainty,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: certaintyColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...result.topPredictions.take(3).map((pred) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          pred.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${pred.confidence.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (pred.confidence / 100.0).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: Colors.grey.shade200,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            );
          }),

          if (result.uncertaintyEntropy != null)
            Text(
              'Model Uncertainty (Entropy): ${result.uncertaintyEntropy!.toStringAsFixed(3)}'
              '${result.confidenceMargin != null ? ' • Margin: ${result.confidenceMargin!.toStringAsFixed(1)}%' : ''}',
              style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
            ),
        ],
      ),
    );
  }

  Widget _buildFeedbackCard(DiseaseResult result) {
    if (_feedbackSubmitted) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.primaryLight),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: AppTheme.primaryDark),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _feedbackAccurate
                    ? 'Thank you! Verified accurate for active learning.'
                    : 'Thank you! Issue flagged for model improvement.',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Help Improve AI Accuracy',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Was this diagnosis accurate?',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSubmittingFeedback
                      ? null
                      : () => _submitUserFeedback(result: result, isAccurate: true),
                  icon: const Icon(Icons.thumb_up_alt_outlined, size: 16),
                  label: const Text('Yes, Accurate'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryDark,
                    side: const BorderSide(color: AppTheme.primary),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSubmittingFeedback ? null : () => _openReportDialog(result),
                  icon: const Icon(Icons.flag_outlined, size: 16),
                  label: const Text('Report Issue'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.error,
                    side: const BorderSide(color: AppTheme.error),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _submitUserFeedback({
    required DiseaseResult result,
    required bool isAccurate,
    String? correctedDisease,
    String? notes,
  }) async {
    setState(() => _isSubmittingFeedback = true);
    await ApiService.submitFeedback(
      diseaseKey: result.diseaseKey,
      confidence: result.confidence,
      isAccurate: isAccurate,
      correctedDisease: correctedDisease,
      notes: notes,
    );
    if (!mounted) return;
    setState(() {
      _isSubmittingFeedback = false;
      _feedbackSubmitted = true;
      _feedbackAccurate = isAccurate;
    });
  }

  Future<void> _openReportDialog(DiseaseResult result) async {
    final diseaseController = TextEditingController();
    final notesController = TextEditingController();
    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Report Incorrect Prediction', style: TextStyle(fontSize: 17)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: diseaseController,
                decoration: const InputDecoration(
                  labelText: 'Expected Crop / Disease (optional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Field notes (optional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primary),
              onPressed: () {
                final expected = diseaseController.text;
                final notes = notesController.text;
                Navigator.pop(dialogCtx);
                _submitUserFeedback(
                  result: result,
                  isAccurate: false,
                  correctedDisease: expected,
                  notes: notes,
                );
              },
              child: const Text('Submit Feedback'),
            ),
          ],
        );
      },
    );
    diseaseController.dispose();
    notesController.dispose();
  }

  Widget _buildPlaceholderImage() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.eco_outlined, size: 60, color: AppTheme.primary.withValues(alpha: 0.4)),
          const SizedBox(height: 8),
          Text(
            'Crop Leaf Image',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceControlsCard(VoiceLanguageProvider voiceProvider) {
    final buttonLabel = switch (voiceProvider.voiceLanguage) {
      AppConstants.langTamil => 'Listen in Tamil',
      AppConstants.langSinhala => 'Listen in Sinhala',
      _ => 'Listen in English',
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryLight, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Audio Explanation',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Outlined voice selector button e.g. "Voice: Tamil"
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryDark,
                  side: const BorderSide(color: AppTheme.primaryLight, width: 1.2),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.settings_voice, size: 16, color: AppTheme.primary),
                label: Text(
                  'Voice: ${voiceProvider.displayName}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                onPressed: () {
                  VoiceLanguageScreen.showAsBottomSheet(context);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Speaking state notifier
          ValueListenableBuilder<bool>(
            valueListenable: _ttsService.isSpeakingNotifier,
            builder: (context, isSpeaking, child) {
              if (isSpeaking) {
                return Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.primary),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Speaking (${voiceProvider.displayName})...',
                              style: const TextStyle(
                                color: AppTheme.primaryDark,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: _stopSpeaking,
                      icon: const Icon(Icons.stop, color: Colors.white),
                      label: const Text('Stop'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.error,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(90, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                );
              }

              // Prominent green TTS button
              return ElevatedButton.icon(
                onPressed: _speakCurrentVoice,
                icon: const Icon(Icons.volume_up, size: 22),
                label: Text(
                  buttonLabel,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
