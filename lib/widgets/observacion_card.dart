import 'dart:io';

import 'package:flutter/material.dart';

import '../models/catalogos.dart';
import '../models/observacion.dart';
import '../utils/formato.dart';

/// Tarjeta de una observación en el listado.
class ObservacionCard extends StatelessWidget {
  const ObservacionCard({super.key, required this.observacion, this.onTap});

  final Observacion observacion;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final o = observacion;
    final cat = Catalogos.categoria(o.categoria);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _Miniatura(fotoPath: o.fotoPath, icono: cat.icono),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formato.fechaHora(o.fechaHora),
                      style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                    ),
                    if ((o.ubicacionTexto ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        o.ubicacionTexto!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      o.categoria,
                      style: t.labelSmall?.copyWith(color: c.secondary),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (o.tieneFoto) _Marca(Icons.photo_camera_outlined, c),
                  if (o.tieneAudio) _Marca(Icons.mic_none, c),
                  if (o.tieneGps) _Marca(Icons.place_outlined, c),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca(this.icono, this.c);

  final IconData icono;
  final ColorScheme c;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Icon(icono, size: 18, color: c.onSurfaceVariant),
  );
}

class _Miniatura extends StatelessWidget {
  const _Miniatura({required this.fotoPath, required this.icono});

  final String? fotoPath;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    const tam = 60.0;
    final fondo = Container(
      width: tam,
      height: tam,
      decoration: BoxDecoration(
        color: c.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icono, color: c.primary, size: 28),
    );
    if (fotoPath == null) return fondo;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.file(
        File(fotoPath!),
        width: tam,
        height: tam,
        fit: BoxFit.cover,
        // Decodifica a tamaño de miniatura: ahorra memoria con muchas fotos.
        cacheWidth: 160,
        errorBuilder: (_, _, _) => fondo,
      ),
    );
  }
}
