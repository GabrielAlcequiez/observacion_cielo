import 'dart:io';

import 'package:flutter/material.dart';

import '../../data/cambios.dart';
import '../../data/observacion_repository.dart';
import '../../models/catalogos.dart';
import '../../models/observacion.dart';
import '../../services/export_service.dart';
import '../../services/media_service.dart';
import '../../utils/formato.dart';
import '../../widgets/audio_player_tile.dart';
import '../../widgets/foto_viewer.dart';
import '../../widgets/mapa_observacion.dart';
import 'form_screen.dart';

/// Detalle completo de una observación.
class DetalleScreen extends StatefulWidget {
  const DetalleScreen({super.key, required this.observacionId});

  final int observacionId;

  @override
  State<DetalleScreen> createState() => _DetalleScreenState();
}

class _DetalleScreenState extends State<DetalleScreen> {
  final _repo = ObservacionRepository.instance;
  Observacion? _obs;
  bool _cargando = true;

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
    final o = await _repo.obtener(widget.observacionId);
    if (!mounted) return;
    if (o == null) {
      // Se borró (p. ej. con "Borrar Todo"): volver a la lista.
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _obs = o;
      _cargando = false;
    });
  }

  Future<void> _editar() async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(builder: (_) => FormScreen(observacion: _obs)),
    );
  }

  Future<void> _compartir() async {
    try {
      await ExportService.instance.compartirObservacion(_obs!);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo compartir.')),
      );
    }
  }

  Future<void> _eliminar() async {
    final o = _obs!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar observación?'),
        content: Text('"${o.titulo}" y sus archivos se borrarán del dispositivo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await MediaService.instance.borrarArchivo(o.fotoPath);
    await MediaService.instance.borrarArchivo(o.audioPath);
    await _repo.eliminar(o.id!);
    notificarCambioDatos();
  }

  @override
  Widget build(BuildContext context) {
    final o = _obs;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [
          if (o != null) ...[
            IconButton(
              tooltip: 'Compartir',
              icon: const Icon(Icons.ios_share),
              onPressed: _compartir,
            ),
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit_outlined),
              onPressed: _editar,
            ),
            IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: _eliminar,
            ),
          ],
        ],
      ),
      body: _cargando || o == null
          ? const Center(child: CircularProgressIndicator())
          : _cuerpo(context, o),
    );
  }

  Widget _cuerpo(BuildContext context, Observacion o) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final cat = Catalogos.categoria(o.categoria);
    final cond = Catalogos.condicion(o.condicionesCielo);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        if (o.fotoPath != null) ...[
          GestureDetector(
            onTap: () => FotoViewer.abrir(context, o.fotoPath!),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                File(o.fotoPath!),
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
                cacheWidth: 1000,
                errorBuilder: (_, _, _) => Container(
                  height: 120,
                  color: c.surfaceContainer,
                  child: const Center(child: Icon(Icons.broken_image, size: 40)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(o.titulo, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(avatar: Icon(cat.icono, size: 18), label: Text(o.categoria)),
            Chip(avatar: Icon(cond.icono, size: 18), label: Text(o.condicionesCielo)),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                _Dato(
                  icono: Icons.event,
                  etiqueta: 'Fecha y hora',
                  valor: Formato.fechaHora(o.fechaHora),
                ),
                if (o.duracionSeg != null)
                  _Dato(
                    icono: Icons.timer_outlined,
                    etiqueta: 'Duración estimada',
                    valor: Formato.duracion(o.duracionSeg!),
                  ),
                if ((o.ubicacionTexto ?? '').isNotEmpty)
                  _Dato(
                    icono: Icons.place_outlined,
                    etiqueta: 'Lugar',
                    valor: o.ubicacionTexto!,
                  ),
                if (o.tieneGps)
                  _Dato(
                    icono: Icons.gps_fixed,
                    etiqueta: 'Coordenadas GPS',
                    valor: Formato.coordenadas(o.lat!, o.lng!),
                  ),
                _Dato(
                  icono: Icons.history,
                  etiqueta: 'Registrada',
                  valor: Formato.fechaHora(o.creadoEn),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _Titulo('Descripción', Icons.notes, c),
        const SizedBox(height: 8),
        Text(
          o.descripcion.isEmpty ? 'Sin descripción.' : o.descripcion,
          style: t.bodyLarge?.copyWith(
            height: 1.4,
            color: o.descripcion.isEmpty ? c.onSurfaceVariant : null,
          ),
        ),
        if (o.audioPath != null) ...[
          const SizedBox(height: 20),
          _Titulo('Nota de voz', Icons.mic_none, c),
          const SizedBox(height: 8),
          AudioPlayerTile(ruta: o.audioPath!),
        ],
        const SizedBox(height: 20),
        _Titulo('Ubicación', Icons.map_outlined, c),
        const SizedBox(height: 8),
        if (o.tieneGps)
          MapaObservacion(lat: o.lat!, lng: o.lng!)
        else
          Card(
            child: ListTile(
              leading: Icon(Icons.edit_location_alt_outlined, color: c.primary),
              title: Text(
                (o.ubicacionTexto ?? '').isNotEmpty
                    ? o.ubicacionTexto!
                    : 'Sin ubicación registrada',
              ),
              subtitle: (o.ubicacionTexto ?? '').isNotEmpty
                  ? const Text('Ubicación escrita (sin GPS)')
                  : null,
            ),
          ),
      ],
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, this.icono, this.c);

  final String texto;
  final IconData icono;
  final ColorScheme c;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icono, size: 20, color: c.primary),
      const SizedBox(width: 8),
      Text(
        texto,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: c.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.etiqueta, required this.valor});

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return ListTile(
      dense: true,
      leading: Icon(icono, color: c.secondary),
      title: Text(
        etiqueta,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: c.onSurfaceVariant,
        ),
      ),
      subtitle: Text(valor, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
