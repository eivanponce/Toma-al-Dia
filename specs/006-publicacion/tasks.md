# Tareas 006 — Publicación en la App Store

- [x] **T1. Versión final limpia.** RF-1, RF-2, RF-3, RF-4
  - Hecho cuando: `comprobar-version-final.sh` falla antes del cambio (el binario Release contiene `-datosDeEjemplo`) y pasa después; manifiesto de privacidad en la app; versión 1.0 (1).
- [x] **T2. Datos de ejemplo traducidos y modos de captura.** RF-9
  - Hecho cuando: con `-AppleLanguages (de)` los ejemplos salen en alemán; `-capturaFormulario` y `-capturaPropinas` abren la pantalla correspondiente (solo en DEBUG).
- [x] **T3. Capturas de la tienda.** RF-9, RNF-5
  - Hecho cuando: `capturas-tienda.sh` genera 4 capturas × 31 idiomas a 1320 × 2868 y la rejilla está revisada sin textos cortados.
- [ ] **T4. Páginas de ayuda y privacidad.** RF-5, RF-6, RF-7, RNF-2
  - Hecho cuando: las cuatro páginas (es/en) existen en `web/`, el flujo de GitHub Pages está escrito, y tras activarlo el autor, se abren en `https://eivanponce.github.io/Toma-al-Dia/`.
- [x] **T5. Textos de la ficha en 31 idiomas.** RF-8, RF-11, RNF-1
  - Hecho cuando: `ficha/` completa y `comprobar-ficha.swift` en verde (límites, expresiones prohibidas, 31 idiomas).
- [x] **T6. Notas para el revisor y datos de revisión.** RF-10, RF-11, RF-12
  - Hecho cuando: `ficha/revision.md` con las notas en inglés, las respuestas de edad y privacidad, categoría, copyright y URLs.
- [x] **T7. Guía para el autor.** RF-13, RF-14, RF-15, RF-16
  - Hecho cuando: `docs/publicar-en-app-store.md` con todas las casillas en orden y los enlaces a los archivos de `ficha/`.
- [ ] **T8. (Opcional) Subida de la ficha con la API de App Store Connect.** RF-8, RF-9, RF-11
  - Hecho cuando: el autor decide hacerlo así, crea la clave de API fuera del repositorio y el script sube textos, propinas y capturas; si no, se omite.
- [ ] **T9. Compilación final, TestFlight y envío.** RF-4, RF-14, RF-15, RF-16
  - Hecho cuando: `subir-version.sh` (o Xcode) sube la 1.0 (1), el autor la prueba en TestFlight y la envía a revisión con las propinas; casillas de la guía marcadas.

## Progreso (2026-12-12)
- T1: `comprobar-version-final.sh` falló primero (manifiesto, cifrado, versión 0.1.0 y `DatosDeEjemplo` en Release) y
  ahora pasa. Detalle: las cadenas de ≤ 15 bytes no se ven con grep en el binario; se buscan los tipos de desarrollo.
- T2: datos de ejemplo en 31 idiomas y modos `-capturaTienda`, `-capturaFormulario`, `-capturaPropinas` (DEBUG).
  De paso, arreglado un fallo real: el título de las hojas salía cortado en alemán; ahora se reduce (`tituloDeHoja`).
- T4: páginas y flujo escritos; falta que el autor active GitHub Pages tras subirlos.
- T5–T7: ficha en 31 idiomas (comprobada), `ficha/revision.md` y guía `docs/publicar-en-app-store.md`.
- `scripts/subir-version.sh` escrito para T9.
- T3: 124 capturas (31 idiomas × 4) a 1320 × 2868 en `capturas-tienda/`, revisadas en rejilla: sin textos cortados ni diálogos.
