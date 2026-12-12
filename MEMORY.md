# MEMORY.md — Estado del proyecto

## Estado actual (2026-12-12)
- Spec **001-recordatorios-basicos: aprobada e implementada** (T1–T12 hechas). `verificar.sh` en verde.
- Pendiente: las pruebas manuales en el iPhone físico. Firma ya configurada (equipo WVFGV5D7N2, automática).
- **Spec 002-sonidos-e-icono: aprobada e implementada** (T1–T4). Sonidos `toma_aviso` (notificaciones y
  recordatorio) y `toma_alarma` (alarmas) desde `sonidos/*.caf`; icono generado desde `recursos/logo.svg`
  con `scripts/generar-icono.sh`. Sustituye RF-19, RF-20 y RNF-6 de la 001.
- 002: sonidos e icono aceptados en el iPhone (2026-12-11); falta ver el recordatorio.
- **Spec 003-nombre-arranque-y-estetica: implementada** (2026-12-12). Los cuatro cambios aceptados por el autor en su
  iPhone: nombre "Toma al Día", cabecera propia (logo + nombre + "+"), paleta con los colores del logo (claro y
  oscuro, contraste WCAG con test) y pantalla de arranque con animación del logo a la cabecera (≤ 1 s).
- **Fase 1 de la guía hecha** (2026-12-12): acuerdo de apps de pago aceptado, W-8BEN y certificado de estatus
  extranjero activos; cuenta bancaria "en proceso" (el acuerdo se activará al verificarla).
- **App creada en App Store Connect** (2026-12-12): nombre "Toma al Día" reservado, idioma principal español (España),
  bundle ID `com.eivanponce.TomaAlDia` (registrado a mano como App ID explícito), SKU `tomaaldia`.
- **Hoja de ruta para publicar** (decidida el 2026-12-12): 004 idiomas ✅ → 005 propinas ✅ → 006 publicación en la App Store (siguiente).
  - Negocio: app **gratis + "invítame a un café"** (propinas con compras de Apple: 0,99 / 2,99 / 4,99 €). Más adelante,
    funciones Pro a 1 € cada una o "Pro completo" a ~3,49 € con todas las futuras. Sin anuncios ni suscripción.
  - Idiomas: "todos los posibles". Primera tanda: inglés, portugués, francés, alemán, italiano, chino, japonés,
    ucraniano y ruso (plurales y fechas según el idioma del iPhone); RTL y resto en una segunda tanda.
  - Categoría: Salud y forma física. Soporte y política de privacidad en GitHub Pages (sin exponer el email).
  - Constitución, principio 6 cambiado: código y docs en español; app multiidioma con el español como base.
  - Los sonidos son solo tonos: valen para todos los idiomas.
- **Spec 006-publicacion en implementación** (plan aprobado; el autor hace los trámites guiado paso a paso) (2026-12-12): gratis, todos los países, publicación manual tras aprobar, capturas
  y ficha en 31 idiomas, TestFlight solo interno, privacidad y ayuda en GitHub Pages (es/en), guía paso a paso.
