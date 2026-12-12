# Tareas 004 — Idiomas

> Salen 11 tareas (más de 10). Tres de ellas son solo traducción por tandas; no se divide la spec.

- [x] **T1. Calendario gregoriano para calcular.** RF-4b
  - Hecho cuando: el test "con un `locale` budista el calendario de avisos es gregoriano y 'cada mes desde el 5' cae el 5" pasa (primero en rojo) y el `Replanificador`, el `EntornoApp` y las vistas usan `Calendario.deAvisos()`.
- [x] **T2. Comparación y orden de nombres según el idioma.** RF-6c
  - Hecho cuando: los tests del motor (turco "İlaç" = "ilaç"; orden de los nombres de un aviso con otro `locale`) pasan, primero en rojo.
- [x] **T3. Formatos según el iPhone.** RF-4, RF-5
  - Hecho cuando: `Textos` ya no usa `es_ES`; test: con `locale` `en_US` la próxima toma sale en 12 h ("9:00 PM") y la lista con "and"; con `de_DE`, "21:00" y "und".
- [x] **T4. Plurales y frases completas.** RF-6, RF-6b
  - Hecho cuando: las claves del anexo B son variaciones de plural en español; `Textos.descripcion` y `EditorDePauta` no componen piezas; test de plural en español ("Cada hora" / "Cada 5 horas") pasa.
- [x] **T5. Comprobación de traducciones e idioma de reserva.** RF-2, RNF-1
  - Hecho cuando: `comprobar-textos.swift` ampliado **falla** (faltan traducciones); `CFBundleDevelopmentRegion = en`; test de elección de idioma ("ar, es" → es; "ar" → en; "pt-PT" → pt-BR; "zh-HK" → zh-Hant) escrito.
- [x] **T6. Traducciones, tanda 1: inglés, portugués (Brasil), francés, alemán, italiano, catalán.** RF-1, RF-6
  - Hecho cuando: esas columnas completas en los dos catálogos (con plurales) y su parte de la comprobación en verde.
- [x] **T7. Traducciones, tanda 2: chino simplificado y tradicional, japonés, coreano, ucraniano, ruso, polaco.** RF-1, RF-6
  - Hecho cuando: ídem, incluidos los plurales de ruso, ucraniano y polaco (test de plural en ruso: 1, 2, 5 horas).
- [x] **T8. Traducciones, tanda 3: checo, croata, danés, neerlandés, finés, griego, hindi, húngaro, indonesio, malayo, noruego, rumano, eslovaco, sueco, tailandés, turco, vietnamita.** RF-1, RF-6
  - Hecho cuando: `comprobar-textos.swift` completo en verde y `verificar.sh` en verde.
- [x] **T9. Nombres traducidos y su ancho.** RF-3, RNF-4
  - Hecho cuando: `InfoPlist.xcstrings` con el anexo A en todos los idiomas y el test de ancho pasa (si algún nombre no cabe, se para y se propone otro al autor).
- [x] **T10. Capturas en todos los idiomas e instalación.** RNF-2
  - Hecho cuando: `capturas-idiomas.sh` genera el montaje de los 31 idiomas, revisado sin textos cortados; instalado en el iPhone del autor.
- [x] **T11. Documentación y pruebas manuales.** Criterios de finalización
  - Hecho cuando: `AGENTS.md` (regla de traducciones y lista de idiomas) y `MEMORY.md` al día, y la lista de pruebas manuales escrita abajo.

## Verificado aquí (2026-12-12)
- `verificar.sh` en verde: 36 tests del motor (incluidos turco y orden en sueco), tests de la app (calendario budista →
  gregoriano, formatos en_US/de_DE, plurales es/ru/pl, elección de idioma con variantes y reserva inglés, ancho de los
  31 nombres) y `comprobar-textos.swift` con las traducciones completas en 31 idiomas.
- Idioma de reserva: `DEVELOPMENT_LANGUAGE = en` en el target (el `Info.plist` solo no bastaba).
- Ancho bajo el icono calibrado en el simulador con «Напоминания» (81,1 pt, cabe): límite 82 pt. «Приём вовремя» y
  «Ώρα φαρμάκου» no cabían → «Пора принять» y «Ώρα χαπιού» (aprobados). Ruso e italiano quedan al límite (aceptado).
- `scripts/capturas-idiomas.sh`: rejilla de los 31 idiomas revisada, sin textos cortados.
- Instalado en el iPhone del autor.

## Pruebas manuales (iPhone del autor)
1. *Ajustes → Toma al Día → Idioma → English*: la app sale en inglés, la cabecera dice "Dose on Time" y, al volver a la
   pantalla de inicio, el nombre bajo el icono también (si no cambia, reinicia: caché de iOS). Tus medicamentos siguen ahí.
2. En inglés, abre "New medication" y edita uno: textos en inglés, horas con el formato de tu región.
3. Repite con *Deutsch* y *Русский*: formularios sin textos cortados; en ruso, "Каждые 8 часов".
4. Con el reloj de 12 horas (*Ajustes → General → Fecha y hora*): "Próxima: 9:00 p. m." o similar.
5. Vuelve a *Español*: todo como antes ("Toma al Día").
