# Guía para publicar Toma al Día en la App Store

Guía paso a paso (spec 006). Ve marcando las casillas. Las partes de Claude están indicadas: el resto lo haces tú en
App Store Connect (https://appstoreconnect.apple.com) o en GitHub. Si algo no coincide con lo que ves en pantalla,
para y pregunta.

> Aviso: Apple suele cerrar unos días a finales de diciembre y la revisión puede tardar más. Mejor enviar antes o después.

## Fase 0 — Ya hecho
- [x] App creada en App Store Connect con el nombre "Toma al Día" (2026-12-12).

## Fase 1 — Contrato, banco e impuestos (empezar ya: Apple puede tardar días)
Necesario para las propinas aunque la app sea gratis.
- [x] 1. App Store Connect → **Negocio** (o "Acuerdos, impuestos y banca").
- [x] 2. En **Apps de pago** (*Paid Apps*), pulsa **Ver y aceptar condiciones** y acepta el contrato.
- [x] 3. **Cuentas bancarias** → añade tu cuenta (IBAN y titular).
- [x] 4. **Impuestos** → W-8BEN (residente en España): NIF en la línea 6.a, casilla 9 marcada y **línea 10 vacía**
  (así lo indica la guía de Apple). Enviado el 2026-12-12. Además, la declaración «Certificate of Foreign Status of
  Beneficial Owner» (sin empleados ni bienes en EE. UU.; Title: Individual). Ambos activos.
- [ ] 5. Espera a que el estado de "Apps de pago" pase a **Activo** (puede tardar de horas a unos días).

## Fase 2 — Páginas web (ayuda y privacidad)
- [ ] 1. (Claude) Sube a GitHub la carpeta `web/` y el flujo de publicación.
- [ ] 2. GitHub → repositorio **Toma-al-Dia** → **Settings** → **Pages** → en **Source** elige **GitHub Actions**.
- [ ] 3. (Claude) Comprueba que abren https://eivanponce.github.io/Toma-al-Dia/ y …/privacidad.html.

## Fase 3 — Propinas (cuando el contrato esté activo)
Para cada una de las 4 filas de `ficha/revision.md` (apartado "Propinas"):
- [ ] 1. App → **Monetización → Compras dentro de la app** → **"+"** → tipo **Consumible**.
- [ ] 2. **Nombre de referencia** e **ID del producto** exactamente como en la tabla.
- [ ] 3. **Precio**: elige el de la tabla (0,99 €, 2,99 €, 4,99 €, 9,99 €) con España como referencia.
- [ ] 4. **Localizaciones**: añade los idiomas con el nombre y la descripción de `ficha/propinas.json`
  (o lo hace Claude con la API: ver Fase 4).
- [ ] 5. **Revisión**: sube `capturas-tienda/es-ES/4-propinas.png` y la nota de la tabla.
- [ ] 6. Comprueba que las 4 quedan en estado **Listo para enviar**.

## Fase 4 — Ficha de la tienda
Elige una forma (Claude te ayuda en las dos):
- **A mano**: para cada idioma de `ficha/`, pega nombre, subtítulo, texto promocional, palabras clave y descripción, y
  sube las 4 capturas de `capturas-tienda/<idioma>/` (31 idiomas: unas horas).
- **Con la API (recomendado)**: creas una clave de API (Claude te guía) y Claude lo sube todo con un script.

Además, una sola vez:
- [ ] 1. **Información de la app**: categoría, copyright y URL de la política de privacidad (de `ficha/revision.md`).
- [ ] 2. **Privacidad de la app**: responde "No, no recopilamos datos de esta app".
- [ ] 3. **Clasificación por edad**: responde según `ficha/revision.md` (resultado 4+).
- [ ] 4. **Precios y disponibilidad**: Gratis, todos los países.
- [ ] 5. **Versión 1.0**: URL de soporte y de marketing; publicación **manual**.
- [ ] 6. Textos y capturas de los 31 idiomas subidos.

## Fase 5 — Subir la app
- [ ] 1. (Claude) Ejecuta `./scripts/subir-version.sh` (compila la 1.0 y la sube con tu cuenta de Xcode).
  Si fallara: Xcode → elige "Any iOS Device" → **Product → Archive** → **Distribute App** → **App Store Connect** → Upload.
- [ ] 2. En App Store Connect → **TestFlight**, espera a que la compilación 1.0 (1) termine de procesarse (10–30 min).
  Si pregunta por el cifrado, ya está declarado en la app ("No").

## Fase 6 — Probar con TestFlight (solo tú)
- [ ] 1. TestFlight → **Pruebas internas** → crea un grupo y añádete.
- [ ] 2. En el iPhone, instala la app **TestFlight** de la App Store y acepta la invitación.
- [ ] 3. Instala Toma al Día desde TestFlight. Ojo: sustituye a la versión de Xcode y conserva tus datos.
- [ ] 4. Prueba: un aviso con notificación, una alarma en silencio y "Invítame a un café" (en TestFlight las
  compras son de prueba, sin cobro). Revisa que no falte nada en tu idioma.

## Fase 7 — Enviar a revisión
- [ ] 1. Versión 1.0 → **Compilación** → elige la 1.0 (1).
- [ ] 2. **Compras dentro de la app** de la versión → añade las 4 propinas (la primera vez van con la versión).
- [ ] 3. **Información para la revisión**: tus datos de contacto (privados, solo los ve Apple) y las **notas** de
  `ficha/revision.md` (en inglés). Inicio de sesión: no hace falta.
- [ ] 4. **Añadir para revisión** → **Enviar a revisión de la App**.
- [ ] 5. Espera el resultado (normalmente 1–3 días). Si la rechazan, pasa el mensaje a Claude.

## Fase 8 — Publicar
- [ ] 1. Cuando el estado sea **Pendiente de la publicación del desarrollador**, pulsa **Publicar esta versión**.
- [ ] 2. 🎉 En unas horas estará en la App Store de todos los países.

## Actualizaciones futuras (1.0.1…)
Nueva spec o cambio → Claude sube `MARKETING_VERSION` (1.0.1) y una compilación mayor → Fase 5, 6 y 7 con la nueva
versión (la ficha y las propinas ya existen).
