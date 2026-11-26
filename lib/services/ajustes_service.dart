import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias de la app (por ahora solo el tema). Se guardan localmente.
class AjustesService {
  AjustesService._();

  static final AjustesService instance = AjustesService._();

  static const String _claveTema = 'tema';

  /// Noche por defecto, acorde al uso de campo en horas de oscuridad.
  final ValueNotifier<ThemeMode> tema = ValueNotifier(ThemeMode.dark);

  Future<void> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString(_claveTema);
    tema.value = ThemeMode.values.firstWhere(
      (m) => m.name == guardado,
      orElse: () => ThemeMode.dark,
    );
  }

  Future<void> cambiarTema(ThemeMode modo) async {
    tema.value = modo;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_claveTema, modo.name);
  }

  /// Borra todas las preferencias y vuelve al tema por defecto.
  Future<void> restablecer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    tema.value = ThemeMode.dark;
  }
}
