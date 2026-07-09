// Login ekrani uchun oddiy smoke test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:peakform/screens/login_screen.dart';

void main() {
  testWidgets('Login ekrani asosiy elementlarni ko\'rsatadi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Xush kelibsiz'), findsOneWidget);
    expect(find.text('Google bilan davom etish'), findsOneWidget);
    expect(find.text('Kirish'), findsOneWidget);
    expect(find.text('yoki davom eting'), findsOneWidget);
  });
}
