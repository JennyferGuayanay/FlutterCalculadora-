import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:holamundo/main.dart';

void main() {
  testWidgets('Calcula expresiones completas y permite editar un error', (
    probador,
  ) async {
    await probador.pumpWidget(const AplicacionCalculadora());
    await _pulsar(probador, ['(', '2', '+', '3', ')', '×', '4', '=']);
    expect(_resultado(probador), '20');

    await _pulsar(probador, ['÷', '0', '=']);
    expect(_resultado(probador), 'No se puede dividir para cero');
    await probador.tap(find.byIcon(Icons.backspace_outlined));
    await probador.pumpAndSettle();
    await _pulsar(probador, ['5', '=']);
    expect(_resultado(probador), '4');

    await _pulsar(probador, ['AC', '√', '9', ')', 'xʸ', '2', '=']);
    expect(_resultado(probador), '9');
  });

  testWidgets('Usa el modo científico y alterna el tema', (probador) async {
    await probador.pumpWidget(const AplicacionCalculadora());
    expect(find.text('sen'), findsNothing);
    await _pulsar(probador, [
      'Científica',
      'DEG',
      'sen',
      'π',
      '÷',
      '2',
      ')',
      '=',
    ]);
    expect(find.text('RAD'), findsOneWidget);
    expect(_resultado(probador), '1');

    await probador.tap(find.byTooltip('Modo oscuro'));
    await probador.pumpAndSettle();
    expect(find.byTooltip('Modo claro'), findsOneWidget);
    await _pulsar(probador, ['Básica']);
    expect(find.text('sen'), findsNothing);
    expect(_resultado(probador), '1');
  });

  testWidgets('Copia y reutiliza un resultado desde el historial', (
    probador,
  ) async {
    String? copiado;
    final mensajero =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensajero.setMockMethodCallHandler(SystemChannels.platform, (
      llamada,
    ) async {
      if (llamada.method == 'Clipboard.setData') {
        copiado = (llamada.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => mensajero.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await probador.pumpWidget(const AplicacionCalculadora());
    await _pulsar(probador, ['5', '0', '%', '×', '8', '=']);
    await probador.tap(find.byTooltip('Copiar resultado'));
    await probador.pumpAndSettle();
    expect(copiado, '4');
    expect(find.text('Resultado copiado'), findsOneWidget);

    await _pulsar(probador, ['AC']);
    await probador.tap(find.byTooltip('Historial'));
    await probador.pumpAndSettle();
    await probador.tap(find.widgetWithText(ListTile, '4'));
    await probador.pumpAndSettle();
    await _pulsar(probador, ['+', '2', '=']);
    expect(_resultado(probador), '6');
  });

  testWidgets('Mantiene accesible el teclado básico en pantallas compactas', (
    probador,
  ) async {
    probador.view.devicePixelRatio = 1;
    addTearDown(probador.view.resetPhysicalSize);
    addTearDown(probador.view.resetDevicePixelRatio);

    for (final tamano in [const Size(320, 640), const Size(640, 320)]) {
      probador.view.physicalSize = tamano;
      await probador.pumpWidget(const AplicacionCalculadora());
      await probador.pumpAndSettle();
      final igual = find.widgetWithText(ElevatedButton, '=');
      expect(
        igual.hitTestable(),
        findsOneWidget,
        reason: 'Tamaño: $tamano, tecla: ${probador.getRect(igual)}',
      );
      expect(probador.takeException(), isNull);
    }
  });
}

Future<void> _pulsar(WidgetTester probador, List<String> teclas) async {
  for (final tecla in teclas) {
    final boton = find.text(tecla).hitTestable();
    if (boton.evaluate().isEmpty) {
      await probador.ensureVisible(find.text(tecla));
    }
    await probador.tap(boton);
    await probador.pumpAndSettle();
  }
}

String? _resultado(WidgetTester probador) {
  return probador.widget<Text>(find.byKey(const ValueKey('resultado'))).data;
}
