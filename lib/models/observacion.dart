/// Una observación del cielo. Refleja la tabla `observacion`.
class Observacion {
  const Observacion({
    this.id,
    required this.titulo,
    required this.fechaHora,
    this.lat,
    this.lng,
    this.ubicacionTexto,
    this.duracionSeg,
    required this.categoria,
    required this.condicionesCielo,
    this.descripcion = '',
    this.fotoPath,
    this.audioPath,
    required this.creadoEn,
  });

  final int? id;
  final String titulo;
  final DateTime fechaHora;
  final double? lat;
  final double? lng;
  final String? ubicacionTexto;
  final int? duracionSeg;
  final String categoria;
  final String condicionesCielo;
  final String descripcion;
  final String? fotoPath;
  final String? audioPath;
  final DateTime creadoEn;

  bool get tieneGps => lat != null && lng != null;
  bool get tieneFoto => fotoPath != null;
  bool get tieneAudio => audioPath != null;

  /// Copia con cambios. Para quitar un campo opcional, pasar `quitarX: true`.
  Observacion copyWith({
    int? id,
    String? titulo,
    DateTime? fechaHora,
    double? lat,
    double? lng,
    bool quitarGps = false,
    String? ubicacionTexto,
    bool quitarUbicacionTexto = false,
    int? duracionSeg,
    bool quitarDuracion = false,
    String? categoria,
    String? condicionesCielo,
    String? descripcion,
    String? fotoPath,
    bool quitarFoto = false,
    String? audioPath,
    bool quitarAudio = false,
  }) {
    return Observacion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      fechaHora: fechaHora ?? this.fechaHora,
      lat: quitarGps ? null : (lat ?? this.lat),
      lng: quitarGps ? null : (lng ?? this.lng),
      ubicacionTexto: quitarUbicacionTexto
          ? null
          : (ubicacionTexto ?? this.ubicacionTexto),
      duracionSeg: quitarDuracion ? null : (duracionSeg ?? this.duracionSeg),
      categoria: categoria ?? this.categoria,
      condicionesCielo: condicionesCielo ?? this.condicionesCielo,
      descripcion: descripcion ?? this.descripcion,
      fotoPath: quitarFoto ? null : (fotoPath ?? this.fotoPath),
      audioPath: quitarAudio ? null : (audioPath ?? this.audioPath),
      creadoEn: creadoEn,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'titulo': titulo,
    'fecha_hora': fechaHora.toIso8601String(),
    'lat': lat,
    'lng': lng,
    'ubicacion_texto': ubicacionTexto,
    'duracion_seg': duracionSeg,
    'categoria': categoria,
    'condiciones_cielo': condicionesCielo,
    'descripcion': descripcion,
    'foto_path': fotoPath,
    'audio_path': audioPath,
    'creado_en': creadoEn.toIso8601String(),
  };

  factory Observacion.fromMap(Map<String, Object?> m) => Observacion(
    id: m['id'] as int?,
    titulo: m['titulo'] as String,
    fechaHora: DateTime.parse(m['fecha_hora'] as String),
    lat: (m['lat'] as num?)?.toDouble(),
    lng: (m['lng'] as num?)?.toDouble(),
    ubicacionTexto: m['ubicacion_texto'] as String?,
    duracionSeg: m['duracion_seg'] as int?,
    categoria: m['categoria'] as String,
    condicionesCielo: m['condiciones_cielo'] as String,
    descripcion: (m['descripcion'] as String?) ?? '',
    fotoPath: m['foto_path'] as String?,
    audioPath: m['audio_path'] as String?,
    creadoEn: DateTime.parse(m['creado_en'] as String),
  );

  /// Representación para exportar (JSON). No incluye rutas locales.
  Map<String, Object?> toExportMap() => {
    'titulo': titulo,
    'fecha_hora': fechaHora.toIso8601String(),
    'lat': lat,
    'lng': lng,
    'ubicacion_texto': ubicacionTexto,
    'duracion_seg': duracionSeg,
    'categoria': categoria,
    'condiciones_cielo': condicionesCielo,
    'descripcion': descripcion,
    'tiene_foto': tieneFoto,
    'tiene_audio': tieneAudio,
  };
}
