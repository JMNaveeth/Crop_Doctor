class AppConstants {
  // App Info
  static const String appName = 'Crop Doctor';
  static const String appTagline = 'Powered by AI 🤖';

  // API Configuration
  // Default points to localhost or production backend; configurable at runtime or build
  static const String defaultBaseUrl = 'http://10.0.2.2:8000'; // Android emulator localhost
  static const String localDesktopBaseUrl = 'http://localhost:8000';
  static const String railwayBaseUrl = 'https://crop-doctor-backend-production.up.railway.app';

  // Storage Keys
  static const String prefsVoiceLanguageKey = 'voice_explanation_language';
  static const String prefsScanHistoryKey = 'crop_doctor_scan_history';
  static const String prefsApiUrlKey = 'crop_doctor_custom_api_url';

  // Supported Crops
  static const List<String> supportedCrops = [
    'Mango',
    'Tea',
    'Paddy',
    'Coconut',
    'Banana',
    'Guava',
    'Tomato',
    'Potato',
    'Corn',
    'Grape',
    'Apple',
    'Orange',
    'Peach',
    'Blueberry',
    'Pepper',
    'Strawberry',
    'Squash',
    'Cherry',
    'Raspberry',
    'Soybean',
  ];

  // Voice Language Codes & Locales
  static const String langEnglish = 'en';
  static const String langTamil = 'ta';
  static const String langSinhala = 'si';

  static const String localeEnglish = 'en-US';
  static const String localeTamil = 'ta-IN';
  static const String localeSinhala = 'si-LK';

  // Error Messages (strictly English)
  static const String errNoInternet = 'No internet connection. Please try again.';
  static const String errAnalysisFailed = 'Analysis failed. Please try again with a clearer photo.';
  static const String errTimeout = 'The analysis took too long. Please try again.';
  static const String errLowConfidence = 'Please take a clearer photo in good lighting.';
  static const String errOversizedImage = 'Please select an image smaller than 2 MB.';
  static const String errInvalidImage = 'Please select a valid crop-leaf photo.';
  static const String errNonPlantImage =
      'No crop leaf or plant detected in the image. Please upload a clear photo of a plant leaf or fruit.';
  static const String errVoiceUnavailable =
      'This voice is not available on this device. Please install a compatible text-to-speech voice or choose English.';
  static const String disclaimerText =
      'Predictions are guidance. Please consult a qualified agriculture officer for serious or uncertain cases.';

  // Image constraints
  static const int maxImageEdge = 800;
  static const int maxImageBytes = 2 * 1024 * 1024; // 2 MB
  static const double minConfidenceThreshold = 60.0;
  static const int maxHistoryItems = 10;
}
