import 'package:flutter/foundation.dart';

/// Aviso global de que los datos cambiaron (guardar, borrar, perfil, wipe).
/// Las pantallas que muestran datos escuchan esto y se recargan.
final ValueNotifier<int> cambiosDatos = ValueNotifier<int>(0);

void notificarCambioDatos() => cambiosDatos.value++;
