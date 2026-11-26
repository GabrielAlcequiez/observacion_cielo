import 'package:flutter/material.dart';

import '../../data/cambios.dart';
import '../../data/observacion_repository.dart';
import '../../models/observacion.dart';
import '../../widgets/cielo_header.dart';
import '../../widgets/estado_vacio.dart';
import '../../widgets/filtros_bar.dart';
import '../../widgets/observacion_card.dart';
import 'detalle_screen.dart';
import 'form_screen.dart';

/// Listado de observaciones con filtros por fecha, categoría y lugar.
class ListaScreen extends StatefulWidget {
  const ListaScreen({super.key});

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  final _repo = ObservacionRepository.instance;

  List<Observacion> _items = const [];
  int _total = 0;
  bool _cargando = true;
  FiltroObservaciones _filtro = const FiltroObservaciones();
  int _peticion = 0;

  @override
  void initState() {
    super.initState();
    cambiosDatos.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    cambiosDatos.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final mia = ++_peticion;
    final items = await _repo.listar(filtro: _filtro);
    final total = await _repo.contar();
    // Ignora respuestas viejas si el usuario cambió el filtro mientras tanto.
    if (!mounted || mia != _peticion) return;
    setState(() {
      _items = items;
      _total = total;
      _cargando = false;
    });
  }

  void _cambiarFiltro(FiltroObservaciones f) {
    _filtro = f;
    _cargar();
  }

  Future<void> _nueva() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<bool>(builder: (_) => const FormScreen()));
  }

  void _abrir(Observacion o) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetalleScreen(observacionId: o.id!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nueva,
        icon: const Icon(Icons.add),
        label: const Text('Nueva observación'),
      ),
      body: Column(
        children: [
          CieloHeader(
            titulo: 'Observaciones del cielo',
            subtitulo: _total == 1 ? '1 registro' : '$_total registros',
          ),
          FiltrosBar(filtro: _filtro, onChanged: _cambiarFiltro),
          Expanded(child: _contenido()),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (_cargando) return const Center(child: CircularProgressIndicator());

    if (_total == 0) {
      return const EstadoVacio(
        titulo: 'Aún no hay observaciones',
        mensaje:
            'Registra tu primer avistamiento con el botón de abajo. '
            'Todo se guarda en tu dispositivo y funciona sin internet.',
      );
    }

    if (_items.isEmpty) {
      return EstadoVacio(
        icono: Icons.search_off,
        titulo: 'Sin resultados',
        mensaje: 'Ninguna observación coincide con los filtros.',
        accion: OutlinedButton.icon(
          onPressed: () => _cambiarFiltro(const FiltroObservaciones()),
          icon: const Icon(Icons.filter_alt_off),
          label: const Text('Quitar filtros'),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => ObservacionCard(
        observacion: _items[i],
        onTap: () => _abrir(_items[i]),
      ),
    );
  }
}
