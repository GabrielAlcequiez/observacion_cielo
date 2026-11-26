# 📱 Tarea: App móvil para Observaciones del Cielo

## 🎯 Objetivos de Aprendizaje
- ✅ Desarrollar habilidades en el manejo de bases de datos locales en aplicaciones móviles.
- ✅ Aplicar principios de diseño de interfaz de usuario para entornos operativos reales.
- ✅ Implementar medidas de seguridad y privacidad en aplicaciones usadas en campo.

---

## 📌 Descripción de la Tarea
Desarrolla una aplicación móvil dirigida a observadores del cielo en República Dominicana 🇩🇴. Las personas registrarán, de forma rápida y sin conexión, fenómenos o eventos visibles en el cielo (nubes inusuales, fases lunares, lluvias de meteoros, halos solares, alineaciones, aves migratorias en vuelo, etc.).

---

## 📝 Registro de Observaciones
Datos a registrar (los que se logren recopilar):
- 🌠 **Título de la observación:** (ej.: “Halo solar”, “Nube lenticular”, “Satélite Starlink”)
- 🕒 **Fecha y hora** de la observación
- 📍 **Ubicación GPS:** (opcional; capturable desde el dispositivo)
- ⏱️ **Duración estimada:** (en segundos o minutos, si aplica)
- 🗂️ **Tipo / categoría:** (ej.: “Fenómeno atmosférico”, “Astronomía”, “Aves”, “Aeronave/Objeto artificial”)
- 🌤️ **Condiciones del cielo:** (despejado, nublado, bruma, lluvia ligera)
- 📝 **Descripción detallada:** (qué se vio, dirección aproximada en el cielo: norte/sur/este/oeste, altura estimada)
- 📷 **Foto:** (opcional)
- 🎤 **Nota de voz:** (opcional)

> **Nota:** Si no hay GPS disponible, permitir ingresar la ubicación como texto (sector/municipio/provincia).

---

## 🔍 Visualización de Registros
- 📋 **Listado** de todas las observaciones, con filtros por fecha, categoría y lugar.
- 👁️ **Detalle** de cada observación, mostrando:
  - Datos completos registrados
  - Imagen (si existe)
  - Reproducción de la nota de voz (si existe)
  - Mapa básico con el punto (si se capturó GPS) o el texto de ubicación

---

## ℹ️ Sección “Acerca de”
Debe incluir información del observador que usa la app:
- 🖼️ Foto del observador
- 📝 Nombre y apellido
- 🆔 Matrícula del estudiante
- 💬 Frase motivadora sobre la curiosidad científica y la observación del cielo

---

## 🛑 Función de Seguridad
- ⚠️ Incluir un botón **“Borrar Todo”** que elimine toda la información del dispositivo al finalizar la jornada, para proteger la privacidad de los datos y dejar el equipo limpio.

---

## 🎨 Diseño y Personalización
- 🎨 Interfaz inspirada en astronomía y cielo (íconos de estrellas, luna, nubes; paleta sobria de noche/día).
- 📲 El ícono de la aplicación debe incluir el nombre de la app + la matrícula del estudiante (ej.: `cielo_obs_20241234`).

---

## 📤 Entrega
Genera un **PDF** con:
- 📸 Foto personal
- 🆔 Matrícula, nombre y apellido
- 🔗 Enlace de descarga y código QR para instalar la app (APK)

> 📤 **Sube el PDF a la plataforma.**

---

## ✅ Criterios de Evaluación
- ✔️ Funcionalidad completa según los requisitos
- 📂 Manejo de almacenamiento local (base de datos) correcto y eficiente
- 🎨 Interfaz intuitiva y adaptada al contexto de uso en campo
- 🔐 Seguridad básica (función de borrado y cuidado de datos)
- 🧹 Organización del código y uso eficiente de recursos
- 📋 Documentación adecuada (README o guía breve de uso e instalación)
- 🚫 Operatividad offline confirmada (la app debe funcionar sin internet)

---

## 💡 Recomendaciones Finales
- 🔄 Prueba todas las funcionalidades antes de entregar.
- 📖 Documenta tu código (estructura, versión de SDK, librerías).
- 🖌️ Diseña pensando en el usuario: simple, rápido y efectivo.
- 🛰️ Si hay internet, permite opcionalmente compartir una observación (exportar JSON/imagen), pero no es obligatorio.

---

## 🧱 Sugerencia de Estructura de Datos (opcional, orientativa)

### Tabla `observacion`
| Campo | Tipo | Descripción / Restricciones |
| :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Autoincrement |
| `titulo` | `TEXT` | Título del fenómeno |
| `fecha_hora` | `TEXT` | Formato ISO-8601 |
| `lat` | `REAL` | Latitud (Nullable) |
| `lng` | `REAL` | Longitud (Nullable) |
| `ubicacion_texto` | `TEXT` | Ubicación manual (Nullable) |
| `duracion_seg` | `INT` | Duración en segundos (Nullable) |
| `categoria` | `TEXT` | Tipo de evento |
| `condiciones_cielo` | `TEXT` | Estado climático |
| `descripcion` | `TEXT` | Detalles del avistamiento |
| `foto_path` | `TEXT` | Ruta local de la imagen (Nullable) |
| `audio_path` | `TEXT` | Ruta local del audio (Nullable) |
| `creado_en` | `TEXT` | Marca de tiempo de creación |

### Tabla `perfil` (un registro)
| Campo | Tipo | Descripción / Restricciones |
| :--- | :--- | :--- |
| `id` | `INT` | Primary Key |
| `nombre` | `TEXT` | Nombre del observador |
| `apellido` | `TEXT` | Apellido del observador |
| `matricula` | `TEXT` | Matrícula del estudiante |
| `foto_path` | `TEXT` | Ruta local de la foto de perfil |
| `frase` | `TEXT` | Frase motivadora |

> **Importante:** Mantener rutas locales (almacenamiento interno/externo con permisos) y no usar red para el funcionamiento base.