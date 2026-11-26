import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Resultado de pedir la ubicación: o hay coordenadas o hay un mensaje.
class ResultadoUbicacion {
  const ResultadoUbicacion.ok({
    required double this.lat,
    required double this.lng,
    this.precisionM,
  }) : error = null;

  const ResultadoUbicacion.error(String this.error)
    : lat = null,
      lng = null,
      precisionM = null;

  final double? lat;
  final double? lng;
  final double? precisionM;
  final String? error;

  bool get exito => error == null;
}

/// Obtiene la posición GPS con permisos y tiempo límite. Nunca lanza:
/// siempre devuelve un [ResultadoUbicacion] para poder pasar al texto manual.
class LocationService {
  LocationService._();

  static final LocationService instance = LocationService._();

  Future<ResultadoUbicacion> obtener() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const ResultadoUbicacion.error(
          'El GPS está apagado. Actívalo o escribe la ubicación.',
        );
      }

      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied) {
        return const ResultadoUbicacion.error(
          'Permiso de ubicación denegado. Escribe la ubicación a mano.',
        );
      }
      if (permiso == LocationPermission.deniedForever) {
        return const ResultadoUbicacion.error(
          'Permiso de ubicación bloqueado en Ajustes del sistema. '
          'Escribe la ubicación a mano.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return ResultadoUbicacion.ok(
        lat: pos.latitude,
        lng: pos.longitude,
        precisionM: pos.accuracy,
      );
    } on TimeoutException {
      return const ResultadoUbicacion.error(
        'No se obtuvo señal GPS a tiempo. Prueba en un lugar abierto o '
        'escribe la ubicación.',
      );
    } catch (_) {
      return const ResultadoUbicacion.error(
        'No se pudo obtener la ubicación. Escríbela a mano.',
      );
    }
  }
}
