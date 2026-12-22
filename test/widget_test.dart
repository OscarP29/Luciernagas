import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bajavid/main.dart';

void main() {
  testWidgets('muestra la pantalla inicial', (tester) async {
    await tester.pumpWidget(const BajavidApp());
    expect(find.text('Bajavid'), findsOneWidget);
    expect(find.byIcon(Icons.download_for_offline_outlined), findsOneWidget);
  });
}
