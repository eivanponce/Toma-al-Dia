# Plan 005 — Propinas

Spec: `spec.md` (aprobada). Cumple `docs/constitution.md` (principio 5 actualizado) y `AGENTS.md`.
El motor (`MotorDePautas`) no cambia: las propinas no tienen que ver con las pautas.

## 1. Archivos y responsabilidades
| Archivo | Responsabilidad | RF / RNF |
|---|---|---|
| `TomaAlDia/Propinas/Importe.swift` (nuevo) | `enum Importe` con los cuatro identificadores de producto (`com.eivanponce.TomaAlDia.propina.cafe`, `.cafeYCruasan`, `.comida`, `.granApoyo`), su clave de texto, su emoji y el orden. | RF-3, RNF-6 |
| `TomaAlDia/Propinas/TiendaDePropinas.swift` (nuevo) | Protocolo `TiendaDePropinas` (cargar productos, comprar, escuchar transacciones) y su implementación real con StoreKit 2 (`Product.products(for:)`, `purchase()`, `Transaction.updates`, `Transaction.unfinished`, `finish()`). | RF-3–RF-10 |
| `TomaAlDia/Propinas/ModeloPropinas.swift` (nuevo) | `@Observable @MainActor`: estado de la hoja (`cargando`, `disponibles([OfertaPropina])`, `noDisponible`, `comprando`, `gracias`, `pendiente`, `fallo`), espera máxima de 10 s, evita dobles compras y guarda "ha invitado" (`UserDefaults`, se mantiene al actualizar). Escucha las transacciones al arrancar la app. | RF-2–RF-11 |
| `TomaAlDia/Vistas/LineaDePropinas.swift` (nuevo) | Línea fija abajo (`safeAreaBar(edge: .bottom)`), mínimo 44 pt, colores de la `Paleta`, texto según "ha invitado", aparece con el fundido del arranque. | RF-1, RF-2, RNF-4 |
| `TomaAlDia/Vistas/HojaDePropinas.swift` (nuevo) | Hoja (`presentationDetents([.medium, .large])`) con los importes, indicador de carga, mensajes de cada estado y "Reintentar". | RF-3–RF-9, RNF-6 |
| `TomaAlDia/Vistas/VistaPrincipal.swift` | Añade la línea y la hoja. | RF-1 |
| `TomaAlDia/TomaAlDiaApp.swift` / `Sistema/EntornoApp.swift` | Crea el `ModeloPropinas` y arranca la escucha de transacciones al iniciar la app. | RF-7, RF-10 |
| `TomaAlDia/Propinas.storekit` (nuevo) | Configuración de pruebas local: los cuatro consumibles con los mismos identificadores y precios en euros (tienda ESP). Se usa al ejecutar en el simulador y en los tests. | RNF-5 |
| `project.yml` | `storeKitConfiguration` en el esquema; el archivo `.storekit` se copia también al paquete de tests. | RNF-5 |
| `Localizable.xcstrings` | Textos nuevos (línea, hoja, nombres de los importes, mensajes) en los 31 idiomas. | RNF-1 |
| `TomaAlDiaTests/ModeloPropinasTests.swift` (nuevo) | Estados del modelo con una tienda doble: completada, cancelada, pendiente, aprobada después, fallo, sin compras, espera de 10 s, doble toque, "ha invitado". | RF-2–RF-11 |
| `TomaAlDiaTests/TiendaStoreKitTests.swift` (nuevo) | Tienda real contra `SKTestSession`: cargar y ordenar los cuatro importes, compra completada y terminada, "Pedir la compra" y su aprobación, error simulado de carga y transacción sin terminar. | RF-3–RF-10 |
| `TomaAlDiaTests/EstiloTests.swift` | Si hay colores nuevos, sus parejas de contraste. | RNF-4 |

