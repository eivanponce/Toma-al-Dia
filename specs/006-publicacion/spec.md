# Spec 006 — Publicación en la App Store
Estado: aprobada

## Contexto y objetivo
La app ya está terminada para una primera versión: pautas y avisos (001), sonidos e icono (002), nombre, arranque y
estética (003), 31 idiomas (004) y propinas (005). Falta publicarla en la App Store, gratis y en todo el mundo, con
una ficha cuidada en cada idioma y cumpliendo lo que Apple exige (privacidad, cifrado, capturas, revisión).

La ficha de la app ya existe en App Store Connect con el nombre "Toma al Día" reservado (2026-12-12).

## Usuarios
- Cualquier persona que busque la app en la App Store, en su idioma.
- El autor, que hace los trámites en App Store Connect con una guía paso a paso.
- El revisor de Apple, que necesita entender la app y probar sus funciones.

## Historias de usuario
- HU-1. Como persona que busca un recordatorio de medicación, quiero encontrar la app y entender en mi idioma qué hace, para decidir si la descargo.
- HU-2. Como usuario preocupado por mi privacidad, quiero leer una política de privacidad clara, para saber que mis datos no salen de mi iPhone.
- HU-3. Como usuario con un problema, quiero una página de ayuda con una forma de contactar, para resolverlo.
- HU-4. Como autor, quiero una guía paso a paso de lo que tengo que hacer en App Store Connect, para publicar sin perderme.
- HU-5. Como autor, quiero probar la versión final en mi iPhone antes de enviarla a revisión, para no publicar errores.

## Definiciones
- **App Store Connect**: la web de Apple donde se gestiona la ficha, los precios, las compras y la revisión.
- **Ficha**: lo que se ve de la app en la tienda: nombre, subtítulo, descripción, palabras clave, texto promocional, capturas, icono, categoría y clasificación por edad.
- **Versión final**: la app compilada para la tienda (no para desarrollo), versión 1.0.
- **TestFlight**: el sistema de Apple para instalar versiones de prueba; aquí, solo para el autor (prueba interna).
- **Revisión**: la comprobación que hace Apple antes de aprobar la app.

## Requisitos funcionales

### La app
- RF-1: EL SISTEMA declara en un manifiesto de privacidad que no recopila datos ni hace seguimiento, y el motivo de uso de las APIs que Apple obliga a justificar: "preferencias del usuario" (guardar "ha invitado"; motivo CA92.1). El plan comprueba que no se use ninguna otra.
- RF-2: EL SISTEMA declara que no usa cifrado propio, para que App Store Connect no pregunte por él en cada subida.
- RF-3: EL SISTEMA no incluye en la versión final nada que solo sirva para desarrollo (datos de ejemplo, opciones de capturas). Las capturas se hacen con la versión de desarrollo.
- RF-4: EL SISTEMA se publica como versión 1.0; las compilaciones se numeran 1, 2, 3… y cada subida tiene un número mayor que la anterior.

### Páginas web
- RF-5: EL SISTEMA tiene una política de privacidad pública, en español e inglés (los demás idiomas ven la inglesa), que explica que los datos se guardan solo en el iPhone, que la app no se conecta a internet ni tiene cuentas, anuncios ni analítica, y que las propinas las gestiona Apple.
- RF-6: EL SISTEMA tiene una página de ayuda pública, en español e inglés, con preguntas frecuentes (avisos que no suenan, permisos, alarmas en silencio, reprogramar, el icono o el nombre antiguos tras actualizar) y una forma de contactar que no expone el email del autor: abrir una incidencia en GitHub (requiere cuenta de GitHub; se acepta).
- RF-7: Las dos páginas se publican gratis desde una carpeta propia del repositorio (no publican el README) y no enlazan formas de pago externas. La app y la ficha no enlazan el README.

