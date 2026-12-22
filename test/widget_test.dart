import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bajavid/main.dart';

void main() {
  testWidgets('navega entre las pantallas', (tester) async {
    await tester.pumpWidget(const LuciernagasApp());
    expect(find.text('Comenzar'), findsOneWidget);
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    expect(find.text('Luciernagas'), findsOneWidget);
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    expect(find.text('Tu historial'), findsOneWidget);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Las opciones de la aplicación llegarán pronto.'), findsOneWidget);
  });

  testWidgets('informa que las descargas aún no están listas', (tester) async {
    await tester.pumpWidget(const LuciernagasApp());
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://example.com/video');
    tester.testTextInput.hide();
    await tester.ensureVisible(find.text('Continuar'));
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(find.text('Las descargas aún están en desarrollo.'), findsOneWidget);
  });

  testWidgets('rechaza enlaces inválidos', (tester) async {
    await tester.pumpWidget(const LuciernagasApp());
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'esto no es un enlace');
    tester.testTextInput.hide();
    await tester.ensureVisible(find.text('Continuar'));
    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(find.text('Introduce un enlace válido que empiece por http o https.'), findsOneWidget);
  });
}
