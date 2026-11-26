import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/media_service.dart';
import 'foto_viewer.dart';

/// Elegir/tomar una foto opcional. La copia al almacenamiento privado se hace
/// al elegirla; [onElegida] recibe la ruta ya copiada.
class FotoPicker extends StatefulWidget {
  const FotoPicker({
    super.key,
    required this.ruta,
    required this.onElegida,
    required this.onQuitar,
    this.prefijo = 'foto',
  });

  final String? ruta;
  final ValueChanged<String> onElegida;
  final VoidCallback onQuitar;
  final String prefijo;

  @override
  State<FotoPicker> createState() => _FotoPickerState();
}

class _FotoPickerState extends State<FotoPicker> {
  final _picker = ImagePicker();
  bool _cargando = false;

  Future<void> _elegir(ImageSource origen) async {
    setState(() => _cargando = true);
    try {
      final x = await _picker.pickImage(
        source: origen,
        maxWidth: 1600, // Reduce el peso: ahorra almacenamiento en campo.
        imageQuality: 82,
      );
      if (x == null) return;
      final copia = await MediaService.instance.guardarCopia(
        x.path,
        prefijo: widget.prefijo,
      );
      widget.onElegida(copia);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo obtener la foto.')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _menu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar foto'),
              onTap: () {
                Navigator.pop(ctx);
                _elegir(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () {
                Navigator.pop(ctx);
                _elegir(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ruta = widget.ruta;

    if (_cargando) {
      return const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (ruta == null) {
      return OutlinedButton.icon(
        onPressed: _menu,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Añadir foto'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => FotoViewer.abrir(context, ruta),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              File(ruta),
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: 900,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 120,
                child: Center(child: Icon(Icons.broken_image, size: 40)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton.icon(
              onPressed: _menu,
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Cambiar'),
            ),
            TextButton.icon(
              onPressed: widget.onQuitar,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Quitar'),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
