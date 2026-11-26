import 'package:intl/intl.dart';

/// Formatos de fecha y duración en español dominicano.
class Formato {
  Formato._();

  static const String _locale = 'es_DO';

  static String fecha(DateTime d) => DateFormat('d MMM y', _locale).format(d);

  static String fechaHora(DateTime d) =>
      DateFormat("d MMM y · h:mm a", _locale).format(d);

  static String fechaLarga(DateTime d) =>
      DateFormat("EEEE d 'de' MMMM y", _locale).format(d);

  static String hora(DateTime d) => DateFormat('h:mm a', _locale).format(d);

  /// Rango corto para el chip de filtro: "1 may – 3 may".
  static String rango(DateTime desde, DateTime hasta) {
    final f = DateFormat('d MMM', _locale);
    return desde == hasta ? f.format(desde) : '${f.format(desde)} – ${f.format(hasta)}';
  }

  /// 45 -> "45 s"; 90 -> "1 min 30 s"; 600 -> "10 min".
  static String duracion(int segundos) {
    if (segundos < 60) return '$segundos s';
    final min = segundos ~/ 60;
    final seg = segundos % 60;
    return seg == 0 ? '$min min' : '$min min $seg s';
  }

  /// Coordenadas con 5 decimales (~1 m).
  static String coordenadas(double lat, double lng) =>
      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

  /// 75 s -> "01:15" (para el contador de grabación y el reproductor).
  static String reloj(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
