# Spec 005 — Propinas ("Invítame a un café")
Estado: implementada

## Contexto y objetivo
La app es gratis. Quien quiera apoyar al autor puede dejarle una propina desde la propia app. Las propinas
pasan por el sistema de pagos de Apple, porque Apple lo exige para cualquier pago hecho desde dentro de la
app: Apple cobra, gestiona los impuestos de cada país y paga al autor. Una propina no desbloquea nada.

## Usuarios
- Cualquier persona que use la app y quiera apoyar al autor.

## Historias de usuario
- HU-1. Como usuario agradecido, quiero invitar al autor a un café desde la app, para apoyar que siga mejorándola.
- HU-2. Como usuario, quiero elegir cuánto doy entre varios importes, para ajustarlo a lo que puedo.
- HU-3. Como usuario que ya ha invitado, quiero ver que la app me lo agradece, para saber que ha llegado.

## Definiciones
- **Propina**: compra de Apple de tipo consumible (se puede repetir, no se restaura y no desbloquea nada).
- **Línea de propinas**: franja fija en la parte inferior de la pantalla principal, justo encima de la zona inferior del iPhone, con el texto "☕ Invítame a un café". Altura mínima de 44 pt; con el texto más grande, como mucho 2 líneas.
- **Hoja de propinas**: la pantalla pequeña que sube al tocar la línea.
- **Importes**: ☕ Café (0,99 €), 🥐 Café y cruasán (2,99 €), 🍽️ Comida (4,99 €) y 🎁 Gran apoyo (9,99 €). Son los
  precios de referencia en euros; en cada país Apple muestra el equivalente en su moneda.
- **Ha invitado**: este iPhone ha completado al menos una propina desde que se instaló la app. Se mantiene al actualizar la app y se pierde al reinstalarla; cada dispositivo lleva el suyo.

## Requisitos funcionales
- RF-1: EL SISTEMA muestra la línea de propinas fija en la parte inferior de la pantalla principal, también con la lista vacía. La cabecera (spec 003) y la línea quedan fijas y la lista se desplaza entre ellas sin quedar tapada. En el arranque en frío, la línea aparece con el fundido del contenido (RF-13 de la spec 003).
- RF-2: MIENTRAS no ha invitado, la línea dice "☕ Invítame a un café". MIENTRAS ha invitado, dice "❤️ Gracias por tu apoyo".
- RF-3: CUANDO el usuario toca la línea, EL SISTEMA abre la hoja de propinas con los importes ordenados de menor a mayor, cada uno con su nombre (de los textos de la app, en el idioma del iPhone) y el precio que da Apple para la tienda del usuario, en su moneda. Si Apple solo devuelve algunos importes, se muestran esos. La hoja empieza con el título "Invítame a un café ☕" y el texto "Toma al Día es gratis y sin anuncios. Si te resulta útil, puedes apoyar su desarrollo con lo que tú elijas." MIENTRAS ha invitado, ese texto pasa a ser "¡Gracias por tu apoyo! ❤️ Puedes volver a invitar cuando quieras."
- RF-3b: MIENTRAS se cargan los importes, EL SISTEMA muestra un indicador de carga. SI en 10 segundos Apple no los devuelve, ENTONCES EL SISTEMA muestra el mensaje de RF-8.
- RF-4: CUANDO el usuario elige un importe, EL SISTEMA inicia el pago de Apple por ese importe.
- RF-5: CUANDO el pago se completa, EL SISTEMA muestra en la hoja "¡Gracias por tu apoyo! ❤️", recuerda que ha invitado (RF-2) y da la compra por terminada ante Apple. Si el pago pasó por la app del banco y la hoja sigue abierta al volver, la hoja muestra el resultado que dé Apple.
- RF-6: CUANDO el usuario cancela el pago, EL SISTEMA vuelve a la hoja sin mostrar ningún error.
- RF-7: CUANDO el pago queda pendiente (por ejemplo, "Pedir la compra" de En familia), EL SISTEMA muestra "Tu apoyo está esperando aprobación." CUANDO se aprueba, EL SISTEMA la trata como completada (RF-5): en ese momento si la app está abierta, o la próxima vez que se abra.
- RF-8: SI Apple indica que no se pueden hacer compras (sin conexión, compras bloqueadas por Tiempo de uso, productos aún no aprobados) o no responde a tiempo (RF-3b), ENTONCES la línea sigue visible y la hoja muestra "Ahora mismo no se puede enviar tu apoyo. Prueba más tarde." con un botón "Reintentar".
- RF-9: SI el pago falla, ENTONCES EL SISTEMA muestra "No se ha completado. No se te ha cobrado nada." y el usuario puede volver a intentarlo.
- RF-10: CUANDO la app se abre y hay propinas completadas que no se dieron por terminadas (por ejemplo, si la app se cerró en mitad del pago), EL SISTEMA las da por terminadas y recuerda que ha invitado.
- RF-11: EL SISTEMA permite dejar propinas tantas veces como el usuario quiera. Ninguna propina desbloquea funciones ni contenido; el cambio de texto de RF-2 es solo un agradecimiento.