### Ficha de la tienda
- RF-8: La ficha usa el nombre "Toma al Día" en todos los idiomas, con subtítulo, descripción, palabras clave y texto promocional en los 31 idiomas de la app, sin hablar de "donación" y sin promesas médicas: la app se describe siempre como recordatorio. Expresiones prohibidas en todos los idiomas: "cura", "trata", "tratamiento médico", "garantiza", "nunca olvidarás", "sustituye a tu médico" y sus equivalentes.
- RF-9: La ficha incluye 4 capturas de pantalla en cada uno de los 31 idiomas, en el tamaño de iPhone que exige Apple (6,9"), con datos de ejemplo traducidos (nombres y dosis en el idioma de la captura), en este orden: pantalla principal en oscuro, pantalla principal en claro, formulario y hoja de propinas.
- RF-10: La app es gratis, está disponible en todos los países, está en la categoría "Salud y forma física" y requiere iOS 26 (necesario para las alarmas reales). Copyright: "© 2026 Iván Ponce Caballero". URL de marketing: la página de ayuda.
- RF-11: La clasificación por edad (sin información médica ni contenido sensible: se espera 4+), el cuestionario de privacidad ("No se recopilan datos") y la información de las cuatro propinas (nombre y descripción en los 31 idiomas, para que la ventana de pago de Apple coincida con la hoja; precio) se rellenan según lo que hace la app.
- RF-12: Las notas para el revisor, en inglés (excepción al principio 6: son para Apple), explican cómo probar un aviso en 2 minutos, por qué la app pide permiso de alarmas, qué son las propinas y que en inglés el nombre bajo el icono es "Dose on Time" aunque en la tienda se llame "Toma al Día".

### Proceso
- RF-13: EL SISTEMA incluye una guía paso a paso para el autor, en español y con casillas para marcar, en `docs/publicar-en-app-store.md`: contrato de apps de pago, banco e impuestos, productos de propinas, textos de la ficha, capturas, cuestionarios, subida, TestFlight y envío a revisión.
- RF-14: CUANDO la versión final está subida, el autor la prueba en su iPhone con TestFlight (prueba interna) antes de enviarla a revisión. Orden: primero el contrato, el banco y los impuestos (Apple puede tardar días; mientras, se preparan capturas, páginas y ficha); después los productos, la subida y TestFlight. La 1.0 no se publica sin propinas salvo que el autor lo decida si el contrato se retrasa mucho.
- RF-15: CUANDO Apple aprueba la app, no se publica sola: el autor decide cuándo publicarla.
- RF-16: Las cuatro propinas se envían a revisión junto con la versión 1.0 (Apple exige que las primeras compras dentro de la app vayan con una versión).

## Requisitos no funcionales
- RNF-1: Los textos de la ficha respetan los límites de Apple: nombre y subtítulo, 30 caracteres; palabras clave, 100; texto promocional, 170; descripción, 4.000.
- RNF-2: Las páginas web no añaden analítica ni cookies propias. Los registros técnicos que guarda GitHub quedan fuera de nuestro control y la política de privacidad lo menciona.
- RNF-3: El nombre del autor (licencia y Copyright) y el email de los commits son públicos por decisión del autor. No se publica ningún otro dato privado (teléfono, dirección, email en las páginas o en la ficha). Los datos de contacto que Apple pide para el revisor son privados y solo los ve Apple.
- RNF-4: La versión final compila sin avisos y `./scripts/verificar.sh` está en verde.
- RNF-5: Las capturas se generan con un comando que se puede repetir cuando cambie la app.

## Casos límite
- El contrato, el banco o los impuestos tardan días en validarse: se adelanta todo lo demás (RF-14).
- Apple cierra unos días a finales de diciembre: la revisión puede tardar más (aviso en la guía).
- Apple rechaza la app en la revisión: el autor recibe el motivo; se corrige (nueva spec o cambio) y se vuelve a enviar con un número de compilación mayor.
- Apple rechaza solo alguna propina: la app puede aprobarse y la propina se corrige aparte.
- Un texto traducido supera el límite de caracteres en algún idioma: se acorta en ese idioma.
- Un idioma de la app no existe como idioma de ficha en App Store Connect: se usa el más cercano o se omite (las capturas y la app siguen en ese idioma).
- El nombre "Toma al Día" en la tienda y el nombre traducido bajo el icono son distintos en muchos idiomas (spec 004): es intencionado.
- La política de privacidad cambia en el futuro: la URL es la misma y la página indica la fecha de actualización.

## Fuera de alcance
- Publicidad, campañas, web propia o dominio propio.
- iPad, Mac, Apple Watch y vídeos de vista previa.
- Prueba externa en TestFlight (otras personas).
- Idiomas de derecha a izquierda.
- Revisión de las traducciones por nativos.
- El proceso de actualizaciones (1.0.1…), salvo una nota breve en la guía.

## Criterios de finalización
- Versión final 1.0 subida a App Store Connect y probada por el autor con TestFlight.
- Ficha completa en los 31 idiomas, con capturas, y enviada a revisión junto con las cuatro propinas.
- Política de privacidad y página de ayuda publicadas y enlazadas en la ficha.
- Todas las casillas de la guía marcadas por el autor (los trámites de App Store Connect no se pueden probar con tests).
- `./scripts/verificar.sh` en verde.

## Dudas abiertas
- Ninguna.
