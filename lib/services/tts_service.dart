import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../utils/constants.dart';

enum TtsState { stopped, playing, paused }

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;

  FlutterTts get _tts {
    _flutterTts ??= FlutterTts();
    return _flutterTts!;
  }

  final ValueNotifier<bool> isSpeakingNotifier = ValueNotifier<bool>(false);
  bool get isSpeaking => isSpeakingNotifier.value;

  Function(String errorMsg)? onErrorCallback;

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      _tts.setStartHandler(() {
        isSpeakingNotifier.value = true;
      });

      _tts.setCompletionHandler(() {
        isSpeakingNotifier.value = false;
      });

      _tts.setCancelHandler(() {
        isSpeakingNotifier.value = false;
      });

      _tts.setErrorHandler((dynamic msg) {
        isSpeakingNotifier.value = false;
        debugPrint('FlutterTts error: $msg');
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing TtsService: $e');
    }
  }

  /// Maps voice language code (en, ta, si) to device TTS locale
  static String mapLanguageToLocale(String voiceLanguage) {
    switch (voiceLanguage) {
      case AppConstants.langTamil:
        return AppConstants.localeTamil;
      case AppConstants.langSinhala:
        return AppConstants.localeSinhala;
      default:
        return AppConstants.localeEnglish;
    }
  }

  /// Returns candidate locales in order of priority for the selected voice language
  static List<String> getCandidateLocales(String voiceLanguage) {
    switch (voiceLanguage) {
      case AppConstants.langTamil:
        return const ['ta-LK', 'ta-IN', 'ta_LK', 'ta_IN', 'ta'];
      case AppConstants.langSinhala:
        return const ['si-LK', 'si_LK', 'si', 'sin-LK', 'sin_LK', 'sin'];
      default:
        return const ['en-US', 'en-GB', 'en-IN', 'en'];
    }
  }

  /// Check whether the specific language is available on this device
  Future<bool> isLanguageAvailable(String voiceLanguage) async {
    final candidates = getCandidateLocales(voiceLanguage);
    try {
      for (final locale in candidates) {
        final dynamic isAvailable = await _tts.isLanguageAvailable(locale);
        // In Android native TextToSpeech:
        // LANG_AVAILABLE = 0, LANG_COUNTRY_AVAILABLE = 1, LANG_COUNTRY_VAR_AVAILABLE = 2
        // So any num >= 0 or boolean true means the language is supported!
        if (isAvailable == true || (isAvailable is num && isAvailable >= 0)) {
          return true;
        }
      }

      // Check available languages list
      final dynamic languages = await _tts.getLanguages;
      if (languages is List) {
        final prefix = voiceLanguage.toLowerCase();
        for (final l in languages) {
          final str = l.toString().toLowerCase().replaceAll('_', '-');
          if (str == prefix ||
              str.startsWith('$prefix-') ||
              (voiceLanguage == AppConstants.langSinhala && str.startsWith('sin-'))) {
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      debugPrint('Error checking TTS language availability: $e');
      return true; // Don't block speech attempt on check failure
    }
  }

  /// Speaks the provided text in the selected voice language.
  /// If TTS voice for Tamil or Sinhala is unavailable, displays English warning.
  Future<bool> speak(String text, String voiceLanguage) async {
    if (text.trim().isEmpty) return false;

    await init();
    await stop();

    // On Android devices, vendor engines (Samsung/Xiaomi) often lack Tamil/Sinhala voice data.
    // If Google Speech Services is installed, switch to Google TTS engine for regional voices.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android && voiceLanguage != AppConstants.langEnglish) {
      try {
        final dynamic engines = await _tts.getEngines;
        if (engines is List) {
          final engineNames = engines.map((e) => e.toString()).toList();
          if (engineNames.contains('com.google.android.tts')) {
            await _tts.setEngine('com.google.android.tts');
          }
        }
      } catch (e) {
        debugPrint('TTS engine switch error: $e');
      }
    }

    final candidates = getCandidateLocales(voiceLanguage);
    bool localeConfigured = false;

    for (final loc in candidates) {
      try {
        final dynamic res = await _tts.setLanguage(loc);
        if (res == 1 || res == true || (res is num && res > 0)) {
          localeConfigured = true;
          break;
        }
      } catch (e) {
        debugPrint('setLanguage error for $loc: $e');
      }
    }

    // If candidate setLanguage was inconclusive, set the primary candidate anyway
    if (!localeConfigured && candidates.isNotEmpty) {
      try {
        await _tts.setLanguage(candidates.first);
      } catch (_) {}
    }

    try {
      isSpeakingNotifier.value = true;
      final dynamic result = await _tts.speak(text);
      if (result == 0) {
        isSpeakingNotifier.value = false;
        if (onErrorCallback != null) {
          onErrorCallback!(AppConstants.errVoiceUnavailable);
        }
        return false;
      }
      return true;
    } catch (e) {
      isSpeakingNotifier.value = false;
      debugPrint('TTS speak error: $e');
      if (onErrorCallback != null) {
        onErrorCallback!(AppConstants.errVoiceUnavailable);
      }
      return false;
    }
  }

  Future<void> stop() async {
    try {
      if (_flutterTts != null) {
        await _flutterTts!.stop();
      }
    } catch (e) {
      debugPrint('Error stopping TTS: $e');
    } finally {
      isSpeakingNotifier.value = false;
    }
  }
}
