import 'dart:math';

import 'package:flutter/material.dart';

/// Cabecera con un campo de estrellas tenue y estático (barato de pintar).
class CieloHeader extends StatelessWidget {
  const CieloHeader({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.icono = Icons.nights_stay,
    this.trailing,
  });

  final String titulo;
  final String? subtitulo;
  final IconData icono;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.surfaceContainerHigh, c.surface],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _EstrellasPainter(c.primary)),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  Icon(icono, color: c.primary, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (subtitulo != null)
                          Text(
                            subtitulo!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: c.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EstrellasPainter extends CustomPainter {
  _EstrellasPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Semilla fija: siempre la misma constelación, sin parpadeo.
    final rnd = Random(7);
    final paint = Paint();
    for (var i = 0; i < 38; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final r = 0.6 + rnd.nextDouble() * 1.4;
      paint.color = color.withValues(alpha: 0.10 + rnd.nextDouble() * 0.25);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_EstrellasPainter old) => old.color != color;
}
