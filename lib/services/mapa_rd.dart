import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

/// Contorno de la República Dominicana incluido como asset, para mostrar
/// un mapa básico SIN internet. (Datos GeoJSON de dominio público.)
class MapaRd {
  MapaRd._();

  static Future<List<List<LatLng>>>? _cache;

  static Future<List<List<LatLng>>> contornos() => _cache ??= _cargar();

  static Future<List<List<LatLng>>> _cargar() async {
    final texto = await rootBundle.loadString('assets/geo/rd.geojson');
    final json = jsonDecode(texto) as Map<String, dynamic>;
    final anillos = <List<LatLng>>[];

    void agregarAnillo(List<dynamic> anillo) {
      anillos.add([
        for (final c in anillo)
          LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
      ]);
    }

    for (final f in (json['features'] as List<dynamic>)) {
      final g = (f as Map<String, dynamic>)['geometry'] as Map<String, dynamic>;
      final coords = g['coordinates'] as List<dynamic>;
      if (g['type'] == 'Polygon') {
        agregarAnillo(coords.first as List<dynamic>);
      } else if (g['type'] == 'MultiPolygon') {
        for (final poligono in coords) {
          agregarAnillo((poligono as List<dynamic>).first as List<dynamic>);
        }
      }
    }
    return anillos;
  }
}