- **Spec 005-propinas: implementada y probada por el autor** (2026-12-12) desde Xcode con compras de prueba (2026-12-12): línea fija abajo "☕ Invítame a un café" (tras invitar, "❤️ Gracias por tu
  apoyo"), hoja con 4 importes (0,99 / 2,99 / 4,99 / 9,99 €) con el pago de Apple; nada de Bizum/PayPal dentro de la
  app (Apple no lo permite; fuera de la app sí). Principio 5 de la constitución ya ajustado (compras con StoreKit).
- **Spec 004-idiomas: implementada** (2026-12-12), pendiente de las pruebas del autor en su iPhone: 31 idiomas, inglés de
  reserva, nombres traducidos (ru «Пора принять» y el «Ώρα χαπιού» cambiados por ancho), plurales y cálculo gregoriano.

## Decisiones tomadas
- **Swift nativo, no .NET MAUI**: solo iPhone; se puede publicar en la App Store igual. AlarmKit,
  las acciones de notificación, los widgets y el Watch son mucho más sencillos en nativo.
- **Aviso configurable por medicamento**: notificación con sonido (UserNotifications) o alarma real
  (AlarmKit, iOS 26, suena con el modo silencio y Concentración). No se piden Critical Alerts.
- **Límite de 64 notificaciones pendientes en iOS**: se planifica una ventana móvil (~48 h) que se
  replanifica al abrir la app, al marcar una toma, desde las acciones de la notificación y con
  `BGAppRefreshTask`.
- **Todo en español**, incluidos los identificadores (sin tildes ni eñes).
- Principio 2 afinado: el andamiaje sin funcionalidad no necesita spec; la funcionalidad, sí.
- `TomaAlDia.xcodeproj` lo genera xcodegen y no se versiona.
- Cuenta Apple Developer de pago: equipo WVFGV5D7N2 en `project.yml`, firma automática; compila para
  el iPhone del autor (iPhone 17).

- La spec 001 se cerró sin más preguntas al usuario: él pidió resolver lo pendiente con lo aportado. Ya
  no hay pantalla "Hoy" ni botones en el aviso; reprogramar = indicar la hora de la próxima toma.
- Límite de alarmas de AlarmKit: existe (`AlarmError.maximumLimitReached`) pero no está documentado. Se
  programan hasta 64 y, si el sistema corta antes, el recordatorio de RF-28 se adelanta.
- Simulador: el diálogo de permiso de notificaciones sale al arrancar aunque la app no lo pida
  (comprobado); no afecta a la app real.

## Ideas para specs futuras
- Después: historial y adherencia, días concretos y duración del tratamiento, stock de pastillas, widgets.
- Decidido en la 001: la app **solo avisa**, no se marcan tomas. Las pautas cada N h siguen un horario
  fijo; si te retrasas, pulsas "Reprogramar" ("Me la he tomado ahora" o eliges una hora). Hay
  alternancia de 2 medicamentos (ibuprofeno/paracetamol cada H horas), y entra en la 001.
- Decidido en la 001: el botón "Me la he tomado ahora" va también en el propio aviso. Sonido propio con voz
  "Tómate la pastilla" y, si no se puede, el del sistema. Se acepta el aviso "Abre TomaAlDia".

## Notas operativas
- **Xcode 26 exige `.storekit` en formato versión 5** (con `appPolicies` y más ajustes); con versiones anteriores lo
  abre como texto, el esquema queda en "None" y StoreKit devuelve 0 productos sin error. Ruta del esquema: `../../` (por defecto de xcodegen).
- `SKTestSession` no funciona con xcodebuild aquí (SKInternalErrorDomain 3, 0 productos): las propinas reales se prueban
  a mano desde Xcode con `Propinas.storekit` y en TestFlight.
- En macOS no hay `timeout`: usar `perl -e 'alarm shift; exec @ARGV' 240 comando`.
- Traducciones: se generaron con un script temporal (lista ordenada de textos por idioma); las de futuras specs se
  añaden directamente a los catálogos. El simulador iPhone 17 tiene idioma es-ES (se cambió temporalmente para medir).
- Instalar en el iPhone del autor: `xcodebuild … -destination 'platform=iOS,name=<nombre-del-iphone>' -allowProvisioningUpdates build`
  y `xcrun devicectl device install app --device <id-del-iphone> <ruta .app>` (conserva los datos).
- Hay un simulador "iPhone 17 Pro Max" (iOS 26.5) creado para probar pantallas grandes.
- Capturas de animaciones: varias `simctl io screenshot` seguidas tras `simctl launch` y un montaje con AppKit.
- `qlmanage` no sirve para PNG con transparencia (rellena de blanco): usar `scripts/renderizar-svg.swift`.
- Al compilar, Xcode puede añadir claves al catálogo `InfoPlist.xcstrings` (p. ej. `CFBundleName`):
  `comprobar-textos.swift` avisa si alguna dice "TomaAlDia".
- Repositorio público: https://github.com/eivanponce/Toma-al-Dia (rama `main`, remoto por SSH). Licencia: todos los
  derechos reservados. Commit y push solo cuando el autor lo pida.
- Tras cambiar el icono e instalar encima desde Xcode, las notificaciones del iPhone muestran el icono
  vacío (caché de iOS) aunque la pantalla de inicio ya tenga el nuevo. Se arregla reiniciando el iPhone.
  No borrar la app (se pierden los datos). Confirmado el 2026-12-11.
- Si `xcodebuild test` falla con "Busy / Application failed preflight checks", el simulador no
  estaba listo: `verificar.sh` ya espera con `simctl bootstatus -b`.
