// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:t_canteen/main.dart';

void main() {
  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TCanteenApp());

    // Verify that our splash screen is displayed.
    expect(find.text('T-Canteen'), findsOneWidget);
    expect(find.text('Pesan. Bayar. Nikmati.'), findsOneWidget);

    // Wait for splash transition timers to settle.
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
