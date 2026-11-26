import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/observacion.dart';

/// Exportación opcional (requiere elegir una app destino; no usa red propia).
class ExportService {
  ExportService._();

  static final ExportService instance = ExportService._();

  /// Comparte una observación: JSON + foto si existe.
  Future<void> compartirObservacion(Observacion o) async {
    final json = const JsonEncoder.withIndent('  ').convert(o.toExportMap());
    final archivoJson = await _escribirTemporal(
      'observacion_${o.id ?? 'nueva'}.json',
      json,
    );
    final archivos = <XFile>[XFile(archivoJson)];
    if (o.fotoPath != null && await File(o.fotoPath!).exists()) {
      archivos.add(XFile(o.fotoPath!));
    }
    await SharePlus.instance.share(
      ShareParams(
        files: archivos,
        subject: o.titulo,
        text: '${o.titulo} — ${o.categoria}',
      ),
    );
  }

  /// Comparte todas las observaciones en un solo JSON.
  Future<void> compartirTodas(List<Observacion> lista) async {
    final json = const JsonEncoder.withIndent('  ').convert({
      'exportado_en': DateTime.now().toIso8601String(),
      'observaciones': lista.map((o) => o.toExportMap()).toList(),
    });
    final archivo = await _escribirTemporal('observaciones_cielo.json', json);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(archivo)], subject: 'Observaciones del cielo'),
    );
  }

  Future<String> _escribirTemporal(String nombre, String contenido) async {
    final dir = await getTemporaryDirectory();
    final ruta = p.join(dir.path, nombre);
    await File(ruta).writeAsString(contenido);
    return ruta;
  }
}
