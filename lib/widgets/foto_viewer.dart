import 'dart:io';

import 'package:flutter/material.dart';

/// Visor a pantalla completa con zoom (pellizco).
class FotoViewer extends StatelessWidget {
  const FotoViewer({super.key, required this.ruta});

  final String ruta;

  static Future<void> abrir(BuildContext context, String ruta) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => FotoViewer(ruta: ruta)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: InteractiveViewer(
          maxScale: 5,
          child: Image.file(
            File(ruta),
            errorBuilder: (_, _, _) => const Icon(
              Icons.broken_image,
              color: Colors.white54,
              size: 64,
            ),
          ),
        ),
      ),
    );
  }
}
