import '../models/observacion.dart';
import 'database.dart';

/// Filtros del listado. Todos son opcionales y se combinan con AND.
class FiltroObservaciones {
  const FiltroObservaciones({this.desde, this.hasta, this.categoria, this.lugar});

  /// Día inicial (inclusive).
  final DateTime? desde;

  /// Día final (inclusive).
  final DateTime? hasta;
  final String? categoria;

  /// Texto a buscar dentro de la ubicación escrita.
  final String? lugar;

  bool get activo =>
      desde != null ||
      hasta != null ||
      categoria != null ||
      (lugar != null && lugar!.trim().isNotEmpty);

  FiltroObservaciones copyWith({
    DateTime? desde,
    DateTime? hasta,
    bool quitarFechas = false,
    String? categoria,
    bool quitarCategoria = false,
    String? lugar,
  }) {
    return FiltroObservaciones(
      desde: quitarFechas ? null : (desde ?? this.desde),
      hasta: quitarFechas ? null : (hasta ?? this.hasta),
      categoria: quitarCategoria ? null : (categoria ?? this.categoria),
      lugar: lugar ?? this.lugar,
    );
  }
}

/// CRUD de observaciones. Los filtros se resuelven en SQL.
class ObservacionRepository {
  ObservacionRepository._();

  static final ObservacionRepository instance = ObservacionRepository._();

  static const String _tabla = 'observacion';

  Future<List<Observacion>> listar({
    FiltroObservaciones filtro = const FiltroObservaciones(),
  }) async {
    final db = await AppDatabase.instance.database;
    final condiciones = <String>[];
    final args = <Object?>[];

    if (filtro.desde != null) {
      final d = filtro.desde!;
      condiciones.add('fecha_hora >= ?');
      args.add(DateTime(d.year, d.month, d.day).toIso8601String());
    }
    if (filtro.hasta != null) {
      final h = filtro.hasta!;
      // Hasta el final del día: menor que el inicio del día siguiente.
      condiciones.add('fecha_hora < ?');
      args.add(DateTime(h.year, h.month, h.day + 1).toIso8601String());
    }
    if (filtro.categoria != null) {
      condiciones.add('categoria = ?');
      args.add(filtro.categoria);
    }
    final lugar = filtro.lugar?.trim() ?? '';
    if (lugar.isNotEmpty) {
      condiciones.add(r"ubicacion_texto LIKE ? ESCAPE '\'");
      args.add('%${_escaparLike(lugar)}%');
    }

    final filas = await db.query(
      _tabla,
      where: condiciones.isEmpty ? null : condiciones.join(' AND '),
      whereArgs: args,
      orderBy: 'fecha_hora DESC, id DESC',
    );
    return filas.map(Observacion.fromMap).toList();
  }

  Future<Observacion?> obtener(int id) async {
    final db = await AppDatabase.instance.database;
    final filas = await db.query(_tabla, where: 'id = ?', whereArgs: [id]);
    return filas.isEmpty ? null : Observacion.fromMap(filas.first);
  }

  Future<int> insertar(Observacion o) async {
    final db = await AppDatabase.instance.database;
    final datos = o.toMap()..remove('id');
    return db.insert(_tabla, datos);
  }

  Future<void> actualizar(Observacion o) async {
    final db = await AppDatabase.instance.database;
    final datos = o.toMap()..remove('id');
    await db.update(_tabla, datos, where: 'id = ?', whereArgs: [o.id]);
  }

  Future<void> eliminar(int id) async {
    final db = await AppDatabase.instance.database;
    await db.delete(_tabla, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> contar() async {
    final db = await AppDatabase.instance.database;
    final r = await db.rawQuery('SELECT COUNT(*) AS n FROM $_tabla');
    return (r.first['n'] as int?) ?? 0;
  }

  static String _escaparLike(String s) => s
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}