## 2. Algoritmos
```
ModeloPropinas.abrirHoja():
  estado = .cargando
  productos = await conLimite(10 s) { try await tienda.cargar(Importe.todos) }
  si error o tiempo agotado o vacío: estado = .noDisponible
  si no: estado = .disponibles(productos ordenados por precio, con nombre del catálogo y precio de Apple)

ModeloPropinas.invitar(importe):
  guard estado no es .comprando            // doble toque (caso límite)
  estado = .comprando
  resultado = await tienda.comprar(importe)
  .completada  → haInvitado = true; estado = .gracias        (la tienda ya hizo finish())
  .cancelada   → estado = .disponibles(...)                  (RF-6, sin error)
  .pendiente   → estado = .pendiente                         (RF-7)
  .fallo       → estado = .fallo                             (RF-9)

al arrancar la app:
  para cada transacción en Transaction.unfinished: si es de propina → finish(); haInvitado = true   (RF-10)
  escuchar Transaction.updates: ídem; si la hoja está en .pendiente → .gracias                     (RF-7)
```

## 3. Interfaz
```
[logo] Toma al Día              (+)
  …lista…
────────────────────────────────────
        ☕ Invítame a un café          ← línea fija, verde del logo, 44 pt
```
Hoja: título "Invítame a un café ☕", texto "Toma al Día es gratis y sin anuncios. Si te resulta útil, puedes apoyar su
desarrollo con lo que tú elijas." (tras invitar: "¡Gracias por tu apoyo! ❤️ Puedes volver a invitar cuando quieras."), cuatro filas (emoji, nombre, precio de Apple como botón), mensaje de estado
y "Reintentar" cuando toca. Mensajes cercanos, con "apoyo" (nunca "donación" ni "compra", RNF-6b):
"Ahora mismo no se puede enviar tu apoyo. Prueba más tarde." · "No se ha completado. No se te ha cobrado nada." ·
"Tu apoyo está esperando aprobación." · "¡Gracias por tu apoyo! ❤️".

## 4. Cambios en los datos
Solo una clave nueva en `UserDefaults`: `haInvitado` (Bool). Nada en SwiftData.

## 5. Decisiones
| Decisión | Alternativa descartada | Motivo |
|---|---|---|
| StoreKit 2 (async/await) | StoreKit 1 (`SKPaymentQueue`) | API moderna, verificación incluida y más sencilla de testear. |
| Protocolo `TiendaDePropinas` + doble en tests de estado; `SKTestSession` para la tienda real | Solo `SKTestSession` | Los estados (doble toque, 10 s) se prueban rápido y sin dependencias; la integración real se prueba aparte. |
| Nombres de los importes desde el catálogo de la app | Nombres de App Store Connect | Ya hay 31 idiomas en la app; en App Store Connect bastan nombres en español e inglés. |
| `UserDefaults` para "ha invitado" | SwiftData | Es una preferencia de un solo valor, se mantiene al actualizar. |
| Línea con `safeAreaBar(edge: .bottom)` | Superponer una vista | Reserva su espacio: la lista no queda tapada (RF-1) y mantiene el efecto de borde de iOS 26. |

## 6. Verificación
- Tests (primero en rojo): `ModeloPropinasTests`. `TiendaStoreKitTests` está escrito pero desactivado: con xcodebuild, `SKTestSession` no puede guardar su configuración en el simulador (`SKInternalErrorDomain Code=3`, StoreKit devuelve 0 productos). La tienda real se comprueba a mano desde Xcode (⌘R con `Propinas.storekit`) y en TestFlight.
- `comprobar-textos.swift` con los textos nuevos en los 31 idiomas; `EstiloTests`.
- Capturas del simulador: línea y hoja en claro y en oscuro (con el `.storekit`, los precios aparecen sin App Store Connect).
- Prueba manual en el iPhone: con la app instalada desde Xcode, el esquema usa el `.storekit`, así que se puede "comprar" sin dinero real; la prueba con los productos reales llega con TestFlight (spec 006).
- `./scripts/verificar.sh` en verde.
