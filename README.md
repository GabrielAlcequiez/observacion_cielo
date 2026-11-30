# 🌙 cielo_obs — Observaciones del Cielo

App móvil (Android) para que observadores del cielo de la República Dominicana 🇩🇴 registren,
**de forma rápida y sin conexión**, fenómenos visibles en el cielo: nubes inusuales, fases
lunares, lluvias de meteoros, halos solares, aves migratorias, satélites, etc.

Todo se guarda **solo en el dispositivo** (SQLite). No usa cuentas, nube ni servidores.

---

## ✨ Funciones

| Función | Detalle |
|---|---|
| **Registro rápido** | Título (con sugerencias), fecha y hora, categoría, condiciones del cielo, duración, descripción con dirección (N/S/E/O) |
| **Ubicación** | GPS opcional con precisión; si no hay GPS, se escribe sector/municipio/provincia |
| **Foto y nota de voz** | Opcionales. Se guardan en el almacenamiento interno privado de la app |
| **Listado con filtros** | Por categoría, rango de fechas y lugar (consultas SQL) |
| **Detalle** | Datos completos, foto a pantalla completa, reproductor de voz y mapa |
| **Mapa offline** | Contorno de RD incluido en la app + punto de la observación. Con internet se superpone OpenStreetMap |
| **Acerca de** | Foto, nombre y apellido, matrícula y frase motivadora (editable). Por defecto: Gabriel Alcequiez · 2025-1062, con la foto incluida en la app |
| **Borrar Todo** | Elimina observaciones, fotos, audios, el perfil editado y las preferencias (el perfil vuelve a los datos por defecto). Pide escribir `BORRAR` |
| **Tema** | Noche (por defecto), Día o Sistema |
| **Exportar (opcional)** | Compartir una observación (JSON + foto) o todas (JSON) |

## 📖 Guía de uso rápida

1. En **Observaciones** pulsa **Nueva observación**.
2. Escribe un título (o toca una sugerencia), elige el **tipo** y las **condiciones del cielo**.
3. Pulsa **Usar mi ubicación GPS** o escribe el lugar. Añade foto o nota de voz si quieres.
4. **Guardar observación.** Toca una tarjeta del listado para ver el detalle, editar o eliminar.
5. Usa los **filtros** de arriba del listado (tipo, fechas, lugar) y 🔽 para limpiarlos.
6. Al terminar la jornada: **Ajustes → Borrar Todo** deja el equipo limpio.

> Los permisos (micrófono y ubicación) se piden solo cuando usas esa función. Si los niegas,
> la app sigue funcionando: la ubicación se puede escribir a mano.

## 🔐 Seguridad y privacidad

- Datos y archivos en almacenamiento **interno privado** (no aparecen en la galería).
- `allowBackup="false"` y reglas de extracción: **no se copian a backups en la nube**.
- Sin cuentas, sin analítica y sin red para el funcionamiento base. El permiso `INTERNET` solo se
  usa para los mosaicos opcionales del mapa.
- **Borrar Todo** elimina la base de datos, la carpeta de fotos/audios, los temporales de
  cámara/galería y las preferencias.

## 🧰 Tecnología

- **Flutter 3.47** / **Dart 3.13** · Material 3 · Android (minSdk del SDK de Flutter)
- Estado: repositorios + `setState`/`ValueNotifier` (sin librerías de estado externas)

| Paquete | Uso |
|---|---|
| `sqflite`, `path`, `path_provider` | Base de datos SQLite y rutas internas |
| `image_picker` | Foto con cámara o galería |
| `record`, `audioplayers` | Grabar y reproducir la nota de voz (AAC/m4a) |
| `geolocator` | GPS con tiempo límite |
| `flutter_map`, `latlong2` | Mapa (contorno offline + mosaicos OSM opcionales) |
| `intl`, `flutter_localizations` | Fechas en español (es_DO) |
| `shared_preferences` | Preferencia de tema |
| `share_plus` | Exportar/compartir (opcional) |
| dev: `flutter_launcher_icons`, `sqflite_common_ffi` | Ícono y tests de la BD |

