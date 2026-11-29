# Crop Doctor — English UI with Multi-Language Voice 🌿🤖

**Crop Doctor** is a production-ready mobile application built with **Flutter (Material Design 3)** and a **FastAPI machine-learning backend**. Farmers and gardeners take or upload a photo of a crop leaf; the app sends the image to the backend running a MobileNetV2 transfer-learning model trained on the PlantVillage dataset (38 classes), identifies diseases, and provides comprehensive treatment and prevention guidance.

---

## 🌟 Key Highlights & Language Policy

- **100% English Visual Interface**:
  - Every screen title, button, label, card, loading state, error, dialog, history item, accessibility label, and written disease diagnosis is **strictly English**.
  - Visual UI is never translated to Tamil or Sinhala script.
- **Multi-Language Voice Explanations (TTS)**:
  - Users can listen to the disease diagnosis and cure instructions in their selected voice:
    - **English** (`en-US`)
    - **Tamil** (`ta-IN`)
    - **Sinhala** (`si-LK`)
  - Changing the voice language affects **Text-to-Speech (TTS) only**; it never alters written on-screen text.
- **Audio Auto-Play & Controls**:
  - Automatically speaks the diagnosis once on initial screen load (after 800ms).
  - Prominent green TTS button with live "Speaking..." and "Stop" controls.
  - Safe error fallback message in English if a device lacks Tamil or Sinhala TTS voices.
- **Offline History & Resilience**:
  - Automatically caches the latest 10 scans locally using SharedPreferences.
  - Full offline view support for past diagnoses.

---

## 📱 Tech Stack

### Frontend (Flutter)
- **Flutter 3.47+ / Dart 3.13+** (Null-safe, Material Design 3)
- **State Management**: `provider: ^6.1.5`
- **Networking**: `http: ^1.6.0`, `http_parser: ^4.1.2`
- **Camera & Photos**: `image_picker: ^1.2.4`, `permission_handler: ^13.0.2`
- **Text-to-Speech**: `flutter_tts: ^4.2.5`
- **Local Persistence**: `shared_preferences: ^2.5.6`
- **Animations**: `lottie: ^3.7.0`
- **Sharing**: `share_plus: ^13.3.1`
- **Date/Time Formatting**: `intl: ^0.20.3`

### Backend (Python FastAPI)
- **Python 3.10+ / FastAPI / Uvicorn**
- **Machine Learning**: MobileNetV2 transfer-learning architecture with PlantVillage 38 disease classes
- **Image Processing**: Pillow (PIL), NumPy
- **Testing**: Pytest, HTTPX TestClient
- **Cloud Deployment**: Railway.app compatible (`Dockerfile`, `Procfile`, and `railway.json`)

---

## 📂 Project Architecture

