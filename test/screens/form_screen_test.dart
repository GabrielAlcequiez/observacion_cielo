import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:observacion_cielo/screens/observaciones/form_screen.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_DO'));

  /// Pantalla muy alta: todo el formulario queda construido sin desplazar.
  Future<void> abrirFormulario(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: FormScreen()));
    await tester.pumpAndSettle();
  }

  Future<void> pulsarGuardar(WidgetTester tester) async {
    await tester.tap(find.text('Guardar observación'));
    await tester.pumpAndSettle();
  }

  testWidgets('exige título y tipo antes de guardar', (tester) async {
    await abrirFormulario(tester);
    await pulsarGuardar(tester);

    expect(find.text('Escribe un título'), findsOneWidget);
    expect(find.text('Elige un tipo'), findsOneWidget);
  });

  testWidgets('el título sugerido rellena el campo', (tester) async {
    await abrirFormulario(tester);
    await tester.tap(find.widgetWithText(ActionChip, 'Halo solar'));
    await tester.pump();
    expect(find.widgetWithText(TextFormField, 'Halo solar'), findsOneWidget);
  });

  testWidgets('valida que la duración sea un número positivo', (tester) async {
    await abrirFormulario(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cuánto duró'),
      '0',
    );
    await pulsarGuardar(tester);
    expect(find.text('Número mayor a 0'), findsOneWidget);
  });

  testWidgets('elegir un tipo quita el aviso de error', (tester) async {
    await abrirFormulario(tester);
    await pulsarGuardar(tester);
    expect(find.text('Elige un tipo'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Aves'));
    await tester.pump();
    expect(find.text('Elige un tipo'), findsNothing);
  });
}
