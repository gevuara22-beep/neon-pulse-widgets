import 'package:flutter_test/flutter_test.dart';
import 'package:neon_pulse_widgets/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('NeonPulseApp renders home studio title', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NeonPulseApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('NEONPULSE // WIDGETS'), findsOneWidget);
  });
}