```
crop_doctor/
├── lib/
│   ├── main.dart                          # Application entrypoint & system UI styling
│   ├── app.dart                           # MultiProvider setup & MaterialApp theme
│   ├── providers/
│   │   ├── voice_language_provider.dart   # TTS voice state ('en', 'ta', 'si') & persistence
│   │   └── scan_provider.dart             # Camera/gallery scan state, loading timer & history
│   ├── screens/
│   │   ├── splash_screen.dart             # Dark green splash with plant Lottie & AI branding
│   │   ├── home_screen.dart               # Hero banner, Camera/Gallery buttons, supported crops
│   │   ├── voice_language_screen.dart     # Voice explanation selector (screen & bottom sheet)
│   │   ├── result_screen.dart             # English diagnosis cards, auto-play TTS, share & scan again
│   │   └── history_screen.dart            # Local history list with thumbnails & severity indicators
│   ├── models/
│   │   └── disease_result.dart            # Typed disease result with voiceTextFor() & JSON serialization
│   ├── services/
│   │   ├── api_service.dart               # Multipart POST to /predict, timeout, offline simulation
│   │   └── tts_service.dart               # FlutterTts wrapper with locale mapping & error handling
│   ├── data/
│   │   └── disease_translations.dart      # Complete 38 PlantVillage classes (English UI + EN/TA/SI TTS)
│   ├── widgets/
│   │   ├── voice_language_button.dart     # Reusable voice indicator button
│   │   ├── severity_badge.dart            # Color-coded severity badge (Healthy, Low, Medium, High)
│   │   ├── scan_button.dart               # Primary & outlined action buttons
│   │   └── result_card.dart               # Tinted symptom, treatment, and prevention cards
│   └── utils/
│       ├── constants.dart                 # App constants, supported crops, error messages
│       └── app_theme.dart                 # Material 3 theme, green palette, and component styles
│
├── backend/
│   ├── main.py                            # FastAPI app with GET /, GET /health, POST /predict
│   ├── model_loader.py                    # MobileNetV2 model loader with fallback inference engine
│   ├── disease_data.py                    # Complete 38-class dataset metadata & voice text mappings
│   ├── test_main.py                       # Pytest endpoint and dataset validation tests
│   ├── requirements.txt                   # Backend dependencies
│   ├── Dockerfile                         # Railway.app Docker container definition
│   └── Procfile                           # Railway.app web process definition
│
├── test/
│   ├── models/disease_result_test.dart
│   ├── providers/voice_language_provider_test.dart
│   ├── services/tts_service_test.dart
│   ├── widgets/ui_language_and_components_test.dart
│   └── widget_test.dart
└── pubspec.yaml
```

---

## 🌾 Supported Crops (38 PlantVillage Classes)

The app and backend cover all 38 classes across **14 crop types**:
1. **Apple** (4 classes): Apple Scab, Black Rot, Cedar Apple Rust, Healthy
2. **Blueberry** (1 class): Healthy
3. **Cherry** (2 classes): Powdery Mildew, Healthy
4. **Corn (Maize)** (4 classes): Gray Leaf Spot, Common Rust, Northern Leaf Blight, Healthy
5. **Grape** (4 classes): Black Rot, Esca (Black Measles), Leaf Blight, Healthy
6. **Orange** (1 class): Huanglongbing (Citrus Greening)
7. **Peach** (2 classes): Bacterial Spot, Healthy
8. **Pepper (Bell)** (2 classes): Bacterial Spot, Healthy
9. **Potato** (3 classes): Early Blight, Late Blight, Healthy
10. **Raspberry** (1 class): Healthy
11. **Soybean** (1 class): Healthy
12. **Squash** (1 class): Powdery Mildew
13. **Strawberry** (2 classes): Leaf Scorch, Healthy
14. **Tomato** (10 classes): Bacterial Spot, Early Blight, Late Blight, Leaf Mold, Septoria Leaf Spot, Spider Mites, Target Spot, Yellow Leaf Curl Virus, Mosaic Virus, Healthy

---

## 🚀 Running the Project

### 1. Running the FastAPI Backend

```bash
cd backend

# Install dependencies
pip install -r requirements.txt

# Run backend tests
pytest test_main.py

# Start development server
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

The API documentation will be available at `http://localhost:8000/docs`.

### 2. Running the Flutter App

```bash
# Get dependencies
flutter pub get

# Run tests
flutter test

# Run code analyzer
flutter analyze

# Run on connected device or emulator
flutter run

# To specify a custom API URL during build/run:
flutter run --dart-define=API_BASE_URL=https://YOUR-RAILWAY-URL.up.railway.app
```

---

## 🧪 Testing

### Flutter Tests
```bash
flutter test
```
All 15 unit and widget tests pass:
- `DiseaseResult` JSON parsing & roundtrip serialization
- `voiceTextFor('en' | 'ta' | 'si')` voice routing
- `VoiceLanguageProvider` SharedPreferences persistence and state updates
- `TtsService` locale mapping & English error fallback message
- English-only UI verification (ensuring visual text is always English)

### Backend Tests
```bash
pytest backend
```
All 7 pytest tests pass:
- Root `/` and `/health` endpoints
- Full validation of all 38 dataset classes
- Valid leaf image upload to `/predict`
- Error handling on invalid format, corrupted file, and empty payload
#   C r o p _ D o c t o r  
 