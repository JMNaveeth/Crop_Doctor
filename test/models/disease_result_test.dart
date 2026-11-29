import 'package:flutter_test/flutter_test.dart';
import 'package:crop_doctor/models/disease_result.dart';

void main() {
  group('DiseaseResult Model Tests', () {
    test('parses successfully from backend response shape', () {
      final backendJson = {
        'success': true,
        'disease_key': 'Tomato_Early_Blight',
        'confidence': 94.5,
        'severity': 'high',
        'name': {'en': 'Tomato Early Blight'},
        'symptoms': {'en': 'Circular brown spots with yellow halos appear on leaves.'},
        'solution': {'en': 'Apply Mancozeb fungicide spray.'},
        'prevention': {
          'en': ['Practice crop rotation', 'Use resistant varieties']
        },
        'voice_text': {
          'en': 'Tomato Early Blight was detected in your crop.',
          'ta': 'தக்காளி ஆரம்ப கால கருகல் நோய் கண்டறியப்பட்டுள்ளது.',
          'si': 'තක්කාලි මුල් අංගමාර රෝගය හඳුනාගෙන ඇත.'
        }
      };

      final result = DiseaseResult.fromJson(backendJson, fallbackImagePath: '/path/to/img.jpg');

      expect(result.diseaseKey, 'Tomato_Early_Blight');
      expect(result.confidence, 94.5);
      expect(result.severity, 'high');
      expect(result.englishName, 'Tomato Early Blight');
      expect(result.englishSymptoms, 'Circular brown spots with yellow halos appear on leaves.');
      expect(result.englishSolution, 'Apply Mancozeb fungicide spray.');
      expect(result.englishPrevention.length, 2);
      expect(result.englishPrevention[0], 'Practice crop rotation');
      expect(result.englishVoiceText, 'Tomato Early Blight was detected in your crop.');
      expect(result.tamilVoiceText, 'தக்காளி ஆரம்ப கால கருகல் நோய் கண்டறியப்பட்டுள்ளது.');
      expect(result.sinhalaVoiceText, 'තක්කාලි මුල් අංගමාර රෝගය හඳුනාගෙන ඇත.');
      expect(result.imagePath, '/path/to/img.jpg');
    });

    test('voiceTextFor returns correct language text', () {
      final result = DiseaseResult(
        diseaseKey: 'Potato___Late_blight',
        confidence: 96.0,
        severity: 'high',
        englishName: 'Potato Late Blight',
        englishSymptoms: 'Water-soaked spots',
        englishSolution: 'Apply Ridomil',
        englishPrevention: const ['Remove volunteers'],
        englishVoiceText: 'English audio explanation',
        tamilVoiceText: 'தமிழ் குரல் விளக்கம்',
        sinhalaVoiceText: 'සිංහල හඬ පැහැදිලි කිරීම',
        scannedAt: DateTime.now(),
        imagePath: '/path/test.jpg',
      );

      expect(result.voiceTextFor('en'), 'English audio explanation');
      expect(result.voiceTextFor('ta'), 'தமிழ் குரல் விளக்கம்');
      expect(result.voiceTextFor('si'), 'සිංහල හඬ පැහැදිලි කිරීම');
      // Default to English for unknown or empty
      expect(result.voiceTextFor('fr'), 'English audio explanation');
    });

    test('toJson and fromJson roundtrip serialization preserves all fields', () {
      final now = DateTime.now();
      final original = DiseaseResult(
        diseaseKey: 'Corn_(maize)___Common_rust_',
        confidence: 91.2,
        severity: 'medium',
        englishName: 'Corn Common Rust',
        englishSymptoms: 'Brown pustules',
        englishSolution: 'Apply Pyraclostrobin',
        englishPrevention: const ['Plant resistant hybrids'],
        englishVoiceText: 'Corn common rust detected.',
        tamilVoiceText: 'மக்காச்சோள துரு நோய் கண்டறியப்பட்டுள்ளது.',
        sinhalaVoiceText: 'ඉරිඟු මලකඩ රෝගය හඳුනාගෙන ඇත.',
        scannedAt: now,
        imagePath: '/storage/corn.png',
      );

      final jsonMap = original.toJson();
      final reconstructed = DiseaseResult.fromJson(jsonMap);

      expect(reconstructed.diseaseKey, original.diseaseKey);
      expect(reconstructed.confidence, original.confidence);
      expect(reconstructed.severity, original.severity);
      expect(reconstructed.englishName, original.englishName);
      expect(reconstructed.englishSymptoms, original.englishSymptoms);
      expect(reconstructed.englishSolution, original.englishSolution);
      expect(reconstructed.englishPrevention, original.englishPrevention);
      expect(reconstructed.englishVoiceText, original.englishVoiceText);
      expect(reconstructed.tamilVoiceText, original.tamilVoiceText);
      expect(reconstructed.sinhalaVoiceText, original.sinhalaVoiceText);
      expect(reconstructed.imagePath, original.imagePath);
    });

    test('defaults safely when voice text is missing', () {
      final minimalJson = {
        'disease_key': 'Apple___healthy',
        'confidence': 99.0,
        'severity': 'none',
        'name': 'Apple (Healthy)',
        'symptoms': 'Leaves are green',
        'solution': 'No spray needed',
        'prevention': ['Keep watered'],
      };

      final result = DiseaseResult.fromJson(minimalJson);
      expect(result.englishName, 'Apple (Healthy)');
      expect(result.englishVoiceText.isNotEmpty, true);
      // Fallback voice text is English when Tamil/Sinhala are absent
      expect(result.voiceTextFor('ta'), result.englishVoiceText);
      expect(result.voiceTextFor('si'), result.englishVoiceText);
    });

    test('parses XAI, Top-3, dynamic severity, and omits gradCamBase64 in toJson', () {
      final apiPayload = {
        'success': true,
        'disease_key': 'Mango___Anthracnose',
        'confidence': 88.4,
        'severity': 'medium',
        'severity_stage': 'Stage 2 — Moderate',
        'infected_area_percent': 23.7,
        'top_predictions': [
          {'disease_key': 'Mango___Anthracnose', 'name': 'Mango Anthracnose', 'confidence': 88.4},
          {'disease_key': 'Mango___Die_Back', 'name': 'Mango Die Back', 'confidence': 7.6},
          {'disease_key': 'Mango___Healthy', 'name': 'Mango (Healthy)', 'confidence': 4.0},
        ],
        'gradcam_base64': '/9j/4AAQSkZJRgABAQAAAQABAAD/',
        'xai_method': 'Grad-CAM (MobileNetV2)',
        'uncertainty_entropy': 0.215,
        'confidence_margin': 80.8,
        'certainty_level': 'High Certainty',
        'inference_time_ms': 44.2,
        'name': {'en': 'Mango Anthracnose (Leaf & Fruit Rot)'},
        'symptoms': {'en': 'Dark sunken spots'},
        'solution': {'en': 'Apply Copper Oxychloride'},
        'prevention': {'en': ['Prune twigs']},
        'voice_text': {'en': 'Mango anthracnose detected.', 'ta': 'தமிழ்', 'si': 'සිංහල'},
      };

      final result = DiseaseResult.fromJson(apiPayload);
      expect(result.infectedAreaPercent, 23.7);
      expect(result.severityStage, 'Stage 2 — Moderate');
      expect(result.topPredictions.length, 3);
      expect(result.topPredictions.first.diseaseKey, 'Mango___Anthracnose');
      expect(result.gradCamBase64, '/9j/4AAQSkZJRgABAQAAAQABAAD/');
      expect(result.xaiMethod, 'Grad-CAM (MobileNetV2)');
      expect(result.uncertaintyEntropy, 0.215);
      expect(result.confidenceMargin, 80.8);
      expect(result.certaintyLevel, 'High Certainty');
      expect(result.inferenceTimeMs, 44.2);

      final cached = result.toJson();
      expect(cached.containsKey('gradCamBase64'), false);
      expect(cached['infectedAreaPercent'], 23.7);
      expect((cached['topPredictions'] as List).length, 3);
    });
  });
}
