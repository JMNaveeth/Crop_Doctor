import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class VoiceLanguageProvider extends ChangeNotifier {
  String _voiceLanguage = AppConstants.langEnglish;

  String get voiceLanguage => _voiceLanguage;

  String get ttsLocale {
    switch (_voiceLanguage) {
      case AppConstants.langTamil:
        return AppConstants.localeTamil;
      case AppConstants.langSinhala:
        return AppConstants.localeSinhala;
      default:
        return AppConstants.localeEnglish;
    }
  }

  String get displayName {
    switch (_voiceLanguage) {
      case AppConstants.langTamil:
        return 'Tamil';
      case AppConstants.langSinhala:
        return 'Sinhala';
      default:
        return 'English';
    }
  }

  Future<void> setVoiceLanguage(String language) async {
    if (!const [AppConstants.langEnglish, AppConstants.langTamil, AppConstants.langSinhala].contains(language)) {
      return;
    }
    _voiceLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefsVoiceLanguageKey, language);
    notifyListeners();
  }

  Future<void> loadSavedVoiceLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConstants.prefsVoiceLanguageKey);
    if (saved != null && const [AppConstants.langEnglish, AppConstants.langTamil, AppConstants.langSinhala].contains(saved)) {
      _voiceLanguage = saved;
    } else {
      _voiceLanguage = AppConstants.langEnglish;
    }
    notifyListeners();
  }
}
