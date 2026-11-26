import 'package:flutter/material.dart';

/// Mensaje centrado para listas sin datos o sin resultados.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.titulo,
    required this.mensaje,
    this.icono = Icons.nights_stay_outlined,
    this.accion,
  });

  final String titulo;
  final String mensaje;
  final IconData icono;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Icon(icono, size: 72, color: c.primary.withValues(alpha: 0.85)),
                Positioned(
                  right: -14,
                  top: -6,
                  child: Icon(Icons.star, size: 16, color: c.secondary),
                ),
                Positioned(
                  left: -18,
                  bottom: 2,
                  child: Icon(Icons.star, size: 10, color: c.secondary),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: c.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (accion != null) ...[const SizedBox(height: 20), accion!],
          ],
        ),
      ),
    );
  }
}
