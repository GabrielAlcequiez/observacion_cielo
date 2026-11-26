import 'package:sqflite/sqflite.dart';

import '../models/perfil.dart';
import 'database.dart';

/// Acceso al perfil del observador (una sola fila).
class PerfilRepository {
  PerfilRepository._();

  static final PerfilRepository instance = PerfilRepository._();

  static const String _tabla = 'perfil';

  /// Devuelve el perfil guardado o uno por defecto si aún no existe.
  Future<Perfil> obtener() async {
    final db = await AppDatabase.instance.database;
    final filas = await db.query(_tabla, where: 'id = 1');
    return filas.isEmpty ? const Perfil() : Perfil.fromMap(filas.first);
  }

  Future<void> guardar(Perfil perfil) async {
    final db = await AppDatabase.instance.database;
    await db.insert(
      _tabla,
      perfil.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
