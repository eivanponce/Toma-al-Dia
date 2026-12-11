<p align="center">
  <img src="docs/capturas/logo.png" width="96" alt="Logo de Toma al Día">
</p>

<h1 align="center">Toma al Día</h1>

<p align="center">
  App para iPhone que te avisa, en el minuto exacto, de cada toma de tu medicación.<br>
  Swift · SwiftUI · SwiftData · AlarmKit · iOS 26
</p>

<p align="center">
  <img src="docs/capturas/principal-oscuro.png" width="280" alt="Pantalla principal en modo oscuro">
  &nbsp;&nbsp;
  <img src="docs/capturas/principal-claro.png" width="280" alt="Pantalla principal en modo claro">
</p>

## Qué hace

- **Pautas habituales**: diaria a horas fijas, cada N horas desde una primera toma, cada N días, semanas
  o meses, y **alternancias** de dos medicamentos (por ejemplo, ibuprofeno y paracetamol cada 4 horas).
- **Aviso por medicamento**: notificación con sonido o **alarma real** (AlarmKit), que suena aunque el
  iPhone esté en silencio o en modo Concentración. Cada tipo tiene su propio sonido.
- **Reprogramar** cuando te retrasas: indicas a qué hora te toca la siguiente y el horario se recalcula.
- **Solo avisa**: no lleva registro de tomas. Los datos no salen del iPhone (sin red, sin cuentas, sin
  analítica).
- Pantalla de inicio animada, modo claro y oscuro con los colores del logo, y textos en español.

## Cómo está hecha

| Pieza | Detalle |
|---|---|
| `MotorDePautas/` | Paquete Swift **puro** (sin UI) con toda la lógica: cálculo de tomas, validación, planificación de avisos y reprogramación. La fecha "ahora" siempre llega como parámetro. |
| `TomaAlDia/` | App SwiftUI: modelos SwiftData, adaptadores de UserNotifications y AlarmKit, y pantallas. |
| Límite de iOS | iOS solo admite 64 notificaciones pendientes: la app programa una **ventana móvil de 7 días**, la renueva al abrirse y en segundo plano, y avisa antes de que se agote. |
| Fechas | Cruces de medianoche, cambios de horario de verano, meses sin día 31 y cambios de zona horaria, cubiertos por tests. |
| Estética | Paleta única con valor claro y oscuro; un test comprueba el contraste WCAG AA de cada pareja de colores. |
| Sin dependencias | Solo frameworks de Apple. |

## Cómo se ha desarrollado: Spec-Driven Development

Todo el trabajo sigue un flujo **SDD**: constitución → spec → clarificación → plan → tareas →
implementación con tests primero → validación.

- [`docs/constitution.md`](docs/constitution.md): principios innegociables del proyecto.
- [`specs/`](specs/): cada funcionalidad con su `spec.md` (requisitos en formato EARS), `plan.md` y `tasks.md`.
  - [001 — Recordatorios básicos](specs/001-recordatorios-basicos/spec.md)
  - [002 — Sonidos propios e icono](specs/002-sonidos-e-icono/spec.md)
  - [003 — Nombre, arranque y estética](specs/003-nombre-arranque-y-estetica/spec.md)
- [`AGENTS.md`](AGENTS.md): stack, estructura, reglas de fechas, estilo y comando de verificación.

## Compilar y probar

Requisitos: macOS con Xcode 26 y [xcodegen](https://github.com/yonaskolb/XcodeGen).

```bash
./scripts/verificar.sh   # tests del motor, textos, sonidos e icono, y tests de la app en el simulador
xcodegen generate        # genera TomaAlDia.xcodeproj a partir de project.yml
open TomaAlDia.xcodeproj
```

Para ejecutarla en un iPhone hay que cambiar `DEVELOPMENT_TEAM` y el identificador de la app en
`project.yml` por los tuyos.

## Licencia

**Todos los derechos reservados.** El código, los sonidos y el logo se publican solo para consulta; no
se permite copiarlos, modificarlos ni publicar apps basadas en ellos. Detalles en [`LICENSE`](LICENSE).

Toma al Día es una herramienta de recordatorios: no es un producto sanitario ni sustituye el criterio de
un profesional de la salud.
