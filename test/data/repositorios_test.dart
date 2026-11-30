import 'package:flutter_test/flutter_test.dart';
import 'package:observacion_cielo/data/database.dart';
import 'package:observacion_cielo/data/observacion_repository.dart';
import 'package:observacion_cielo/data/perfil_repository.dart';
import 'package:observacion_cielo/models/observacion.dart';
import 'package:observacion_cielo/models/perfil.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Observacion _obs(
  String titulo,
  DateTime fecha, {
  String categoria = 'Astronomía',
  String? lugar,
  double? lat,
  double? lng,
}) => Observacion(
  titulo: titulo,
  fechaHora: fecha,
  categoria: categoria,
  condicionesCielo: 'Despejado',
  ubicacionTexto: lugar,
  lat: lat,
  lng: lng,
  creadoEn: DateTime(2026, 1, 1),
);

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final repo = ObservacionRepository.instance;

  setUp(() async {
    // BD en memoria, nueva para cada test.
    await AppDatabase.instance.cerrar();
    AppDatabase.instance.rutaAlterna = inMemoryDatabasePath;
  });

  tearDown(() => AppDatabase.instance.cerrar());

  test('inserta, obtiene, actualiza y elimina', () async {
    final id = await repo.insertar(
      _obs('Halo solar', DateTime(2026, 5, 1, 10, 30), lat: 18.5, lng: -69.9),
    );
    var o = await repo.obtener(id);
    expect(o, isNotNull);
    expect(o!.titulo, 'Halo solar');
    expect(o.tieneGps, isTrue);
    expect(o.fechaHora, DateTime(2026, 5, 1, 10, 30));

    await repo.actualizar(o.copyWith(titulo: 'Halo 22°', quitarGps: true));
    o = await repo.obtener(id);
    expect(o!.titulo, 'Halo 22°');
    expect(o.tieneGps, isFalse);

    await repo.eliminar(id);
    expect(await repo.obtener(id), isNull);
    expect(await repo.contar(), 0);
  });

  test('lista ordenada por fecha descendente', () async {
    await repo.insertar(_obs('A', DateTime(2026, 1, 1)));
    await repo.insertar(_obs('C', DateTime(2026, 3, 1)));
    await repo.insertar(_obs('B', DateTime(2026, 2, 1)));
    final r = await repo.listar();
    expect(r.map((o) => o.titulo), ['C', 'B', 'A']);
  });

  test('filtra por rango de fechas (inclusive de ambos días)', () async {
    await repo.insertar(_obs('antes', DateTime(2026, 4, 30, 23, 59)));
    await repo.insertar(_obs('inicio', DateTime(2026, 5, 1, 0, 0)));
    await repo.insertar(_obs('fin', DateTime(2026, 5, 3, 23, 59)));
    await repo.insertar(_obs('despues', DateTime(2026, 5, 4, 0, 0)));

    final r = await repo.listar(
      filtro: FiltroObservaciones(
        desde: DateTime(2026, 5, 1),
        hasta: DateTime(2026, 5, 3),
      ),
    );
    expect(r.map((o) => o.titulo).toSet(), {'inicio', 'fin'});
  });

  test('filtra por categoría y por lugar', () async {
    await repo.insertar(
      _obs('1', DateTime(2026, 1, 1), categoria: 'Aves', lugar: 'Santo Domingo Este'),
    );
    await repo.insertar(
      _obs('2', DateTime(2026, 1, 2), categoria: 'Astronomía', lugar: 'Jarabacoa, La Vega'),
    );
    await repo.insertar(_obs('3', DateTime(2026, 1, 3), categoria: 'Aves'));

    final aves = await repo.listar(
      filtro: const FiltroObservaciones(categoria: 'Aves'),
    );
    expect(aves.map((o) => o.titulo).toSet(), {'1', '3'});

    final lugar = await repo.listar(
      filtro: const FiltroObservaciones(lugar: 'jarabacoa'),
    );
    expect(lugar.map((o) => o.titulo), ['2']);

    final combinado = await repo.listar(
      filtro: const FiltroObservaciones(categoria: 'Aves', lugar: 'santo'),
    );
    expect(combinado.map((o) => o.titulo), ['1']);
  });

  test('el filtro de lugar trata % y _ como texto literal', () async {
    await repo.insertar(_obs('x', DateTime(2026, 1, 1), lugar: 'Sector 100%'));
    await repo.insertar(_obs('y', DateTime(2026, 1, 2), lugar: 'Sector 1000'));
    final r = await repo.listar(
      filtro: const FiltroObservaciones(lugar: '100%'),
    );
    expect(r.map((o) => o.titulo), ['x']);
  });

  test('perfil: devuelve valores por defecto y guarda una sola fila', () async {
    final perfiles = PerfilRepository.instance;
    final porDefecto = await perfiles.obtener();
    expect(porDefecto.nombreCompleto, 'Gabriel Alcequiez');
    expect(porDefecto.matricula, '2025-1062');

    await perfiles.guardar(
      const Perfil(nombre: 'Ana', apellido: 'Pérez', matricula: '20241234'),
    );
    await perfiles.guardar(
      const Perfil(nombre: 'Ana', apellido: 'Gómez', matricula: '20241234'),
    );
    final p = await perfiles.obtener();
    expect(p.nombreCompleto, 'Ana Gómez');
    expect(p.matricula, '20241234');
  });

  test('eliminar la BD deja todo vacío', () async {
    await repo.insertar(_obs('a', DateTime(2026, 1, 1)));
    await PerfilRepository.instance.guardar(const Perfil(nombre: 'Ana'));
    await AppDatabase.instance.eliminarArchivo();
    expect(await repo.contar(), 0);
    // El perfil editado desaparece: vuelve a los datos por defecto de la app.
    final perfil = await PerfilRepository.instance.obtener();
    expect(perfil.nombre, isNot('Ana'));
    expect(perfil.nombreCompleto, 'Gabriel Alcequiez');
  });
}
