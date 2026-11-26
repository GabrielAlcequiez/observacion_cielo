/// Constantes globales de la aplicación.
///
/// La matrícula se define aquí y SOLO aquí (más el `android:label` del
/// manifest y el ícono). Cámbiala antes de generar el ícono y el APK.
class AppConfig {
  AppConfig._();

  static const String nombreApp = 'cielo_obs';

  /// Matrícula del estudiante. Reemplazar `XXXXXXXX` por la real.
  static const String matricula = 'XXXXXXXX';

  static const String version = '0.1.0';

  /// Nombre mostrado del app: `cielo_obs_<matrícula>`.
  static String get nombreCompleto => '${nombreApp}_$matricula';

  /// Frase por defecto del perfil (texto propio de la app).
  static const String fraseDefecto =
      'La curiosidad es el primer instrumento del observador: '
      'mira hacia arriba, pregunta y vuelve a mirar.';
}
