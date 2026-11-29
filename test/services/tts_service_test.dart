import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crop_doctor/services/tts_service.dart';
import 'package:crop_doctor/utils/constants.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('flutter_tts');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      switch (methodCall.method) {
        case 'isLanguageAvailable':
          return 1;
        case 'setLanguage':
          return 1;
        case 'setSpeechRate':
        case 'setPitch':
        case 'setVolume':
        case 'stop':
        case 'speak':
          return 1;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('TtsService Tests', () {
    test('maps language codes to standard TTS locales correctly', () {
      expect(TtsService.mapLanguageToLocale(AppConstants.langEnglish), AppConstants.localeEnglish);
      expect(TtsService.mapLanguageToLocale(AppConstants.langTamil), AppConstants.localeTamil);
      expect(TtsService.mapLanguageToLocale(AppConstants.langSinhala), AppConstants.localeSinhala);
      // Fallback
      expect(TtsService.mapLanguageToLocale('unknown'), AppConstants.localeEnglish);
    });

    test('error callback receives exact English guidance message when triggered', () {
      final tts = TtsService();
      String? reportedError;
      tts.onErrorCallback = (msg) => reportedError = msg;

      // Simulate invocation with unavailable message
      tts.onErrorCallback?.call(AppConstants.errVoiceUnavailable);

      expect(
        reportedError,
        'This voice is not available on this device. Please install a compatible text-to-speech voice or choose English.',
      );
    });
  });
}
