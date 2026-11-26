import 'package:flutter/material.dart';

import '../../data/cambios.dart';
import '../../data/perfil_repository.dart';
import '../../models/perfil.dart';
import '../../services/media_service.dart';
import '../../widgets/foto_picker.dart';

/// Edita el perfil del observador (foto, nombre, matrícula y frase).
class PerfilFormScreen extends StatefulWidget {
  const PerfilFormScreen({super.key, required this.perfil});

  final Perfil perfil;

  @override
  State<PerfilFormScreen> createState() => _PerfilFormScreenState();
}

class _PerfilFormScreenState extends State<PerfilFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _apellido;
  late final TextEditingController _matricula;
  late final TextEditingController _frase;

  String? _fotoPath;

  /// Foto elegida en esta sesión (se borra si se descarta el formulario).
  String? _fotoNueva;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final p = widget.perfil;
    _nombre = TextEditingController(text: p.nombre);
    _apellido = TextEditingController(text: p.apellido);
    _matricula = TextEditingController(text: p.matricula);
    _frase = TextEditingController(text: p.frase);
    _fotoPath = p.fotoPath;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _matricula.dispose();
    _frase.dispose();
    // Salida sin guardar: no dejar huérfana la foto nueva.
    if (_fotoNueva != null) MediaService.instance.borrarArchivo(_fotoNueva);
    super.dispose();
  }

  void _fotoElegida(String ruta) {
    // Reemplaza una foto nueva anterior de esta misma sesión.
    if (_fotoNueva != null) MediaService.instance.borrarArchivo(_fotoNueva);
    setState(() {
      _fotoNueva = ruta;
      _fotoPath = ruta;
    });
  }

  void _quitarFoto() {
    if (_fotoNueva != null) MediaService.instance.borrarArchivo(_fotoNueva);
    setState(() {
      _fotoNueva = null;
      _fotoPath = null;
    });
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    try {
      final original = widget.perfil;
      final frase = _frase.text.trim();
      final nuevo = Perfil(
        nombre: _nombre.text.trim(),
        apellido: _apellido.text.trim(),
        matricula: _matricula.text.trim(),
        fotoPath: _fotoPath,
        frase: frase.isEmpty ? const Perfil().frase : frase,
      );
      await PerfilRepository.instance.guardar(nuevo);

      if (original.fotoPath != null && original.fotoPath != _fotoPath) {
        await MediaService.instance.borrarArchivo(original.fotoPath);
      }
      _fotoNueva = null; // Ya quedó referenciada en la BD.
      notificarCambioDatos();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el perfil.')),
      );
    }
  }

  String? _requerido(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            FotoPicker(
              ruta: _fotoPath,
              prefijo: 'perfil',
              onElegida: _fotoElegida,
              onQuitar: _quitarFoto,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Nombre *'),
              validator: _requerido,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _apellido,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Apellido *'),
              validator: _requerido,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _matricula,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Matrícula *'),
              validator: _requerido,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _frase,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Frase motivadora',
                helperText: 'Sobre la curiosidad científica y el cielo',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: const Icon(Icons.check),
              label: const Text('Guardar perfil'),
            ),
          ],
        ),
      ),
    );
  }
}
