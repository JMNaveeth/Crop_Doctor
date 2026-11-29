import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crop_doctor/providers/voice_language_provider.dart';
import 'package:crop_doctor/utils/constants.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VoiceLanguageProvider Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initializes with English default values', () {
      final provider = VoiceLanguageProvider();
      expect(provider.voiceLanguage, 'en');
      expect(provider.displayName, 'English');
      expect(provider.ttsLocale, 'en-US');
    });

    test('updates voice language to Tamil and persists to SharedPreferences', () async {
      final provider = VoiceLanguageProvider();
      await provider.setVoiceLanguage(AppConstants.langTamil);

      expect(provider.voiceLanguage, 'ta');
      expect(provider.displayName, 'Tamil');
      expect(provider.ttsLocale, 'ta-IN');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(AppConstants.prefsVoiceLanguageKey), 'ta');
    });

    test('updates voice language to Sinhala and persists to SharedPreferences', () async {
      final provider = VoiceLanguageProvider();
      await provider.setVoiceLanguage(AppConstants.langSinhala);

      expect(provider.voiceLanguage, 'si');
      expect(provider.displayName, 'Sinhala');
      expect(provider.ttsLocale, 'si-LK');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(AppConstants.prefsVoiceLanguageKey), 'si');
    });

    test('ignores invalid language values', () async {
      final provider = VoiceLanguageProvider();
      await provider.setVoiceLanguage('fr');

      expect(provider.voiceLanguage, 'en');
      expect(provider.displayName, 'English');
    });

    test('loadSavedVoiceLanguage restores stored choice', () async {
      SharedPreferences.setMockInitialValues({
        AppConstants.prefsVoiceLanguageKey: 'ta',
      });

      final provider = VoiceLanguageProvider();
      await provider.loadSavedVoiceLanguage();

      expect(provider.voiceLanguage, 'ta');
      expect(provider.displayName, 'Tamil');
      expect(provider.ttsLocale, 'ta-IN');
    });
  });
}
