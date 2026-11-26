import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../utils/formato.dart';

/// Reproductor compacto de una nota de voz guardada en el dispositivo.
class AudioPlayerTile extends StatefulWidget {
  const AudioPlayerTile({super.key, required this.ruta});

  final String ruta;

  @override
  State<AudioPlayerTile> createState() => _AudioPlayerTileState();
}

class _AudioPlayerTileState extends State<AudioPlayerTile> {
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];

  PlayerState _estado = PlayerState.stopped;
  Duration _posicion = Duration.zero;
  Duration _duracion = Duration.zero;

  @override
  void initState() {
    super.initState();
    _subs.addAll([
      _player.onPlayerStateChanged.listen((s) {
        if (mounted) setState(() => _estado = s);
      }),
      _player.onPositionChanged.listen((p) {
        if (mounted) setState(() => _posicion = p);
      }),
      _player.onDurationChanged.listen((d) {
        if (mounted) setState(() => _duracion = d);
      }),
      _player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _posicion = Duration.zero);
      }),
    ]);
  }

  @override
  void didUpdateWidget(AudioPlayerTile old) {
    super.didUpdateWidget(old);
    if (old.ruta != widget.ruta) {
      _player.stop();
      setState(() {
        _posicion = Duration.zero;
        _duracion = Duration.zero;
      });
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<void> _alternar() async {
    if (_estado == PlayerState.playing) {
      await _player.pause();
    } else if (_estado == PlayerState.paused) {
      await _player.resume();
    } else {
      await _player.play(DeviceFileSource(widget.ruta));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final reproduciendo = _estado == PlayerState.playing;
    final maxMs = _duracion.inMilliseconds.toDouble();
    final valor = _posicion.inMilliseconds.toDouble().clamp(0, maxMs > 0 ? maxMs : 1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        child: Row(
          children: [
            IconButton.filled(
              iconSize: 28,
              tooltip: reproduciendo ? 'Pausar' : 'Reproducir',
              onPressed: _alternar,
              icon: Icon(reproduciendo ? Icons.pause : Icons.play_arrow),
            ),
            Expanded(
              child: Slider(
                value: valor.toDouble(),
                max: maxMs > 0 ? maxMs : 1,
                onChanged: maxMs > 0
                    ? (v) => _player.seek(Duration(milliseconds: v.round()))
                    : null,
              ),
            ),
            Text(
              '${Formato.reloj(_posicion)} / ${Formato.reloj(_duracion)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
