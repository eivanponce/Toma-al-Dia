# Plan 004 — Idiomas

Spec: `spec.md` (aprobada). Cumple `docs/constitution.md` (principio 6 actualizado) y `AGENTS.md`.

## 1. Archivos y responsabilidades

### Motor (`MotorDePautas`)
| Archivo | Cambio | RF |
|---|---|---|
| `Validacion.swift` | `claveDeComparacion(_:locale:)` y `validarDatos(…, locale:)`: comparan con las reglas del idioma recibido (antes, siempre `es_ES`). El `locale` llega como parámetro, como "ahora". | RF-6c |
| `Planificador.swift` | `planificar(…, locale:)`: ordena los nombres de cada aviso agrupado con ese `locale`. | RF-6c |
| Tests | Turco ("İlaç" = "ilaç"), orden en otro idioma. | RF-6c |

### App
| Archivo | Cambio | RF |
|---|---|---|
| `Sistema/Calendario.swift` (nuevo) | `Calendario.deAvisos()`: calendario **gregoriano** con la zona horaria y el `locale` del iPhone. Lo usan el `Replanificador`, las vistas y el `EntornoApp` para calcular. | RF-4b |
| `Vistas/Textos.swift` | Fuera `localeEspanol`: `ListFormatter` y `Date.FormatStyle` usan `Locale.autoupdatingCurrent` y `Calendar.autoupdatingCurrent` (calendario y formato del usuario solo para **mostrar**). Plurales: `descripcion(_:)` usa una sola clave por unidad (`pauta.cadaHoras %lld`, etc.) sin la rama `n == 1`. | RF-4, RF-5, RF-6 |
| `Vistas/EditorDePauta.swift` | El paso de "cada N días/semanas/meses" muestra la frase completa de la unidad elegida (reutiliza las claves de plural de la pauta) en lugar de "Cada %lld" + selector. | RF-6b |
| `Localizable.xcstrings` | Traducciones a los 30 idiomas. Las claves con cantidad pasan a **variaciones de plural** (one/few/many/other según el idioma). Se eliminan `pauta.cadaHora`, `pauta.cadaDia`, `pauta.cadaSemana`, `pauta.cadaMes` y `pauta.cadaPeriodo.etiqueta`. | RF-1, RF-6 |
| `InfoPlist.xcstrings` | `CFBundleDisplayName` y `CFBundleName` = nombre del anexo A; `NSAlarmKitUsageDescription` traducido. | RF-1, RF-3 |
| `project.yml` | `CFBundleDevelopmentRegion = en` (idioma de reserva) y `CFBundleAllowMixedLocalizations = NO`. El catálogo mantiene el español como idioma fuente. | RF-2 |
| `scripts/comprobar-textos.swift` | Además: cada clave tiene valor "translated" en los 31 idiomas (y todas las formas de plural que pide cada idioma); `CFBundleDisplayName` = anexo A por idioma ("Toma al Día" en español). | RNF-1, RF-3 |
| `scripts/capturas-idiomas.sh` (nuevo) | Abre la app en el simulador con `-AppleLanguages (xx) -AppleLocale xx_YY -datosDeEjemplo`, hace una captura por idioma y un montaje. | RNF-2 |
| `TomaAlDiaTests/IdiomasTests.swift` (nuevo) | Elección de idioma con `Bundle.preferredLocalizations(from:forPreferences:)` (y reserva inglés), plurales leyendo el `.lproj` de ru, pl, ja, en, es, calendario gregoriano con un `locale` budista, ancho de los nombres del anexo A. | RF-2, RF-4b, RF-6, RNF-4 |
| `AGENTS.md` | Regla: todo texto nuevo se traduce a los 31 idiomas en la misma tarea; lista de idiomas; cómo hacer capturas por idioma. | RNF-1 |

## 2. Algoritmos
```
Calendario.deAvisos():
  c = Calendar(identifier: .gregorian); c.timeZone = .autoupdatingCurrent; c.locale = .autoupdatingCurrent

anchoCabe(nombre):  // RNF-4
  ancho = (nombre as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 12)]).width
  ancho <= 76 pt   // ancho útil aproximado de la etiqueta bajo el icono en iPhone (64 pt de icono + márgenes)

comprobar-textos (traducciones):
  para cada clave del catálogo, para cada idioma admitido:
    si la clave tiene variaciones de plural en "es": exigir en ese idioma las categorías que pide su regla
      (en/de/it/…: one+other; ru/uk/pl/hr/cs/sk: one+few+many+other; ja/zh/ko/th/vi/id/ms: other; fr/pt: one+many+other)
    si no: exigir stringUnit con state "translated" y los mismos especificadores (%@, %lld) que en español
```

## 3. Interfaz
Sin cambios de diseño. El paso de "cada N" muestra "Cada 2 semanas" (frase completa). La cabecera y el
nombre bajo el icono usan el nombre del idioma en uso.

## 4. Cambios en los datos
Ninguno.

## 5. Decisiones
| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| Calendario gregoriano para calcular, el del usuario para mostrar | `Calendar.autoupdatingCurrent` para todo | Con el calendario islámico, "cada mes" caería en otras fechas (RF-4b). |
| Plurales con variaciones del String Catalog | Claves distintas para n = 1 (como hasta ahora) | No sirve para ruso, polaco o ucraniano (3–4 formas). |
| Inglés como idioma de reserva con `CFBundleDevelopmentRegion = en`, catálogo fuente en español | Cambiar el idioma fuente a inglés | El código y los textos base siguen en español (principio 6); iOS usa la región de desarrollo como reserva. |
| Traducción por tandas de idiomas | Todo de una vez | Tareas revisables de 20–30 min. |
| Capturas automáticas de la pantalla principal en los 31 idiomas | Revisar a mano | Es la única forma realista de cubrir RNF-2 en todos los idiomas. |

## 6. Verificación
- Tests (primero en rojo): `IdiomasTests`, tests del motor de comparación con `locale`, y `comprobar-textos.swift` ampliado.
- `./scripts/verificar.sh` en verde tras cada tarea.
- `scripts/capturas-idiomas.sh`: montaje de los 31 idiomas revisado.
- Prueba manual en el iPhone (sin perder datos): idioma de la app en inglés, alemán y ruso desde *Ajustes → Toma al Día → Idioma*; formularios en la muestra de RNF-2; reloj de 12 horas.
