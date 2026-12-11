# Plan 002 — Sonidos propios e icono de la app

Spec: `spec.md` (aprobada). Cumple `docs/constitution.md` y la estructura de `AGENTS.md`.
El motor (`MotorDePautas`) no cambia: el sonido depende solo del tipo de aviso, que es cosa de la app.

## 1. Archivos y responsabilidades
| Archivo | Cambio | RF / RNF |
|---|---|---|
| `sonidos/` | Originales del autor (WAV, CAF, OGG), sin tocar. Los `.caf` se incluyen directamente en la app como recursos. | RNF-4 |
| `recursos/logo.svg` | Original del logo, sin tocar. | RNF-4 |
| `project.yml` | Añade `sonidos/*.caf` como recursos de la app (solo los CAF) y `ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon`. Quita la exclusión de `TomaAlDia/Sonidos/LEEME.md`. | RF-1–5, RNF-4 |
| `TomaAlDia/Sonidos/` | Se borra (LEEME y carpeta): los sonidos viven en `sonidos/`. | RNF-4 |
| `TomaAlDia/Avisos/Sonido.swift` | Dos sonidos con nombre fijo: `toma_aviso.caf` (notificación y recordatorio) y `toma_alarma.caf` (alarma). Una función pura `nombreDeArchivo(para:)` y una `esUtilizable(url:)` (existe, se puede leer y dura ≤ 30 s). | RF-1–4 |
| `TomaAlDia/Avisos/ProgramadorDeNotificaciones.swift` | El recordatorio usa `Sonido.notificacion` en lugar de `.default`. | RF-4 |
| `TomaAlDia/Assets.xcassets/AppIcon.appiconset/` | `Contents.json` con una sola imagen universal de 1024 px (`AppIcon.png`); sin variantes oscura ni tintada. | RF-5, RNF-3, RNF-5 |
| `scripts/generar-icono.sh` | SVG → PNG de 1024 px con `qlmanage`, y sin transparencia con `sips` (pasando por JPEG de calidad máxima). Escribe `AppIcon.png`. | RNF-3, RNF-6 |
| `scripts/convertir-audio.sh` | Pasa a recibir el destino: `./scripts/convertir-audio.sh origen.wav aviso\|alarma` → `sonidos/toma_<destino>.caf`. | RNF-4 |
| `scripts/comprobar-recursos.sh` | Comprueba que los dos `.caf` existen, son CAF y duran ≤ 30 s (`afinfo`), y que el icono mide 1024 × 1024 sin canal alfa (`sips`). Se llama desde `verificar.sh`. | RNF-2, RNF-3 |
| `TomaAlDiaTests/SonidoTests.swift` | Tests: nombre por tipo, los dos sonidos están en el bundle de la app y son utilizables, y un archivo inexistente no lo es. | RF-1–4 |
| `specs/001-recordatorios-basicos/spec.md` | Nota: RF-19, RF-20 y RNF-6 sustituidos por la spec 002. | Criterio |
| `AGENTS.md`, `MEMORY.md` | Estructura (`sonidos/`, `recursos/`, scripts) y estado. | — |

## 2. Algoritmos
```
Sonido.nombreDeArchivo(para tipo):
  notificacion → "toma_aviso.caf"
  alarma       → "toma_alarma.caf"

Sonido.esUtilizable(url):
  url existe y AVAudioFile la abre y 0 < duración ≤ 30 s

Sonido.notificacion = esUtilizable(bundle/"toma_aviso.caf")  ? .named("toma_aviso.caf")  : .default
Sonido.alarma       = esUtilizable(bundle/"toma_alarma.caf") ? .named("toma_alarma.caf") : .default

generar-icono.sh:
  qlmanage -t -s 1024 recursos/logo.svg → tmp/logo.svg.png
  sips -z 1024 1024 → sips -s format jpeg (calidad 100) → sips -s format png → AppIcon.png
  comprobar: pixelWidth = pixelHeight = 1024 y hasAlpha = no
```

## 3. Interfaz
Ninguna pantalla cambia. El icono se ve en el sistema (pantalla de inicio, Ajustes y notificaciones).

## 4. Cambios en los datos
Ninguno.

## 5. Decisiones
| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| Incluir los `.caf` directamente desde `sonidos/` | Copiarlos a `TomaAlDia/Sonidos/` | Un solo sitio para los originales y los de la app: nada que sincronizar (RNF-4). |
| Usar los CAF del autor tal cual (PCM de 16 bits, 44,1 kHz, mono) | Recodificarlos | Ya son válidos para iOS; recodificar solo podría degradarlos. |
| Icono de una sola imagen de 1024 px | Generar todos los tamaños a mano | Xcode genera los tamaños a partir de 1024 px desde Xcode 14 (RNF-3). |
| PNG sin alfa pasando por JPEG de calidad 100 | Dejar el PNG de `qlmanage` | `qlmanage` siempre genera un canal alfa y la App Store rechaza iconos con transparencia. El logo tiene fondo opaco, así que no se pierde nada visible. |
| `AppIcon.png` generado y versionado | Generarlo en cada compilación | La compilación no depende de `qlmanage`; el script se ejecuta solo cuando cambia el logo. |

## 6. Verificación
- **Tests (Swift Testing, primero en rojo)**: `SonidoTests` (RF-1–4).
- **`verificar.sh`**: nuevo paso `comprobar-recursos.sh` (RNF-2, RNF-3) y compilación sin avisos de icono.
- **Pruebas manuales en el iPhone** (tasks.md): sonidos de notificación, alarma y recordatorio, e icono en la pantalla de inicio, la biblioteca de apps, Ajustes y las notificaciones (RF-1, RF-2, RF-4, RF-5).
