import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahaynet/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SahayNetApp());

    // Verify that splash screen is shown or onboarding is accessible
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
