import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crop_doctor/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CropDoctorApp loads splash screen initially', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CropDoctorApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Crop Doctor'), findsOneWidget);
    expect(find.text('Powered by AI 🤖'), findsOneWidget);

    // Advance time past the splash timer to clean up
    await tester.pump(const Duration(milliseconds: 3100));
  });
}
