/// Constantes globales de la aplicación.
///
/// La matrícula se define aquí (más el `android:label` del manifest y el
/// ícono). Si la cambias, regenera el ícono y el APK.
class AppConfig {
  AppConfig._();

  static const String nombreApp = 'cielo_obs';

  /// Datos del observador por defecto (se editan en "Acerca de").
  static const String nombre = 'Gabriel';
  static const String apellido = 'Alcequiez';

  /// Matrícula del estudiante.
  static const String matricula = '2025-1062';

  /// Foto por defecto del observador (se incluye dentro de la app).
  static const String fotoAsset = 'assets/perfil/2x2.jpg';

  static const String version = '0.1.0';

  /// Nombre mostrado del app: `cielo_obs_<matrícula>`.
  static String get nombreCompleto => '${nombreApp}_$matricula';

  /// Frase por defecto del perfil (texto propio de la app).
  static const String fraseDefecto =
      'La curiosidad es el primer instrumento del observador: '
      'mira hacia arriba, pregunta y vuelve a mirar.';
}
