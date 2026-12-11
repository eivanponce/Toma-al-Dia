# Plan 001 — Recordatorios básicos

Spec: `spec.md` (aprobada). Cumple `docs/constitution.md` y la estructura de `AGENTS.md`.

## 1. Archivos y responsabilidades

### Motor (Swift puro) — `MotorDePautas/Sources/MotorDePautas/`
| Archivo | Responsabilidad | RF |
|---|---|---|
| `Modelo.swift` | `TipoAviso`, `HoraDelDia`, `UnidadPeriodo`, `Pauta` (`.diaria`, `.cadaHoras`, `.cadaPeriodo`), `PautaAlternancia`, `DatosMedicamento` | Definiciones |
| `CalculadoraDeTomas.swift` | `siguienteToma(de:despuesDe:calendario:)`, `tomas(de:despuesDe:hasta:calendario:)` y sus variantes para alternancias (devuelven el índice del medicamento) | RF-3–5, RF-10, RF-16, RF-17, RNF-5 y casos límite |
| `Validacion.swift` | `ErrorDeValidacion`, `normalizarNombre`, `validarDatosMedicamento`, `validarPauta`, `validarAlternancia`, `rangoDeReferencia`, `intervaloDeReferenciaValido` | RF-2–6, RF-11, RF-30 |
| `Planificador.swift` | `EntradaDePlan` (medicamento o alternancia), `planificarAvisos(entradas:ahora:calendario:horizonte:maximos:) -> PlanDeAvisos` (agrupa por minuto y tipo, aplica los máximos, calcula el recordatorio) | RF-18, RF-26, RF-28 |
| `Reprogramacion.swift` | `referenciaPropuesta` (próxima toma, RF-7), `reprogramar(pauta:nuevaReferencia:)`, `reprogramar(alternancia:nuevaReferencia:indiceQueToma:)` | RF-7, RF-32 |

Ninguna función lee el reloj: `ahora` y el `Calendar` llegan siempre como parámetro.

### App — `TomaAlDia/`
| Archivo | Responsabilidad | RF |
|---|---|---|
| `Modelos/Medicamento.swift` | `@Model`: id, nombre, dosis, tipo de aviso, campos de pauta planos (tipo, horas, n, unidad, referencia), relación opcional con `Alternancia` y `ordenEnAlternancia` | RF-1, RF-15 |
| `Modelos/Alternancia.swift` | `@Model`: id, intervaloHoras, referencia, `ordenQueEmpieza`, `medicamentos` (cascada) | RF-10, RF-13 |
| `Modelos/ConversionAlMotor.swift` | Convierte de SwiftData a `Pauta`/`EntradaDePlan` y al revés | — |
| `Sistema/Reloj.swift` | Protocolo `Reloj` + `RelojDelSistema` (único punto que lee la fecha) | AGENTS.md |
| `Avisos/ProgramadorDeNotificaciones.swift` | Protocolo + implementación con UserNotifications (calendario con fecha completa, sonido) | RF-17–21, RF-28 |
| `Avisos/ProgramadorDeAlarmas.swift` | Protocolo + implementación con AlarmKit (`.fixed(fecha)`, sonido propio, sin botón secundario) | RF-17–21 |
| `Avisos/Sonido.swift` | Decide si se usa `tomate-la-pastilla.caf` (existe en el bundle y dura ≤ 30 s) o el sonido del sistema | RF-19, RF-20 |
| `Avisos/Replanificador.swift` | Lee los datos, llama a `planificarAvisos`, cancela todo y programa el plan; gestiona el refresco en segundo plano | RF-1, RF-8, RF-9, RF-12–14, RF-26–28, RF-32 |
| `Avisos/Permisos.swift` | Pide los dos permisos al primer arranque y expone su estado | RF-24, RF-25 |
| `Vistas/VistaPrincipal.swift` | Lista de medicamentos y alternancias, estado vacío, aviso de permisos, menú "+", acciones de deslizar (Reprogramar, Eliminar) | RF-25, RF-29, RF-33–35 |
| `Vistas/FormularioMedicamento.swift` | Alta y edición de un medicamento; también se usa en el "rescate" de RF-14 | RF-1–9, RF-14 |
| `Vistas/EditorDePauta.swift` | Subvista para elegir el tipo de pauta y sus campos | RF-3–6 |
| `Vistas/FormularioAlternancia.swift` | Alta y edición de una alternancia, con "Quitar medicamento" | RF-10–15 |
| `Vistas/VistaReprogramar.swift` | Selector de fecha y hora (y medicamento, en alternancia), limitado por el rango | RF-30–32 |
| `Vistas/Textos.swift` | Descripción de pautas y listas de nombres con `String(localized:)` | RF-33, RNF-3 |
| `Sonidos/` | Aquí va `tomate-la-pastilla.caf` (lo aporta el autor) | RF-19, RNF-6 |
| `Localizable.xcstrings` | Todos los textos | RNF-3 |

`project.yml`: Info.plist con `NSAlarmKitUsageDescription`, `UIBackgroundModes = [fetch]` y `BGTaskSchedulerPermittedIdentifiers`.
`scripts/convertir-audio.sh`: convierte el audio del autor a `.caf` con `afconvert`.
`scripts/comprobar-textos.swift`: comprueba que cada clave usada en el código existe en el catálogo; se llama desde `verificar.sh`.

## 2. Algoritmos (pseudocódigo)

