// Genera el ícono de la app: luna + estrellas + "cielo_obs" + matrícula.
//
// Uso (desde la raíz del proyecto):
//   flutter test tool/generar_icono_test.dart
//   dart run flutter_launcher_icons
//
// La matrícula se lee de AppConfig.matricula (lib/config/app_config.dart).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:observacion_cielo/config/app_config.dart';

const double _s = 1024;
const String _fuente = 'RobotoIcono';

void main() {
  testWidgets('genera los PNG del ícono', (tester) async {
    await tester.runAsync(() async {
      final root = Platform.environment['FLUTTER_ROOT']!;
      final bytes = File(
        '$root/bin/cache/artifacts/material_fonts/roboto-bold.ttf',
      ).readAsBytesSync();
      final loader = FontLoader(_fuente)
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();

      await _guardar('assets/icon/icon.png', conFondo: true);
      await _guardar('assets/icon/icon_foreground.png', conFondo: false);
    });
  });
}

Future<void> _guardar(String ruta, {required bool conFondo}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, _s, _s));

  if (!conFondo) {
    // Ícono adaptable: Android solo garantiza visible un círculo central de
    // ~66 %. Se reduce el contenido para que no lo recorte una máscara circular.
    canvas
      ..translate(_s / 2, _s / 2)
      ..scale(0.78)
      ..translate(-_s / 2, -_s / 2);
  }

  if (conFondo) {
    final fondo = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        const Offset(0, _s),
        const [Color(0xFF0B1026), Color(0xFF222B63)],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, _s, _s), fondo);
  }

  // Estrellas (dentro de la zona segura del ícono adaptable).
  final estrella = Paint()..color = const Color(0xFFE6E9F7);
  const estrellas = [
    Offset(230, 270),
    Offset(790, 230),
    Offset(840, 430),
    Offset(300, 520),
    Offset(700, 150),
  ];
  const radios = [7.0, 9.0, 6.0, 5.0, 6.0];
  for (var i = 0; i < estrellas.length; i++) {
    canvas.drawCircle(estrellas[i], radios[i], estrella);
  }

  // Luna creciente: círculo menos otro círculo desplazado.
  final luna = Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: const Offset(500, 380), radius: 200)),
    Path()..addOval(Rect.fromCircle(center: const Offset(585, 335), radius: 175)),
  );
  canvas.drawPath(luna, Paint()..color = const Color(0xFFF5C26B));

  // Texto: nombre y matrícula.
  _texto(canvas, AppConfig.nombreApp, 128, Colors.white, 640);
  _texto(canvas, AppConfig.matricula, 112, const Color(0xFFF5C26B), 780);

  final imagen = await recorder.endRecording().toImage(_s.toInt(), _s.toInt());
  final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
  File(ruta)
    ..createSync(recursive: true)
    ..writeAsBytesSync(datos!.buffer.asUint8List());
}

/// Dibuja [texto] centrado en [centroY], reduciendo la fuente si no cabe.
void _texto(Canvas canvas, String texto, double tam, Color color, double centroY) {
  const anchoMax = 640.0;
  late TextPainter tp;
  var fuente = tam;
  do {
    tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          fontFamily: _fuente,
          fontSize: fuente,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    fuente -= 4;
  } while (tp.width > anchoMax && fuente > 20);
  tp.paint(canvas, Offset((_s - tp.width) / 2, centroY - tp.height / 2));
}
