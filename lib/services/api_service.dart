import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/disease_translations.dart';
import '../models/disease_result.dart';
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
    final selectedKey = keys[fileSize % keys.length];
    final data = kDiseaseData[selectedKey]!;

    return DiseaseResult(
      diseaseKey: selectedKey,
      confidence: 94.8,
      severity: data['severity'] as String,
      englishName: data['en_name'] as String,
      englishSymptoms: data['en_symptoms'] as String,
      englishSolution: data['en_solution'] as String,
      englishPrevention: List<String>.from(data['en_prevention'] as List),
      englishVoiceText: data['en_voice'] as String,
      tamilVoiceText: data['ta_voice'] as String,
      sinhalaVoiceText: data['si_voice'] as String,
      scannedAt: DateTime.now(),
      imagePath: imageFile.path,
    );
  }
}
