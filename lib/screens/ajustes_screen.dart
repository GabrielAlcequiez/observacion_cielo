import 'package:flutter/material.dart';

import '../data/cambios.dart';
import '../data/observacion_repository.dart';
import '../services/ajustes_service.dart';
import '../services/export_service.dart';
import '../services/wipe_service.dart';
import '../widgets/cielo_header.dart';

/// Ajustes: tema, exportación opcional y la función de seguridad "Borrar Todo".
class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key, required this.onBorrado});

  /// Se llama después de borrar todo (la app vuelve al listado).
  final VoidCallback onBorrado;

  static const String _palabraClave = 'BORRAR';

  Future<void> _exportar(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final lista = await ObservacionRepository.instance.listar();
      if (lista.isEmpty) {
        messenger.showSnackBar(
          const SnackBar(content: Text('No hay observaciones para exportar.')),
        );
        return;
      }
      await ExportService.instance.compartirTodas(lista);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo exportar.')),
      );
    }
  }

  Future<void> _borrarTodo(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => const _ConfirmarBorrado(palabra: _palabraClave),
    );
    if (confirmado != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await WipeService.instance.borrarTodo();
      notificarCambioDatos();
      onBorrado();
      messenger.showSnackBar(
        const SnackBar(content: Text('Listo: se borró todo del dispositivo.')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo borrar todo. Inténtalo de nuevo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: Column(
        children: [
          const CieloHeader(
            titulo: 'Ajustes',
            subtitulo: 'Apariencia, datos y seguridad',
            icono: Icons.settings_outlined,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Text('Apariencia', style: t.titleSmall?.copyWith(color: c.primary)),
                const SizedBox(height: 10),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: AjustesService.instance.tema,
                  builder: (_, modo, _) => SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto),
                        label: Text('Sistema'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.nights_stay),
                        label: Text('Noche'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.wb_sunny),
                        label: Text('Día'),
                      ),
                    ],
                    selected: {modo},
                    onSelectionChanged: (s) =>
                        AjustesService.instance.cambiarTema(s.first),
                  ),
                ),
                const SizedBox(height: 28),
                Text('Datos', style: t.titleSmall?.copyWith(color: c.primary)),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    leading: Icon(Icons.ios_share, color: c.secondary),
                    title: const Text('Exportar todas (JSON)'),
                    subtitle: const Text(
                      'Opcional. Elige la app con la que compartir el archivo.',
                    ),
                    onTap: () => _exportar(context),
                  ),
                ),
                const SizedBox(height: 28),
                Text('Seguridad', style: t.titleSmall?.copyWith(color: c.error)),
                const SizedBox(height: 10),
                Card(
                  color: c.error.withValues(alpha: 0.10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: c.error.withValues(alpha: 0.5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: c.error),
                            const SizedBox(width: 8),
                            Text(
                              'Borrar Todo',
                              style: t.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: c.error,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Al terminar la jornada, elimina del dispositivo todas las '
                          'observaciones, fotos, notas de voz, el perfil y las '
                          'preferencias. No se puede deshacer.',
                          style: t.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: () => _borrarTodo(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: c.error,
                            foregroundColor: c.onError,
                          ),
                          icon: const Icon(Icons.delete_forever),
                          label: const Text('Borrar Todo'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Icon(Icons.lock_outline, size: 18, color: c.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tus datos viven solo en este dispositivo: sin cuentas, '
                        'sin nube y sin copias de seguridad automáticas.',
                        style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Diálogo que exige escribir la palabra clave para evitar borrados por error.
class _ConfirmarBorrado extends StatefulWidget {
  const _ConfirmarBorrado({required this.palabra});

  final String palabra;

  @override
  State<_ConfirmarBorrado> createState() => _ConfirmarBorradoState();
}

class _ConfirmarBorradoState extends State<_ConfirmarBorrado> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final habilitado = _ctrl.text.trim() == widget.palabra;

    return AlertDialog(
      icon: Icon(Icons.delete_forever, color: c.error, size: 36),
      title: const Text('¿Borrar todo?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Se eliminarán de forma permanente las observaciones, fotos, '
            'audios, el perfil y las preferencias de este dispositivo.',
          ),
          const SizedBox(height: 16),
          Text('Escribe ${widget.palabra} para confirmar:'),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: widget.palabra),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: habilitado ? () => Navigator.pop(context, true) : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: c.error,
            foregroundColor: c.onError,
          ),
          child: const Text('Borrar Todo'),
        ),
      ],
    );
  }
}
