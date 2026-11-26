import '../data/database.dart';
import 'ajustes_service.dart';
import 'media_service.dart';

/// "Borrar Todo": deja el dispositivo limpio de datos de la app.
///
/// Elimina la base de datos (observaciones y perfil), la carpeta de
/// fotos/audios, los restos temporales de cámara/galería y las preferencias.
class WipeService {
  WipeService._();

  static final WipeService instance = WipeService._();

  Future<void> borrarTodo() async {
    await AppDatabase.instance.eliminarArchivo();
    await MediaService.instance.borrarTodo();
    await MediaService.instance.limpiarTemporales();
    await AjustesService.instance.restablecer();
  }
}
