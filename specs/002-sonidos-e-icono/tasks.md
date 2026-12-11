# Tareas 002 — Sonidos propios e icono de la app

- [x] **T1. Sonidos del autor en la app y su comprobación.** RNF-2, RNF-4
  - Hecho cuando: `project.yml` incluye `sonidos/*.caf` como recursos, `TomaAlDia/Sonidos/` ya no existe, `convertir-audio.sh` acepta `aviso|alarma`, y `comprobar-recursos.sh` (parte de sonidos) pasa dentro de `verificar.sh` y falla con un CAF de más de 30 s.
- [x] **T2. Un sonido por tipo de aviso y el recordatorio con el sonido de aviso.** RF-1, RF-2, RF-3, RF-4
  - Hecho cuando: los tests de `SonidoTests` (nombre por tipo, los dos sonidos están en la app y son utilizables, y uno inexistente no lo es) pasan, y el recordatorio usa `Sonido.notificacion`.
- [x] **T3. Icono de la app a partir del logo.** RF-5, RNF-3, RNF-5, RNF-6
  - Hecho cuando: `generar-icono.sh` crea `AppIcon.png` de 1024 × 1024 sin alfa, el catálogo `AppIcon` está configurado, `comprobar-recursos.sh` (parte del icono) pasa y la app compila sin avisos de icono. Captura del simulador con el icono en la pantalla de inicio revisada.
- [x] **T4. Documentación y pruebas manuales.** Criterios de finalización
  - Hecho cuando: la spec 001 anota la sustitución de RF-19, RF-20 y RNF-6; `AGENTS.md` y `MEMORY.md` están al día; la lista de pruebas manuales está escrita abajo, y `verificar.sh` está en verde.

## Verificado aquí
- `./scripts/verificar.sh` en verde: 34 tests del motor, 10 de la app (3 de sonidos), textos, sonidos
  (aviso 1,25 s y alarma 5,9 s, CAF) e icono (1024 × 1024, sin alfa).
- `comprobar-recursos.sh` falla con un CAF de 31 s (probado con un archivo temporal).
- La app compilada contiene `toma_aviso.caf`, `toma_alarma.caf` y el icono (`Assets.car`, `CFBundleIconName = AppIcon`),
  sin avisos del compilador sobre el icono.
- Captura del simulador: el icono aparece en la pantalla de inicio.
- Nota: los tests de `SonidoTests` se escribieron junto con el código; no se vieron fallar antes.

## Pruebas manuales pendientes (iPhone físico)
- ✅ 2026-12-11: el autor confirma que los sonidos de notificación y de alarma suenan bien (pruebas 1–3).
  Falta la 4 (recordatorio), que tarda días en salir.
1. **Notificación (RF-1)**: medicamento con notificación 2 minutos más tarde, sin modo silencio y con la
   app cerrada → suena `toma_aviso`. Repite con la app abierta → también suena `toma_aviso`.
2. **Agrupada (RF-1)**: dos medicamentos con notificación a la misma hora → un aviso, `toma_aviso` una vez.
3. **Alarma (RF-2)**: medicamento con alarma 2 minutos más tarde, con el modo silencio activado → suena
   `toma_alarma`. Anota si iOS la repite en bucle hasta pulsar "Detener" (si no, es una limitación conocida).
4. **Recordatorio (RF-4)**: con la prueba 10 de la spec 001, el aviso "Abre TomaAlDia…" suena con `toma_aviso`.
5. **Icono (RF-5, RNF-5)**: aparece en la pantalla de inicio, la biblioteca de apps, Ajustes → TomaAlDia y
   en las notificaciones. En modo oscuro y tintado, iOS lo adapta. En las alarmas, anota si aparece (es deseable, no obligatorio).
   - ✅ 2026-12-11: el icono aparece en la pantalla de inicio y en las notificaciones. Tras actualizar desde la
     primera versión, la notificación salía con el icono vacío por la caché de iOS; se arregló reiniciando el iPhone.
