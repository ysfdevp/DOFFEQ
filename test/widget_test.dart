// This is a basic Flutter widget test.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doffeq1/main.dart';

void main() {
  testWidgets('DischargeFormApp loads scanner screen', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DischargeFormApp());

    // Verify that the scanner screen loads
    expect(find.text('Scan Document'), findsOneWidget);
    expect(find.byIcon(Icons.document_scanner), findsOneWidget);
  });
}
