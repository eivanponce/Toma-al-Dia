# Tareas 005 — Propinas

- [x] **T1. Importes y configuración de pruebas.** RF-3, RNF-5, RNF-7
  - Hecho cuando: `Importe` con los cuatro identificadores y su orden; `Propinas.storekit` con los cuatro consumibles en euros (0,99 / 2,99 / 4,99 / 9,99); `project.yml` usa la configuración en el esquema y en los tests.
- [x] **T2. Modelo de propinas con tienda doble.** RF-2, RF-3, RF-3b, RF-4–RF-9, RF-11
  - Hecho cuando: `ModeloPropinasTests` (completada → gracias y "ha invitado"; cancelada sin error; pendiente; fallo; sin compras; 10 s sin respuesta → no disponible; doble toque → una sola compra; orden por precio) pasa, primero en rojo.
- [x] **T3. Tienda real con StoreKit y transacciones.** RF-3–RF-10
  - Hecho cuando: `TiendaStoreKitTests` con `SKTestSession` (cargar los cuatro ordenados, compra completada y terminada, "Pedir la compra" y su aprobación → gracias, error simulado de carga → no disponible, transacción sin terminar → terminada y "ha invitado") pasa, primero en rojo.
- [x] **T4. Línea de propinas.** RF-1, RF-2, RNF-4
  - Hecho cuando: la línea aparece fija abajo con la lista sin tapar (captura con muchos medicamentos), cambia de texto tras invitar, aparece con el fundido del arranque y cumple el contraste (test).
- [x] **T5. Hoja de propinas.** RF-3–RF-9, RNF-6
  - Hecho cuando: capturas en claro y en oscuro de la hoja con los cuatro importes y del mensaje de gracias; VoiceOver lee "Café, 0,99 €" (etiqueta sin emoji).
- [x] **T6. Textos en 31 idiomas.** RNF-1
  - Hecho cuando: `comprobar-textos.swift` en verde con los textos nuevos y `capturas-idiomas.sh` sin textos cortados en la línea.
- [x] **T7. Instalación y documentación.** Criterios de finalización
  - Hecho cuando: instalado en el iPhone del autor (con la configuración de pruebas), `AGENTS.md` y `MEMORY.md` al día y la lista de pruebas manuales escrita abajo.

## Progreso (2026-12-12)
- T1 hecha: `Importe.swift`, `TomaAlDiaTests/Propinas.storekit` y `storeKitConfiguration` en el esquema.
- T2 hecha: `ModeloPropinas` + protocolo `TiendaDePropinas`; `ModeloPropinasTests` (9) en verde, vistos fallar antes.
- T3 hecha con una salvedad: `TiendaStoreKit` implementada; `TiendaStoreKitTests` escrito pero desactivado porque
  `SKTestSession` falla con xcodebuild en este entorno (SKInternalErrorDomain 3). Se compensa con prueba manual.

- T4–T6 hechas: línea fija abajo (capturas en claro y oscuro, lista sin tapar), hoja con todos los estados, 15 textos
  nuevos en los 31 idiomas; `verificar.sh` en verde (40 tests; los 5 de StoreKit, omitidos con su motivo).

## Pruebas manuales (iPhone del autor)
- ✅ 2026-12-12: el autor confirma que todo funciona desde Xcode con compras de prueba (tras pasar `Propinas.storekit`
  al formato versión 5 de Xcode 26).
La hoja solo tiene importes al lanzar la app **desde Xcode (⌘R)**, porque así usa `Propinas.storekit` (compras de
prueba, sin dinero real). Instalada de otra forma, la hoja dirá "Ahora mismo no se puede enviar tu apoyo" hasta que los
productos existan en App Store Connect (spec 006).
1. En Xcode, destino "el iPhone del autor", ⌘R. Abajo aparece "☕ Invítame a un café".
2. Tócala: título "Invítame a un café ☕", el texto "gratis y sin anuncios" y los cuatro importes en orden con su precio.
3. Elige "Café": sale la confirmación de compra de prueba; confírmala → "¡Gracias por tu apoyo! ❤️" y la línea pasa a
   "❤️ Gracias por tu apoyo". No se cobra nada.
4. Vuelve a abrir la hoja: arriba dice "¡Gracias por tu apoyo! ❤️ Puedes volver a invitar cuando quieras."
5. Elige otro importe y cancela en la confirmación: vuelve a la lista sin ningún error.
6. Activa el modo avión y abre la hoja: "Ahora mismo no se puede enviar tu apoyo. Prueba más tarde." con "Reintentar".
7. Con VoiceOver, cada importe se lee como "Café, 0,99 €" (sin el emoji).
