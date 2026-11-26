import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Gestiona los archivos (fotos y audios) en el almacenamiento interno
/// privado de la app: `<documentos>/media/`. No aparecen en la galería.
class MediaService {
  MediaService._();

  static final MediaService instance = MediaService._();

  Future<Directory> _carpeta() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'media'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String _nombreUnico(String prefijo, String extension) {
    final ts = DateTime.now().microsecondsSinceEpoch;
    return '${prefijo}_$ts$extension';
  }

  /// Copia [origen] a la carpeta privada y devuelve la nueva ruta.
  /// Si el original estaba en caché temporal (cámara/galería), lo elimina.
  Future<String> guardarCopia(String origen, {String prefijo = 'foto'}) async {
    final dir = await _carpeta();
    final ext = p.extension(origen).isEmpty ? '.jpg' : p.extension(origen);
    final destino = p.join(dir.path, _nombreUnico(prefijo, ext));
    await File(origen).copy(destino);

    final temp = (await getTemporaryDirectory()).path;
    if (p.isWithin(temp, origen)) {
      await _borrarSilencioso(origen);
    }
    return destino;
  }

  /// Ruta nueva donde grabar una nota de voz (m4a/AAC).
  Future<String> nuevaRutaAudio() async {
    final dir = await _carpeta();
    return p.join(dir.path, _nombreUnico('audio', '.m4a'));
  }

  /// Elimina un archivo SOLO si está dentro de la carpeta de la app.
  Future<void> borrarArchivo(String? ruta) async {
    if (ruta == null) return;
    final dir = await _carpeta();
    if (p.isWithin(dir.path, ruta)) {
      await _borrarSilencioso(ruta);
    }
  }

  /// Elimina toda la carpeta `media/`.
  Future<void> borrarTodo() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'media'));
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// Vacía la caché temporal (restos de la cámara/galería).
  Future<void> limpiarTemporales() async {
    final temp = await getTemporaryDirectory();
    if (!await temp.exists()) return;
    await for (final e in temp.list()) {
      try {
        await e.delete(recursive: true);
      } catch (_) {
        // Archivo en uso: no es crítico.
      }
    }
  }

  Future<void> _borrarSilencioso(String ruta) async {
    try {
      final f = File(ruta);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Ignorar: el archivo puede estar en uso o ya no existir.
    }
  }
}
