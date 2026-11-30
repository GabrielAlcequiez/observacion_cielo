import '../config/app_config.dart';

/// Perfil del observador (una sola fila, `id = 1`). Refleja la tabla `perfil`.
class Perfil {
  const Perfil({
    this.nombre = AppConfig.nombre,
    this.apellido = AppConfig.apellido,
    this.matricula = AppConfig.matricula,
    this.fotoPath,
    this.frase = AppConfig.fraseDefecto,
  });

  final String nombre;
  final String apellido;
  final String matricula;
  final String? fotoPath;
  final String frase;

  String get nombreCompleto => '$nombre $apellido'.trim();
  bool get estaVacio => nombre.isEmpty && apellido.isEmpty;

  Perfil copyWith({
    String? nombre,
    String? apellido,
    String? matricula,
    String? fotoPath,
    bool quitarFoto = false,
    String? frase,
  }) {
    return Perfil(
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      matricula: matricula ?? this.matricula,
      fotoPath: quitarFoto ? null : (fotoPath ?? this.fotoPath),
      frase: frase ?? this.frase,
    );
  }

  Map<String, Object?> toMap() => {
    'id': 1,
    'nombre': nombre,
    'apellido': apellido,
    'matricula': matricula,
    'foto_path': fotoPath,
    'frase': frase,
  };

  factory Perfil.fromMap(Map<String, Object?> m) => Perfil(
    nombre: (m['nombre'] as String?) ?? AppConfig.nombre,
    apellido: (m['apellido'] as String?) ?? AppConfig.apellido,
    matricula: (m['matricula'] as String?) ?? AppConfig.matricula,
    fotoPath: m['foto_path'] as String?,
    frase: (m['frase'] as String?) ?? AppConfig.fraseDefecto,
  );
}
