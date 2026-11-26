import 'package:flutter/material.dart';

/// Opción de catálogo: texto guardado en la BD + ícono para la interfaz.
class Opcion {
  const Opcion(this.etiqueta, this.icono);

  final String etiqueta;
  final IconData icono;
}

/// Catálogos cerrados de la app. En la BD se guarda la etiqueta como texto.
class Catalogos {
  Catalogos._();

  static const List<Opcion> categorias = [
    Opcion('Fenómeno atmosférico', Icons.cloud_outlined),
    Opcion('Astronomía', Icons.nightlight_round),
    Opcion('Aves', Icons.flutter_dash),
    Opcion('Aeronave/Objeto artificial', Icons.flight),
    Opcion('Otro', Icons.auto_awesome),
  ];

  static const List<Opcion> condiciones = [
    Opcion('Despejado', Icons.wb_sunny_outlined),
    Opcion('Parcialmente nublado', Icons.wb_cloudy_outlined),
    Opcion('Nublado', Icons.cloud),
    Opcion('Bruma', Icons.blur_on),
    Opcion('Lluvia ligera', Icons.grain),
  ];

  /// Ideas rápidas para el título (se escriben con un toque).
  static const List<String> titulosSugeridos = [
    'Halo solar',
    'Nube lenticular',
    'Satélite Starlink',
    'Luna llena',
    'Lluvia de meteoros',
    'Arcoíris',
  ];

  static const List<String> direcciones = ['Norte', 'Sur', 'Este', 'Oeste'];

  static Opcion categoria(String etiqueta) => categorias.firstWhere(
    (o) => o.etiqueta == etiqueta,
    orElse: () => categorias.last,
  );

  static Opcion condicion(String etiqueta) => condiciones.firstWhere(
    (o) => o.etiqueta == etiqueta,
    orElse: () => condiciones.first,
  );
}
