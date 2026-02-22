import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_reminder/main.dart';

void main() {
  testWidgets('Smoke test', (WidgetTester tester) async {
    // We pass a simple Container as the startScreen to satisfy the requirement
    await tester.pumpWidget(MyApp(startScreen: Container()));

    // Verify that our app starts (looking for the name entry or home)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}