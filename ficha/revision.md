# Datos de la ficha y de la revisión (spec 006)

Valores para copiar en App Store Connect. Las notas para el revisor van en inglés (excepción al principio 6 de la
constitución: son para Apple).

## Información de la app
| Campo | Valor |
|---|---|
| Nombre (todos los idiomas) | Toma al Día |
| Categoría principal | Salud y forma física (Health & Fitness) |
| Categoría secundaria | Ninguna |
| Copyright | © 2026 Iván Ponce Caballero |
| URL de soporte | https://eivanponce.github.io/Toma-al-Dia/ (inglés: https://eivanponce.github.io/Toma-al-Dia/en/) |
| URL de marketing | https://eivanponce.github.io/Toma-al-Dia/ |
| URL de la política de privacidad | https://eivanponce.github.io/Toma-al-Dia/privacidad.html (inglés: …/en/privacidad.html) |
| Precio | Gratis |
| Disponibilidad | Todos los países y regiones |
| Publicación | Manual (la publica el autor tras la aprobación) |
| Requiere | iOS 26 o posterior, iPhone |

## Privacidad de la app (cuestionario "App Privacy")
- ¿Recopilas datos de esta app? → **No, no recopilamos datos de esta app.**
- Resultado en la ficha: **"No se recopilan datos"**.
- Motivo: todo se guarda en el iPhone; no hay red propia ni analítica. Los pagos de las propinas los procesa Apple
  (StoreKit) y, según Apple, los datos que solo procesa Apple para el pago no cuentan como recopilados por el desarrollador.

## Clasificación por edad (cuestionario "Age Rating")
Responder **No / Ninguno** a todo: violencia, contenido sexual o desnudez, lenguaje soez, terror, drogas, alcohol o
tabaco, juegos de azar, concursos, contenido generado por usuarios, navegación web sin restricciones, mensajería,
publicidad, controles parentales y **información médica o de tratamientos** (la app solo recuerda horarios que pone el
usuario; no da consejos médicos). Resultado esperado: **4+**. Compras dentro de la app: **Sí** (las propinas; Apple lo
indica en la ficha automáticamente).

## Propinas (compras dentro de la app, consumibles)
| ID del producto | Nombre de referencia | Precio |
|---|---|---|
| com.eivanponce.TomaAlDia.propina.cafe | Propina café | 0,99 € |
| com.eivanponce.TomaAlDia.propina.cafeYCruasan | Propina café y cruasán | 2,99 € |
| com.eivanponce.TomaAlDia.propina.comida | Propina comida | 4,99 € |
| com.eivanponce.TomaAlDia.propina.granApoyo | Propina gran apoyo | 9,99 € |

Nombre y descripción de cada una en los 31 idiomas: `ficha/propinas.json`. Captura para la revisión de cada propina:
`capturas-tienda/es-ES/4-propinas.png`. Nota de revisión de cada propina:
"Optional tip to support the developer. It does not unlock any content or feature."

## Notas para el revisor (App Review Information → Notes)
```
Toma al Día is a medication reminder. All data stays on the device: no account, no sign-in, no network access.

HOW TO TEST A REMINDER (2 minutes)
1. Tap "+" (top right) > "New medication". Name: Test.
2. Reminder: "Notification". Type: "Every N hours", every 1 hour. Next dose: set it 2 minutes from now. Save.
3. Wait 2 minutes: the notification arrives at that exact minute.
4. Repeat choosing Reminder: "Alarm". The app uses AlarmKit: a full-screen alarm rings even in Silent mode or Focus.
   This is why the app asks for permission to use alarms.

OTHER FEATURES
- Alternations: "+" > "New alternation" (two medications taken in turns, e.g. every 4 hours).
- Reschedule: swipe a medication on the main screen > "Reschedule".

TIPS ("Buy me a coffee", line at the bottom of the main screen)
Four consumable in-app purchases (0.99 / 2.99 / 4.99 / 9.99 EUR). They are optional tips: they do not unlock any
content or feature. The line text changes to "Thanks for your support" after tipping.

NAME
The App Store name is "Toma al Día" (Spanish). The name under the icon is localized: on a device in English it shows
"Dose on Time".
```
Datos de contacto para la revisión (nombre, teléfono, email): los rellena el autor en App Store Connect. Son privados:
solo los ve Apple.
