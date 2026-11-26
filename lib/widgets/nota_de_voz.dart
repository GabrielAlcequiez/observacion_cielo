import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:record/record.dart';

import '../services/media_service.dart';
import '../utils/formato.dart';
import 'audio_player_tile.dart';

/// Grabar, escuchar y quitar la nota de voz (opcional) de una observación.
class NotaDeVoz extends StatefulWidget {
  const NotaDeVoz({
    super.key,
    required this.ruta,
    required this.onGrabada,
    required this.onQuitar,
  });

  final String? ruta;
  final ValueChanged<String> onGrabada;
  final VoidCallback onQuitar;

  @override
  State<NotaDeVoz> createState() => _NotaDeVozState();
}

class _NotaDeVozState extends State<NotaDeVoz> {
  /// Tope por nota para no llenar el almacenamiento del equipo.
  static const Duration _maximo = Duration(minutes: 5);

  final AudioRecorder _recorder = AudioRecorder();
  Timer? _timer;
  bool _grabando = false;
  Duration _transcurrido = Duration.zero;
  String? _rutaEnCurso;

  @override
  void dispose() {
    _timer?.cancel();
    final enCurso = _rutaEnCurso;
    if (_grabando) {
      // Salió de la pantalla grabando: descartar el audio parcial.
      _recorder.cancel().whenComplete(() {
        MediaService.instance.borrarArchivo(enCurso);
        _recorder.dispose();
      });
    } else {
      _recorder.dispose();
    }
    super.dispose();
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _iniciar() async {
    try {
      if (!await _recorder.hasPermission()) {
        _aviso('Sin permiso de micrófono. Actívalo en Ajustes del sistema.');
        return;
      }
      final ruta = await MediaService.instance.nuevaRutaAudio();
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: ruta,
      );
      _rutaEnCurso = ruta;
      setState(() {
        _grabando = true;
        _transcurrido = Duration.zero;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _transcurrido += const Duration(seconds: 1));
        if (_transcurrido >= _maximo) _detener();
      });
    } catch (_) {
      _aviso('No se pudo iniciar la grabación.');
    }
  }

  Future<void> _detener() async {
    _timer?.cancel();
    try {
      final ruta = await _recorder.stop();
      setState(() => _grabando = false);
      if (ruta != null && await File(ruta).exists()) {
        widget.onGrabada(ruta);
      }
    } catch (_) {
      setState(() => _grabando = false);
      _aviso('No se pudo guardar la grabación.');
    }
    _rutaEnCurso = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    if (_grabando) {
      return Card(
        color: c.error.withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(Icons.fiber_manual_record, color: c.error),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Grabando… ${Formato.reloj(_transcurrido)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: _detener,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: c.error,
                  foregroundColor: c.onError,
                ),
                icon: const Icon(Icons.stop),
                label: const Text('Detener'),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.ruta == null) {
      return OutlinedButton.icon(
        onPressed: _iniciar,
        icon: const Icon(Icons.mic_none),
        label: const Text('Grabar nota de voz'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AudioPlayerTile(ruta: widget.ruta!),
        TextButton.icon(
          onPressed: widget.onQuitar,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Eliminar nota de voz'),
          style: TextButton.styleFrom(foregroundColor: c.error),
        ),
      ],
    );
  }
}
