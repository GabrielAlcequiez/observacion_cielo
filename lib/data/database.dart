import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Acceso único a la base de datos SQLite local.
///
/// Esquema según la guía de la tarea: tablas `observacion` y `perfil`.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const String _nombreArchivo = 'cielo_obs.db';
  static const int _version = 1;

  Database? _db;

  /// Solo para tests: ruta alterna (p. ej. `inMemoryDatabasePath`).
  String? rutaAlterna;

  Future<Database> get database async => _db ??= await _abrir();

  Future<String> get _ruta async =>
      rutaAlterna ?? p.join(await getDatabasesPath(), _nombreArchivo);

  Future<Database> _abrir() async {
    return openDatabase(
      await _ruta,
      version: _version,
      onCreate: _crear,
    );
  }

  Future<void> _crear(Database db, int version) async {
    await db.execute('''
      CREATE TABLE observacion (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        fecha_hora TEXT NOT NULL,
        lat REAL,
        lng REAL,
        ubicacion_texto TEXT,
        duracion_seg INTEGER,
        categoria TEXT NOT NULL,
        condiciones_cielo TEXT NOT NULL,
        descripcion TEXT NOT NULL DEFAULT '',
        foto_path TEXT,
        audio_path TEXT,
        creado_en TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_observacion_fecha ON observacion(fecha_hora)',
    );
    await db.execute(
      'CREATE INDEX idx_observacion_categoria ON observacion(categoria)',
    );
    await db.execute('''
      CREATE TABLE perfil (
        id INTEGER PRIMARY KEY,
        nombre TEXT NOT NULL,
        apellido TEXT NOT NULL,
        matricula TEXT NOT NULL,
        foto_path TEXT,
        frase TEXT NOT NULL
      )
    ''');
  }

  /// Cierra la conexión (se reabre sola en el siguiente acceso).
  Future<void> cerrar() async {
    await _db?.close();
    _db = null;
  }

  /// Cierra y elimina el archivo de la BD. La próxima apertura crea una vacía.
  Future<void> eliminarArchivo() async {
    await cerrar();
    final ruta = await _ruta;
    if (ruta != inMemoryDatabasePath) {
      await deleteDatabase(ruta);
    }
  }
}
