# AGENTS.md — TomaAlDia

App iOS nativa para recordar las tomas de medicación. Se trabaja con Spec-Driven Development
(skill `sdd`). Antes de cualquier cambio lee `docs/constitution.md` y `MEMORY.md`.

## Stack
- Swift 6 (modo de lenguaje 6, concurrencia estricta), SwiftUI, SwiftData. iOS 26.0 como mínimo, solo iPhone.
- Avisos: UserNotifications (notificación con sonido) y AlarmKit (alarma real).
- Tests: Swift Testing (`import Testing`, `@Test`, `#expect`). No se usa XCTest para tests nuevos.
- Proyecto Xcode generado con xcodegen a partir de `project.yml`. `TomaAlDia.xcodeproj` NO se versiona:
  después de añadir o mover archivos, ejecuta `xcodegen generate` (o `./scripts/verificar.sh`).
- Sin dependencias de terceros (constitución, principio 1).

## Estructura
```
docs/constitution.md        Principios innegociables
specs/NNN-nombre/           spec.md, plan.md, tasks.md (flujo SDD)
MotorDePautas/              Paquete Swift local: lógica pura (pautas, cálculo de tomas, ventana de avisos)
  Sources/MotorDePautas/    No importa SwiftUI, UIKit, SwiftData, UserNotifications ni AlarmKit
  Tests/MotorDePautasTests/ Tests de Swift Testing de toda la lógica
TomaAlDia/                  App
  Modelos/                  SwiftData (Medicamento, Alternancia) y conversión al motor
  Avisos/                   Notificaciones, alarmas (AlarmKit), sonido, permisos, replanificador
  Sistema/                  Reloj, entorno compartido, datos de ejemplo
  Vistas/                   Pantallas SwiftUI, Cabecera, Arranque (animación) y Textos.swift
  Estilo/                   Paleta (colores claro/oscuro) y Contraste (WCAG)
  Assets.xcassets/          AppIcon, Logo (cabecera) y LogoArranque, generados con scripts/generar-icono.sh;
                            Fondo.colorset (fondo de la pantalla de arranque, igual que Paleta.fondo)
  InfoPlist.xcstrings       Nombre visible ("Toma al Día") y textos de permisos de Info.plist
  Localizable.xcstrings     Todos los textos visibles (español como idioma base)
TomaAlDiaTests/             Tests de la app (modelos, adaptadores con dobles de prueba)
sonidos/                    Sonidos originales del autor (wav, caf, ogg). Solo los .caf entran en la app:
                            toma_aviso.caf (notificaciones y recordatorio) y toma_alarma.caf (alarmas)
recursos/logo.svg           Logo original del autor
scripts/verificar.sh        Comando de verificación
scripts/comprobar-recursos.sh  Sonidos (CAF, ≤ 30 s) e icono (1024 px, sin alfa)
scripts/generar-icono.sh    Regenera icono, logo y logo de arranque si cambia recursos/logo.svg
scripts/renderizar-svg.swift  Dibuja el SVG en PNG con AppKit (redondeado y/o sin alfa)
scripts/colores-de-imagen.swift  Lo usa comprobar-recursos.sh para detectar un icono vacío
scripts/convertir-audio.sh  Convierte un audio nuevo: ./scripts/convertir-audio.sh audio.wav aviso|alarma
project.yml                 Definición del proyecto para xcodegen
```
- La lógica de negocio va en `MotorDePautas`. La app solo traduce entre ese motor y SwiftData,
  UserNotifications/AlarmKit y las vistas.
- Los adaptadores de sistema (notificaciones, alarmas, reloj) se definen como protocolos para
  poder sustituirlos por dobles en los tests.

## Comando de verificación
```
./scripts/verificar.sh
```
Ejecuta `swift test` del motor, comprueba los textos del catálogo, los sonidos y el icono, `xcodegen generate` y `xcodebuild build test` en el simulador
iPhone 17 (iOS 26.5). Debe terminar con `✅ Verificación correcta`. Otro simulador:
`SIMULADOR="iPhone 17 Pro" ./scripts/verificar.sh`. Para iterar rápido sobre la lógica:
`swift test --package-path MotorDePautas`.

## Política de tests
- Toda la lógica del motor se escribe con tests primero (rojo → verde).
- Casos obligatorios en el cálculo de tomas: cruce de medianoche, cambio de horario de verano
  (zona `Europe/Madrid`), primera toma en el pasado y más avisos que el límite de iOS (64 pendientes).
- La interfaz y los avisos reales se cubren con pruebas manuales escritas en `tasks.md`.

## Reglas de fechas
- Nunca se lee el reloj (`Date()`, `Date.now`) dentro de `MotorDePautas`: "ahora" y el
  `Calendar`/`TimeZone` llegan siempre como parámetro.
- En la app, la fecha actual se obtiene en un solo punto (protocolo `Reloj`) y se inyecta.
- Las pautas diarias se expresan con hora y minuto locales (`DateComponents`). Las pautas cada
  N horas, con instantes absolutos (`Date`) a partir de la primera toma.
- En los tests, `Calendar` con zona `Europe/Madrid` y fechas fijas: nunca dependen del día de hoy.

## Cómo se verifica la interfaz (equivale a "Chrome DevTools" en los agentes)
Este proyecto no es web: no se usa Chrome DevTools.
- Datos de ejemplo: lanzar con el argumento `-datosDeEjemplo` (base de datos en memoria con
  medicamentos de cada tipo de pauta y una alternancia).
