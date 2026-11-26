import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/mapa_rd.dart';

/// Mapa básico con el punto de la observación.
///
/// Funciona SIN internet: dibuja el contorno de RD incluido en la app.
/// Si hay conexión, los tiles de OpenStreetMap se superponen al contorno;
/// si fallan, simplemente no se pintan y el contorno sigue visible.
class MapaObservacion extends StatelessWidget {
  const MapaObservacion({super.key, required this.lat, required this.lng});

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final punto = LatLng(lat, lng);
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 240,
        child: FutureBuilder<List<List<LatLng>>>(
          future: MapaRd.contornos(),
          builder: (context, snap) {
            final contornos = snap.data ?? const <List<LatLng>>[];
            return FlutterMap(
              options: MapOptions(
                initialCenter: punto,
                initialZoom: 8.5,
                minZoom: 5,
                maxZoom: 17,
                backgroundColor: oscuro
                    ? const Color(0xFF0F1838)
                    : const Color(0xFFCFE3F5),
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                PolygonLayer(
                  polygons: [
                    for (final anillo in contornos)
                      Polygon(
                        points: anillo,
                        color: c.primary.withValues(alpha: oscuro ? 0.18 : 0.22),
                        borderColor: c.primary,
                        borderStrokeWidth: 1.4,
                      ),
                  ],
                ),
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.gabrielalcequiez.cielo_obs',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: punto,
                      width: 44,
                      height: 44,
                      alignment: Alignment.topCenter,
                      child: Icon(
                        Icons.location_on,
                        size: 44,
                        color: c.error,
                        shadows: const [
                          Shadow(blurRadius: 6, color: Colors.black54),
                        ],
                      ),
                    ),
                  ],
                ),
                const SimpleAttributionWidget(
                  source: Text('© OpenStreetMap'),
                  backgroundColor: Color(0xB3FFFFFF),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
