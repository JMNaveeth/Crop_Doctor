import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crop_doctor/models/disease_result.dart';
import 'package:crop_doctor/providers/scan_provider.dart';
import 'package:crop_doctor/providers/voice_language_provider.dart';
import 'package:crop_doctor/screens/history_screen.dart';
import 'package:crop_doctor/screens/home_screen.dart';
import 'package:crop_doctor/screens/result_screen.dart';
import 'package:crop_doctor/screens/voice_language_screen.dart';
import 'package:crop_doctor/widgets/severity_badge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('UI Language and Components Tests', () {
    testWidgets('SeverityBadge displays English labels and color codes', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SeverityBadge(severity: 'none'),
                SeverityBadge(severity: 'low'),
                SeverityBadge(severity: 'medium'),
                SeverityBadge(severity: 'high'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Healthy'), findsOneWidget);
      expect(find.text('Low Severity'), findsOneWidget);
      expect(find.text('Medium Severity'), findsOneWidget);
      expect(find.text('High Severity'), findsOneWidget);
    });

    testWidgets('VoiceLanguageSelectionWidget displays English-only labels and notes', (WidgetTester tester) async {
      final voiceProvider = VoiceLanguageProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<VoiceLanguageProvider>.value(
          value: voiceProvider,
          child: const MaterialApp(
            home: Scaffold(
              body: VoiceLanguageSelectionWidget(isModal: false),
            ),
          ),
        ),
      );

      // Verify exact English choice labels
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Tamil'), findsOneWidget);
      expect(find.text('Sinhala'), findsOneWidget);

      // Verify exact explanatory note
      expect(
        find.text('Only the spoken result changes. All app text and written disease details remain in English.'),
        findsOneWidget,
      );

      // Verify non-English script is NEVER rendered in UI labels
      expect(find.text('தமிழ்'), findsNothing);
      expect(find.text('සිංහල'), findsNothing);
    });

    testWidgets('ResultScreen renders strictly English text regardless of chosen voice language', (WidgetTester tester) async {
      final voiceProvider = VoiceLanguageProvider();
      await voiceProvider.setVoiceLanguage('ta'); // Select Tamil voice

      final sampleResult = DiseaseResult(
        diseaseKey: 'Tomato___Early_blight',
        confidence: 94.5,
        severity: 'high',
        englishName: 'Tomato Early Blight',
        englishSymptoms: 'Circular brown spots with yellow halos appear on leaves.',
        englishSolution: 'Apply Mancozeb fungicide spray.',
        englishPrevention: const [
          'Practice crop rotation',
          'Use disease-resistant tomato varieties'
        ],
        englishVoiceText: 'Tomato early blight detected.',
        tamilVoiceText: 'தக்காளி ஆரம்ப கால கருகல் நோய் கண்டறியப்பட்டுள்ளது.',
        sinhalaVoiceText: 'තක්කාලි මුල් අංගමාර රෝගය හඳුනාගෙන ඇත.',
        scannedAt: DateTime.now(),
        imagePath: '',
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<VoiceLanguageProvider>.value(
          value: voiceProvider,
          child: MaterialApp(
            home: ResultScreen(result: sampleResult),
          ),
        ),
      );

      await tester.pump(); // First frame
      await tester.pump(const Duration(milliseconds: 900)); // Advance past 800ms auto-play timer

      // Written disease info must be English
      expect(find.text('Result'), findsOneWidget);
      expect(find.text('Tomato Early Blight'), findsOneWidget);
      expect(find.text('High Severity'), findsOneWidget);
      expect(find.text('Confidence: 94.5%'), findsOneWidget);
      expect(find.text('Symptoms'), findsOneWidget);
      expect(find.text('Circular brown spots with yellow halos appear on leaves.'), findsOneWidget);
      expect(find.text('Treatment'), findsOneWidget);
      expect(find.text('Apply Mancozeb fungicide spray.'), findsOneWidget);
      expect(find.text('Prevention Tips'), findsOneWidget);
      expect(find.text('Practice crop rotation'), findsOneWidget);
      expect(find.text('Use disease-resistant tomato varieties'), findsOneWidget);

      // Voice control reflects the voice language in English
      expect(find.text('Voice: Tamil'), findsOneWidget);
      expect(find.text('Listen in Tamil'), findsOneWidget);
      expect(find.text('Scan Again'), findsOneWidget);

      // Verify non-English scripts are NOT printed in visual cards
      expect(find.text('தக்காளி ஆரம்ப கால கருகல் நோய் கண்டறியப்பட்டுள்ளது.'), findsNothing);
      expect(find.text('තක්කාලි මුල් අංගමාර රෝගය හඳුනාගෙන ඇත.'), findsNothing);

      // Verify student/educational cards are removed
      expect(find.text('Learning Notes'), findsNothing);
      expect(find.text('For Students'), findsNothing);
      expect(find.text('AI Confidence Level'), findsNothing);
      expect(find.text('Educational Use Only'), findsNothing);
    });

    testWidgets('ResultScreen renders Grad-CAM toggle, severity %, Top-3 and feedback card', (WidgetTester tester) async {
      final voiceProvider = VoiceLanguageProvider();
      // 1x1 transparent PNG base64 sample
      const tinyBase64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

      final xaiResult = DiseaseResult(
        diseaseKey: 'Mango___Anthracnose',
        confidence: 87.5,
        severity: 'medium',
        englishName: 'Mango Anthracnose',
        englishSymptoms: 'Dark sunken spots on foliage.',
        englishSolution: 'Apply Copper Oxychloride.',
        englishPrevention: const ['Prune infected twigs'],
        englishVoiceText: 'Mango anthracnose detected.',
        tamilVoiceText: 'தமிழ்',
        sinhalaVoiceText: 'සිංහල',
        scannedAt: DateTime.now(),
        imagePath: '',
        infectedAreaPercent: 24.3,
        severityStage: 'Stage 2 — Moderate',
        gradCamBase64: tinyBase64,
        xaiMethod: 'Grad-CAM (MobileNetV2)',
        uncertaintyEntropy: 0.214,
        confidenceMargin: 78.2,
        certaintyLevel: 'High Certainty',
        inferenceTimeMs: 42.0,
        topPredictions: const [
          TopPrediction(diseaseKey: 'Mango___Anthracnose', name: 'Mango Anthracnose', confidence: 87.5),
          TopPrediction(diseaseKey: 'Mango___Die_Back', name: 'Mango Die Back', confidence: 9.3),
          TopPrediction(diseaseKey: 'Mango___Healthy', name: 'Mango (Healthy)', confidence: 3.2),
        ],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<VoiceLanguageProvider>.value(
          value: voiceProvider,
          child: MaterialApp(
            home: ResultScreen(result: xaiResult),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Original'), findsOneWidget);
      expect(find.text('AI Heatmap'), findsOneWidget);
      expect(find.text('Infected Leaf Area: 24.3%'), findsOneWidget);
      expect(find.text('Stage 2 — Moderate'), findsOneWidget);
      expect(find.text('Top-3 Differential Diagnosis'), findsOneWidget);
      expect(find.text('High Certainty'), findsOneWidget);
      expect(find.text('Help Improve AI Accuracy'), findsOneWidget);
      expect(find.text('Yes, Accurate'), findsOneWidget);
      expect(find.text('Report Issue'), findsOneWidget);
    });

    testWidgets('HistoryScreen renders Scan History without educational wording', (WidgetTester tester) async {
      final scanProvider = ScanProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<ScanProvider>.value(
          value: scanProvider,
          child: const MaterialApp(
            home: HistoryScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Scan History'), findsOneWidget);
      expect(find.text('No scans yet'), findsOneWidget);
      expect(find.text('Learning Records'), findsNothing);
      expect(find.text('No learning records yet'), findsNothing);
      expect(find.text('For Students'), findsNothing);
    });

    testWidgets('HomeScreen renders Outbreak Risk Monitor cleanly', (WidgetTester tester) async {
      final scanProvider = ScanProvider();
      final voiceProvider = VoiceLanguageProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ScanProvider>.value(value: scanProvider),
            ChangeNotifierProvider<VoiceLanguageProvider>.value(value: voiceProvider),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Outbreak Risk Monitor'), findsOneWidget);
      expect(find.byKey(const Key('weather_risk_card')), findsOneWidget);
      expect(find.byKey(const Key('use_current_location_btn')), findsOneWidget);
      expect(find.text('Use My Location'), findsOneWidget);
      expect(find.text('Kandy'), findsOneWidget);
    });
  });
}
