import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/disease_translations.dart';
import '../models/disease_result.dart';
import '../models/weather_risk.dart';
import '../utils/constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  // Configured via compile-time flag: --dart-define=API_BASE_URL=https://...
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Get current API base URL, supporting dynamic override from settings
  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final customUrl = prefs.getString(AppConstants.prefsApiUrlKey);
    if (customUrl != null && customUrl.trim().isNotEmpty) {
      return customUrl.trim();
    }
    if (_envBaseUrl.isNotEmpty) {
      if (_envBaseUrl.contains('localhost') && Platform.isAndroid) {
        return AppConstants.defaultBaseUrl;
      }
      return _envBaseUrl;
    }
    try {
      if (Platform.isAndroid) {
        return AppConstants.defaultBaseUrl;
      }
    } catch (_) {}
    return AppConstants.localDesktopBaseUrl;
  }

  /// Sets custom API base URL for testing / deployment
  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      await prefs.remove(AppConstants.prefsApiUrlKey);
    } else {
      await prefs.setString(AppConstants.prefsApiUrlKey, trimmed);
    }
  }

  /// Sends image file to FastAPI `/predict` endpoint via multipart POST
  static Future<DiseaseResult> predictDisease(
    File imageFile, {
    String? voiceLanguage,
  }) async {
    // 1. File existence check
    if (!await imageFile.exists()) {
      throw ApiException(AppConstants.errInvalidImage);
    }

    // 2. Validate file size (under 2MB)
    final fileSize = await imageFile.length();
    if (fileSize > AppConstants.maxImageBytes) {
      throw ApiException(AppConstants.errOversizedImage);
    }

    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/predict');

    try {
      final request = http.MultipartRequest('POST', uri);

      // Determine MIME type
      final ext = imageFile.path.split('.').last.toLowerCase();
      MediaType mediaType = MediaType('image', 'jpeg');
      if (ext == 'png') {
        mediaType = MediaType('image', 'png');
      } else if (ext == 'webp') {
        mediaType = MediaType('image', 'webp');
      }

      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        contentType: mediaType,
      );
      request.files.add(multipartFile);

      // Send optional voice language preference (TTS only, response UI is English)
      if (voiceLanguage != null) {
        request.fields['voice_language'] = voiceLanguage;
      }

      // Send with 30s timeout
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw ApiException(AppConstants.errTimeout);
        },
      );

      final responseBody = await streamedResponse.stream.bytesToString();
      final statusCode = streamedResponse.statusCode;

      if (statusCode >= 200 && statusCode < 300) {
        final decoded = json.decode(responseBody);
        if (decoded is! Map<String, dynamic>) {
          throw ApiException(AppConstants.errAnalysisFailed);
        }

        final result = DiseaseResult.fromJson(
          decoded,
          fallbackImagePath: imageFile.path,
        );

        if (result.confidence < AppConstants.minConfidenceThreshold) {
          throw ApiException(AppConstants.errLowConfidence);
        }

        return result;
      } else if (statusCode == 400 || statusCode == 422) {
        try {
          final errorJson = json.decode(responseBody);
          final detail = errorJson is Map ? errorJson['detail']?.toString() : null;
          if (detail != null &&
              (detail.toLowerCase().contains('no crop') ||
                  detail.toLowerCase().contains('no plant') ||
                  detail.toLowerCase().contains('leaf or fruit'))) {
            throw ApiException(AppConstants.errNonPlantImage, statusCode);
          }
        } catch (e) {
          if (e is ApiException) rethrow;
        }
        throw ApiException(AppConstants.errInvalidImage, statusCode);
      } else if (statusCode == 413) {
        throw ApiException(AppConstants.errOversizedImage, statusCode);
      } else {
        throw ApiException(AppConstants.errAnalysisFailed, statusCode);
      }
    } on SocketException {
      // If server is not reachable, check if we should offer offline mock fallback for local testing
      throw ApiException(AppConstants.errNoInternet);
    } on TimeoutException {
      throw ApiException(AppConstants.errTimeout);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(AppConstants.errAnalysisFailed);
    }
  }

  /// Evaluates local image bytes to detect botanical tissue presence
  /// before proceeding with offline simulation.
  static Future<bool> isLikelyPlantImage(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 64,
        targetHeight: 64,
      );
      final frame = await codec.getNextFrame();
      final byteData = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) return true;
      final data = byteData.buffer.asUint8List();

      int botanicalPixels = 0;
      final totalPixels = data.length ~/ 4;

      for (int i = 0; i < data.length; i += 4) {
        final r = data[i];
        final g = data[i + 1];
        final b = data[i + 2];

        // Green leaf (chlorophyll): G > R and G > B with minimum saturation
        final isGreen = g > 45 && g > (r * 1.05) && g > (b * 1.08) && (2 * g - r - b) > 15;
        // Chlorosis yellow: R and G high, B significantly lower
        final isYellow = r > 90 && g > 80 && b < (r < g ? r : g) * 0.75 && (r - g).abs() < 50;
        // Red fruit: R high, G and B low
        final isFruit = r > 130 && g < 100 && b < 100 && (r - g) > 60;

        if (isGreen || isYellow || isFruit) {
          botanicalPixels++;
        }
      }

      final ratio = botanicalPixels / totalPixels;
      return ratio >= 0.10;
    } catch (_) {
      // Allow fallback if UI codec cannot be instantiated in test harness
      return true;
    }
  }

  /// Offline local diagnostic predictor for demonstration or connectivity fallback
  static Future<DiseaseResult> offlinePredict(File imageFile) async {
    await Future.delayed(const Duration(milliseconds: 1200));

    // Validate that offline photo is also a plant (rejects furniture/tables offline)
    final isPlant = await isLikelyPlantImage(imageFile);
    if (!isPlant) {
      throw ApiException(AppConstants.errNonPlantImage, 400);
    }

    // Choose sample disease deterministically based on file length
    final keys = kDiseaseData.keys.toList();
    final fileSize = await imageFile.length();
    final primaryIdx = fileSize % keys.length;
    final selectedKey = keys[primaryIdx];
    final data = kDiseaseData[selectedKey]!;
    final secondKey = keys[(primaryIdx + 1) % keys.length];
    final thirdKey = keys[(primaryIdx + 2) % keys.length];
    final secondData = kDiseaseData[secondKey]!;
    final thirdData = kDiseaseData[thirdKey]!;

    final isHealthy = selectedKey.toLowerCase().contains('healthy');
    final severity = data['severity'] as String;
    final double infectedArea = isHealthy
        ? 0.0
        : (severity == 'high' ? 42.5 : (severity == 'medium' ? 21.8 : 9.4));
    final String severityStage = isHealthy
        ? 'Healthy Foliage'
        : (severity == 'high'
            ? 'Stage 3 — Severe'
            : (severity == 'medium' ? 'Stage 2 — Moderate' : 'Stage 1 — Early / Mild'));

    return DiseaseResult(
      diseaseKey: selectedKey,
      confidence: 91.4,
      severity: severity,
      englishName: data['en_name'] as String,
      englishSymptoms: data['en_symptoms'] as String,
      englishSolution: data['en_solution'] as String,
      englishPrevention: List<String>.from(data['en_prevention'] as List),
      englishVoiceText: data['en_voice'] as String,
      tamilVoiceText: data['ta_voice'] as String,
      sinhalaVoiceText: data['si_voice'] as String,
      scannedAt: DateTime.now(),
      imagePath: imageFile.path,
      infectedAreaPercent: infectedArea,
      severityStage: severityStage,
      topPredictions: [
        TopPrediction(
          diseaseKey: selectedKey,
          name: data['en_name'] as String,
          confidence: 91.4,
        ),
        TopPrediction(
          diseaseKey: secondKey,
          name: secondData['en_name'] as String,
          confidence: 6.1,
        ),
        TopPrediction(
          diseaseKey: thirdKey,
          name: thirdData['en_name'] as String,
          confidence: 2.5,
        ),
      ],
      xaiMethod: 'On-Device Offline Preview',
      uncertaintyEntropy: 0.142,
      confidenceMargin: 85.3,
      certaintyLevel: 'High Certainty',
      inferenceTimeMs: 38.0,
    );
  }

  /// Fetches Weather-Aware Crop Disease Outbreak Risk from backend or direct Open-Meteo API
  static Future<WeatherRisk> fetchWeatherRisk({
    String region = 'Kandy',
    double? lat,
    double? lon,
    bool isCurrentLocation = false,
  }) async {
    final fallbackMeta = WeatherRisk.regionMeta[region] ?? WeatherRisk.regionMeta['Kandy']!;
    final targetLat = lat ?? fallbackMeta.lat;
    final targetLon = lon ?? fallbackMeta.lon;

    try {
      final baseUrl = await getBaseUrl();
      final queryParams = <String, String>{'region': region};
      if (lat != null && lon != null) {
        queryParams['lat'] = lat.toStringAsFixed(4);
        queryParams['lon'] = lon.toStringAsFixed(4);
      }
      final uri = Uri.parse('$baseUrl/weather-risk').replace(queryParameters: queryParams);
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) {
          return WeatherRisk.fromJson(
            decoded,
            isCurrentLocation: isCurrentLocation,
            updatedAt: DateTime.now(),
          ).copyWith(
            latitude: targetLat,
            longitude: targetLon,
          );
        }
      }
    } catch (_) {
      // Fall through to direct Open-Meteo lookup
    }

    try {
      final openMeteoUri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$targetLat&longitude=$targetLon'
        '&current=temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m',
      );
      final resp = await http.get(openMeteoUri).timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final body = json.decode(resp.body);
        final current = body is Map ? body['current'] : null;
        if (current is Map) {
          return WeatherRisk.computeFromMetrics(
            region: region,
            latitude: targetLat,
            longitude: targetLon,
            tempC: (current['temperature_2m'] as num?)?.toDouble() ?? fallbackMeta.temp,
            humidityPct: (current['relative_humidity_2m'] as num?)?.toDouble() ?? fallbackMeta.hum,
            precipMm: (current['precipitation'] as num?)?.toDouble() ?? fallbackMeta.rain,
            windKmh: (current['wind_speed_10m'] as num?)?.toDouble() ?? fallbackMeta.wind,
            isLive: true,
            isCurrentLocation: isCurrentLocation,
          );
        }
      }
    } catch (_) {}

    return WeatherRisk.offlineFallback(
      region,
      latitude: targetLat,
      longitude: targetLon,
      isCurrentLocation: isCurrentLocation,
    );
  }

  /// Submits human-in-the-loop feedback to the backend retraining queue
  static Future<bool> submitFeedback({
    required String diseaseKey,
    required double confidence,
    required bool isAccurate,
    String? correctedDisease,
    String? notes,
  }) async {
    try {
      final baseUrl = await getBaseUrl();
      final uri = Uri.parse('$baseUrl/feedback');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'disease_key': diseaseKey,
              'confidence': confidence,
              'is_accurate': isAccurate,
              if (correctedDisease != null && correctedDisease.trim().isNotEmpty)
                'corrected_disease': correctedDisease.trim(),
              if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
            }),
          )
          .timeout(const Duration(seconds: 6));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