## 🗂️ Estructura

```
lib/
  main.dart, app.dart        # arranque, temas y navegación inferior
  config/app_config.dart     # nombre y MATRÍCULA de la app
  theme/                     # paletas noche/día
  models/                    # Observacion, Perfil, catálogos
  data/                      # SQLite (database, repositorios)
  services/                  # archivos, GPS, ajustes, exportación, borrado total, mapa RD
  screens/                   # observaciones/ (lista, formulario, detalle), perfil/, ajustes
  widgets/                   # tarjeta, filtros, mapa, audio, foto, cabecera…
assets/geo/rd.geojson        # contorno de RD (mapa offline)
assets/icon/                 # ícono generado
tool/generar_icono_test.dart # generador del ícono
test/                        # tests de la BD y del formulario
```

## 🗄️ Base de datos

**`observacion`**: `id` (PK autoincremental), `titulo`, `fecha_hora` (ISO‑8601), `lat`, `lng`,
`ubicacion_texto`, `duracion_seg`, `categoria`, `condiciones_cielo`, `descripcion`, `foto_path`,
`audio_path`, `creado_en`. Índices en `fecha_hora` y `categoria`.

**`perfil`** (una sola fila, `id = 1`): `nombre`, `apellido`, `matricula`, `foto_path`, `frase`.

Las fotos y audios se guardan en `<documentos de la app>/media/` y la BD guarda su ruta.

## ⚙️ Instalación y compilación

Requisitos: Flutter 3.47+ (Dart 3.13+), Android SDK.

```bash
flutter pub get
flutter run                      # en un dispositivo/emulador Android
flutter test                     # tests
flutter build apk --release      # genera build/app/outputs/flutter-apk/app-release.apk
```

### Instalar el APK en un teléfono
1. Copia `app-release.apk` al teléfono (o descárgalo desde el enlace de entrega).
2. Ábrelo y permite **instalar apps de esta fuente** cuando Android lo pida.
3. Instala y abre **cielo_obs_<matrícula>**.

> El APK de release se firma con la clave de depuración (suficiente para esta entrega).
> Para publicar en una tienda habría que crear una clave propia.

## 🪪 Datos del observador y matrícula

Los datos por defecto de **Acerca de** viven en `lib/config/app_config.dart` (`nombre`,
`apellido`, `matricula`) y la foto en `assets/perfil/2x2.jpg` (`AppConfig.fotoAsset`).
Dentro de la app se pueden cambiar desde **Acerca de → Editar perfil**.

Si cambias la matrícula, actualiza estos sitios **antes** de compilar el APK:

1. `lib/config/app_config.dart` → `AppConfig.matricula`
2. `android/app/src/main/AndroidManifest.xml` → `android:label="cielo_obs_<matrícula>"`
3. Regenera el ícono (lee la matrícula de `AppConfig`):

```bash
flutter test tool/generar_icono_test.dart
dart run flutter_launcher_icons
```

## 📴 Funcionamiento offline

Todo el flujo (registrar, listar, filtrar, ver detalle, reproducir voz, mapa con el contorno
de RD, perfil y borrado) funciona **sin internet**. Para comprobarlo, activa el modo avión.
Los mosaicos de OpenStreetMap solo se muestran si hay conexión.

## 🧪 Pruebas

`flutter test` ejecuta pruebas de la base de datos (CRUD, filtros por fecha/categoría/lugar,
borrado total) y del formulario (validaciones).

## 🙏 Créditos

- Contorno de RD: [johan/world.geo.json](https://github.com/johan/world.geo.json) (datos de Natural Earth, dominio público).
- Mapa en línea opcional: © colaboradores de [OpenStreetMap](https://www.openstreetmap.org/copyright).