## Requisitos no funcionales
- RNF-1: Todos los textos nuevos están traducidos a los 31 idiomas (spec 004), y los nombres de los importes también.
- RNF-2: La app no se conecta a internet ni comprueba la conexión por su cuenta: el pago lo gestiona Apple (constitución, principio 5, ajustado con esta spec).
- RNF-3: La app no guarda ni envía datos de pago. Lo único que guarda, en el propio iPhone, es si ha invitado. La etiqueta de privacidad sigue siendo "No se recopilan datos": los datos que solo Apple procesa para el pago no cuentan como recogidos por el desarrollador (se confirma con la guía oficial de Apple en la spec 006).
- RNF-4: La línea y la hoja siguen la estética de la spec 003 (colores del logo, claro y oscuro, contraste WCAG) y no cortan texto con el tamaño de texto más grande.
- RNF-5: Las propinas se pueden probar sin pagar dinero real: en el simulador y en los tests con una configuración de pruebas local con los mismos identificadores que los productos reales, y en TestFlight con el entorno de pruebas de Apple.
- RNF-6b: Los textos de la app hablan de "invitar" y "apoyo", nunca de "donación" ni de "compra": Apple reserva las donaciones para ONG registradas, y el tono debe ser cercano.
- RNF-6: VoiceOver lee cada importe sin el emoji: "Café, 0,99 €".
- RNF-7: Los importes de referencia existen como precios de Apple en euros; si alguno no existiera, se usa el más cercano.

## Casos límite
- Precio distinto por país: la hoja muestra lo que diga Apple (0,99 $ en EE. UU., 160 ¥ en Japón…).
- El usuario reinstala la app o cambia de iPhone: "ha invitado" vuelve a empezar (las propinas no se restauran) y la línea vuelve a decir "Invítame a un café".
- Apple devuelve el dinero de una propina: no cambia nada en la app.
- Dos toques rápidos en un importe: solo se inicia un pago.
- La hoja se abre sin conexión y la conexión vuelve: "Reintentar" carga los importes.
- Los importes todavía no se han creado o aprobado en App Store Connect (antes de la primera revisión): la hoja muestra el mensaje de RF-8.
- Mismo Apple ID en varios dispositivos: invitar en uno no cambia la línea de los demás.
- iPhone en español con la tienda de EE. UU.: textos en español y precios en dólares.
- La aprobación de un pago pendiente llega con la app abierta: se agradece en ese momento (RF-7).

## Fuera de alcance
- Bizum, PayPal o cualquier enlace a otra forma de pago dentro de la app (Apple no lo permite para propinas). Fuera de la app (README de GitHub, web), el autor puede poner lo que quiera, sin enlazarlo desde la app.
- Importes libres ("lo que quieras"): Apple solo admite precios fijos.
- La página o el menú donde también estará la opción de invitar (spec futura).
- Funciones Pro de pago (spec futura).
- Recompensas por invitar.

## Cambios en la constitución
- Principio 5 actualizado con esta spec: las compras dentro de la app las gestiona Apple (StoreKit); la app sigue sin red propia.

## Requisito previo para publicar
- El autor firma el contrato de apps de pago de Apple (*Paid Apps Agreement*, necesario para recibir propinas aunque la app sea gratis), completa los datos bancarios y fiscales y crea los cuatro productos en App Store Connect. El paso a paso va en la spec 006. Para Apple las propinas son compras dentro de la app, no donaciones: lo recibido son ingresos por ventas a través de Apple, que actúa como vendedor y gestiona el IVA.

## Criterios de finalización
- Tests automáticos con la configuración de pruebas de Apple: cargar los cuatro importes, compra completada (RF-5), cancelada (RF-6), pendiente (RF-7), fallida (RF-9), sin compras (RF-8) y transacción sin terminar (RF-10).
- Comprobación de traducciones en verde (31 idiomas) y test de contraste de los colores nuevos.
- Capturas del simulador de la línea y de la hoja en claro y en oscuro.
- Prueba manual en el iPhone (sin pagar) cuando los productos existan en App Store Connect (TestFlight).
- `./scripts/verificar.sh` en verde.

## Dudas abiertas
- Ninguna.
