import 'dart:io';

import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../data/cambios.dart';
import '../../data/perfil_repository.dart';
import '../../models/perfil.dart';
import '../../widgets/cielo_header.dart';
import 'perfil_form_screen.dart';

/// "Acerca de": datos del observador que usa la app.
class AcercaDeScreen extends StatefulWidget {
  const AcercaDeScreen({super.key});

  @override
  State<AcercaDeScreen> createState() => _AcercaDeScreenState();
}

class _AcercaDeScreenState extends State<AcercaDeScreen> {
  Perfil _perfil = const Perfil();
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    cambiosDatos.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    cambiosDatos.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final p = await PerfilRepository.instance.obtener();
    if (!mounted) return;
    setState(() {
      _perfil = p;
      _cargando = false;
    });
  }

  Future<void> _editar() async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(builder: (_) => PerfilFormScreen(perfil: _perfil)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final p = _perfil;

    return Scaffold(
      body: Column(
        children: [
          const CieloHeader(
            titulo: 'Acerca de',
            subtitulo: 'El observador detrás de la app',
            icono: Icons.person_outline,
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                          child: Column(
                            children: [
                              _Avatar(fotoPath: p.fotoPath),
                              const SizedBox(height: 16),
                              Text(
                                p.estaVacio ? 'Observador sin nombre' : p.nombreCompleto,
                                textAlign: TextAlign.center,
                                style: t.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: p.estaVacio ? c.onSurfaceVariant : null,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Chip(
                                avatar: const Icon(Icons.badge_outlined, size: 18),
                                label: Text('Matrícula ${p.matricula}'),
                              ),
                              const SizedBox(height: 20),
                              Icon(Icons.format_quote, color: c.primary, size: 32),
                              Text(
                                p.frase,
                                textAlign: TextAlign.center,
                                style: t.titleMedium?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _editar,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar perfil'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: Column(
                          children: [
                            Icon(Icons.star, size: 14, color: c.secondary),
                            const SizedBox(height: 6),
                            Text(
                              AppConfig.nombreCompleto,
                              style: t.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Versión ${AppConfig.version} · funciona sin internet',
                              style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.fotoPath});

  final String? fotoPath;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    const radio = 62.0;
    final existe = fotoPath != null && File(fotoPath!).existsSync();

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: c.primary, width: 2),
      ),
      child: CircleAvatar(
        radius: radio,
        backgroundColor: c.surfaceContainerHigh,
        backgroundImage: existe
            ? ResizeImage(FileImage(File(fotoPath!)), width: 400)
            : null,
        // Sin foto elegida en la app: foto incluida (assets/perfil/2x2.jpg)
        // y, si aún no existe, un ícono genérico.
        child: existe
            ? null
            : ClipOval(
                child: Image.asset(
                  AppConfig.fotoAsset,
                  width: radio * 2,
                  height: radio * 2,
                  fit: BoxFit.cover,
                  // Retrato vertical: recorta hacia arriba para centrar la cara.
                  alignment: const Alignment(0, -0.35),
                  cacheWidth: 400,
                  errorBuilder: (_, _, _) =>
                      Icon(Icons.person, size: 64, color: c.onSurfaceVariant),
                ),
              ),
      ),
    );
  }
}