- En el simulador aparece el diálogo de permiso de notificaciones al arrancar, y no se puede pulsar
  desde la terminal: las capturas salen con él delante.
- Vistas: arrancar la app en el simulador y hacer captura:
  `xcrun simctl boot "iPhone 17"` (si no está arrancado) → instalar y abrir desde Xcode o con `simctl` →
  `xcrun simctl io booted screenshot /tmp/captura.png`, y revisar la imagen. Comprobar también el modo
  oscuro (`xcrun simctl ui booted appearance dark`) y el tamaño de texto grande.
- Notificaciones y AlarmKit: siempre como **prueba manual en el iPhone físico**, con estos pasos:
  modo silencio activado, Concentración activada y app cerrada. Si no se puede ejecutar, se marca
  PENDIENTE: no se da por probada.

## Idiomas (spec 004)
- La app está en 31 idiomas: español (base) y en, pt-BR, fr, de, it, ca, zh-Hans, zh-Hant, ja, ko, uk, ru, pl, cs, sk, hr,
  ro, nl, sv, da, nb, fi, el, hu, tr, hi, id, ms, th, vi. Inglés es el idioma de reserva (`DEVELOPMENT_LANGUAGE = en`).
- **Todo texto nuevo se traduce a los 31 idiomas en la misma tarea**; `comprobar-textos.swift` falla si falta alguno
  (también si Xcode añade sola una clave). Los textos con cantidad usan variaciones de plural del catálogo.
- Fechas y horas: se calculan con `Calendario.deAvisos()` (gregoriano) y se muestran con `Textos` (idioma, región y
  calendario del usuario). Nunca fijar un `Locale` en las vistas.
- Capturas en todos los idiomas: `./scripts/capturas-idiomas.sh [carpeta]` (usa `-AppleLanguages`/`-AppleLocale`).

## Idioma y estilo
- Código en español (constitución, principio 6): tipos, funciones, variables, comentarios, commits y docs.
- Identificadores sin tildes ni eñes: `Medicamento`, `proximaToma`, `anio`, `PlanificadorDeAvisos`.
  Las palabras clave de Swift y las APIs de Apple siguen en inglés.
- Textos visibles: el literal de `Text("clave")` es una clave de `Localizable.xcstrings` con el
  formato `zona.descripcion` (`titulo.sinMedicamentos`) y debe tener su valor en español en el
  catálogo. Prohibido construir textos de la app concatenando `String`. Los datos que escribe el usuario
  (nombres, dosis) y los textos ya traducidos con `String(localized:)` se muestran con
  `Text(verbatimNombre:)`. `swift scripts/comprobar-textos.swift` (dentro de `verificar.sh`) comprueba
  que todas las claves existen en el catálogo.
- Commits en español, en imperativo y cortos: `Añade cálculo de tomas cada N horas`.

## Estética (spec 003)
- Todos los colores salen de `TomaAlDia/Estilo/Paleta.swift` (cada uno con su valor claro y oscuro). No se
  usan colores sueltos (`.blue`, `.orange`…) en las vistas; los botones destructivos usan el rojo del sistema.
- Cada pareja de texto o icono y fondo nueva se añade a `EstiloTests` (WCAG AA: texto ≥ 4,5:1, iconos ≥ 3:1).
- La cabecera de la pantalla principal es propia (`Cabecera` en `safeAreaBar`), no la barra de navegación.
- El nombre visible de la app es "Toma al Día" (catálogos). El identificador `com.eivanponce.TomaAlDia` y los
  nombres internos no cambian: cambiar el identificador haría perder los datos.

## Propinas (spec 005)
- StoreKit 2 en `TomaAlDia/Propinas/` (`TiendaStoreKit` real, `ModeloPropinas` con los estados). Cuatro consumibles:
  `com.eivanponce.TomaAlDia.propina.{cafe,cafeYCruasan,comida,granApoyo}`.
- Compras de prueba: `TomaAlDiaTests/Propinas.storekit`, usado por el esquema al ejecutar desde Xcode (⌘R).
- `TiendaStoreKitTests` está desactivado: con xcodebuild, `SKTestSession` falla en este entorno (SKInternalErrorDomain 3).
- Textos: hablar de "invitar" y "apoyo", nunca de "donación" ni de "compra". Nada de enlaces a otros pagos en la app.

## Publicación (spec 006)
- Guía del autor con casillas: `docs/publicar-en-app-store.md`. Datos de la ficha y notas para el revisor:
  `ficha/revision.md`; textos por idioma: `ficha/<idioma tienda>/`; propinas: `ficha/propinas.json`.
- Páginas web (ayuda y privacidad, es/en) en `web/`, publicadas con `.github/workflows/pages.yml` (GitHub Pages).
- `scripts/comprobar-version-final.sh` y `scripts/comprobar-ficha.swift` forman parte de `verificar.sh`.
- Capturas de la tienda: `./scripts/capturas-tienda.sh [idioma…]` (iPhone 17 Pro Max, salida en `capturas-tienda/`).
- Subida: `./scripts/subir-version.sh` (sube `CURRENT_PROJECT_VERSION` en `project.yml` antes de cada subida nueva).
- Todo lo de desarrollo (datos de ejemplo, `ModoCaptura`, `TiendaDeEjemplo`) va dentro de `#if DEBUG`.

## Privacidad
- Sin red propia: prohibido `URLSession`, SDKs de analítica o de crash reporting. Solo StoreKit (lo gestiona Apple).
- Los datos (medicamentos e historial) viven solo en SwiftData, en el dispositivo.
