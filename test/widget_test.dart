import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bajavid/main.dart';

void main() {
  const channel = MethodChannel('luciernagas/download');
  final calls = <MethodCall>[];
  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'history') return '[]';
      return null;
    });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(const LuciernagasApp());
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
  }

  testWidgets('navega entre las pantallas', (tester) async {
    await start(tester);
    expect(find.text('Luciernagas'), findsOneWidget);
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    expect(find.text('Tu historial'), findsOneWidget);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Las opciones de la aplicación llegarán pronto.'), findsOneWidget);
  });

  testWidgets('envía el enlace válido al motor', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(TextField), 'https://example.com/video');
    tester.testTextInput.hide();
    await tester.ensureVisible(find.text('Descargar'));
    await tester.tap(find.text('Descargar'));
    await tester.pump();
    expect(calls.where((call) => call.method == 'download'), hasLength(1));
    expect(find.text('Preparando descarga…'), findsOneWidget);
  });

  testWidgets('rechaza enlaces inválidos', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(TextField), 'esto no es un enlace');
    tester.testTextInput.hide();
    await tester.ensureVisible(find.text('Descargar'));
    await tester.tap(find.text('Descargar'));
    await tester.pump();
    expect(find.text('Introduce un enlace válido que empiece por http o https.'), findsOneWidget);
    expect(calls.where((call) => call.method == 'download'), isEmpty);
  });
}