```
siguienteToma(pauta, despuesDe t, cal):
  diaria(horas):
    para dia en [inicioDelDia(t), +1 dia, ... hasta 2 días]:
      para h en horas ordenadas:
        f = cal.date(bySettingHour: h.hora, minute: h.minuto, second: 0, of: dia,
                     matchingPolicy: .nextTime, repeatedTimePolicy: .first)
        si f > t: devolver f
  cadaHoras(n, ref):
    paso = n * 3600
    si ref > t: devolver ref
    k = floor((t - ref) / paso) + 1;  devolver ref + k * paso
  cadaPeriodo(n, unidad, ref):
    k = estimación por debajo (dif / (n * duración máxima de la unidad))
    repetir: f = cal.date(byAdding: unidad, value: k*n, to: ref)   // suma desde ref: no arrastra el recorte del día 31
             si f > t: devolver f;  k += 1

tomasAlternancia(a, despuesDe t):
  paso = H * 3600;  k = (ref > t) ? 0 : floor((t - ref)/paso) + 1
  indice(k) = (ordenQueEmpieza + k) % 2

planificarAvisos(entradas, ahora, cal, horizonte = 7 días, maximos = {notificacion: 63, alarma: 64}):
  tomas = todas las (instante, tipo, medicamento) con ahora < instante ≤ ahora + horizonte
  grupos = agrupar por (instante, tipo), ordenar por instante; nombres ordenados
  por cada tipo: quedarse con los primeros maximos[tipo] grupos; marcar si se ha recortado
  recordatorio = si hay grupos:
                   si algún tipo se ha recortado: mínimo del último instante de cada tipo recortado
                   si no: el último instante programado
  devolver PlanDeAvisos(avisos, recordatorio)

rangoDeReferencia(intervalo, ahora, cal) = [ahora - 1 intervalo, ahora + 1 intervalo]
  (horas: segundos; días, semanas o meses: cal.date(byAdding:); alternancia: 2·H horas)
```

## 3. Interfaz
- **Pantalla principal** (`NavigationStack` + `List`, envuelta en `TimelineView(.everyMinute)` para RF-35):
  - Sección "Medicamentos": cada fila muestra el nombre, la dosis, la descripción de la pauta, el icono del tipo (campana o despertador) y "Próxima: 21:00" ("Próxima: mar 12 dic, 09:00" si no es hoy).
  - Sección "Alternancias": "Ibuprofeno ⇄ Paracetamol · cada 4 h", con la próxima toma y su medicamento.
  - Deslizar: "Reprogramar" (si aplica) y "Eliminar", con confirmación.
  - Tocar una fila abre la edición.
  - Barra superior: menú "+" con "Nuevo medicamento" y "Nueva alternancia".
  - Arriba, el aviso de permisos con un botón "Abrir Ajustes".
  - Sin medicamentos: `ContentUnavailableView` con los dos botones.
- **Formularios** en hoja (`.sheet`) con `Form`. Los errores se muestran en rojo bajo el campo, y "Guardar" valida con el motor.
- **Reprogramar**: hoja con un `DatePicker` (en alternancia, además, `Picker` de medicamento), limitado a `rangoDeReferencia`.

## 4. Cambios en los datos
- Nuevo esquema SwiftData: `Medicamento` y `Alternancia`. Como es la primera versión, no hay migración.
- No se guardan tomas ni historial (RF-23).

## 5. Decisiones
| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| Replanificar todo en cada cambio (cancelar todo y programar el plan) | Programar o cancelar solo lo afectado | Como mucho ~128 avisos: es simple y no deja avisos huérfanos. Además, la agrupación por minuto (RF-18) obliga a recalcular de todos modos. |
| Avisos sueltos con fecha completa, también para las pautas diarias | Disparadores repetitivos diarios | La agrupación de tomas que coinciden y el recordatorio de RF-28 necesitan una lista explícita. 7 días bastan. |
| Pauta guardada en campos planos de SwiftData | Enum `Codable` guardado como blob | Más robusto ante cambios del esquema y fácil de leer. |
| Alarma con `Alert(title:)` en iOS 26.1+ y `stopButton` en 26.0 | Exigir iOS 26.1 | Mantiene el mínimo de iOS 26.0 de la constitución. |
| Máximo de 63 notificaciones (+1 recordatorio) y de 64 alarmas; si AlarmKit devuelve `maximumLimitReached`, se para y ese tipo cuenta como recortado | Ignorar el límite | RF-26 y RF-28. |
| Refresco en segundo plano con `.backgroundTask(.appRefresh)`, pedido cada 6 h | Ninguno | RF-27. iOS decide cuándo lo ejecuta, y RF-28 cubre el resto. |

## 6. Verificación
- **Tests del motor (Swift Testing, primero en rojo)**:
  - Cálculo: cada N horas cruzando la medianoche; referencia pasada y futura; diaria a media mañana; horario de verano en Europe/Madrid (29-3-2026 y 25-10-2026), tanto en diarias como en cada N horas; mensual el día 31; semanal; alternancia con su orden.
  - Validación: nombre (vacío, espacios, 41 caracteres, repetido con tildes y mayúsculas), dosis, horas repetidas, rangos de N y H, rango de la referencia.
  - Planificador: agrupación por minuto y tipo, máximos y recorte, recordatorio y horizonte.
  - Reprogramación y referencia propuesta.
- **Tests de la app**: conversión de SwiftData al motor con un contenedor en memoria; `Replanificador` con dobles de los programadores (cancela y programa lo que dice el plan, y para las alarmas ante `maximumLimitReached`).
- **Pruebas manuales** (tasks.md, T12): las del iPhone físico de los criterios de finalización, más una captura del simulador de la pantalla principal, en claro, en oscuro y con texto grande.
- `./scripts/verificar.sh` en verde después de cada tarea.
