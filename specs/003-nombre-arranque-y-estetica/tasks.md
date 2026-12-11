# Tareas 003 — Nombre, arranque y estética

> Cada cambio se instala en el iPhone del autor y **se para hasta que lo acepte o lo rechace**. Si lo
> rechaza, se restauran los archivos desde `.copias/Tn/` (o se ajusta y se vuelve a probar).
> El autor no quiere commits por ahora: en lugar de commits, copia de los archivos antes de cada cambio.

- [x] **T0. Punto de partida.** RNF-3
  - Hecho cuando: `.copias/` está en `.gitignore` y existe el procedimiento: antes de cada tarea Tn se copian a `.copias/Tn/` los archivos que va a tocar.
- [x] **T1. C1 — Nombre "Toma al Día".** RF-1, RF-2, RF-3, RNF-4
  - Hecho cuando: `comprobar-textos.swift` ampliado falla con "TomaAlDia" y pasa con "Toma al Día"; `InfoPlist.xcstrings` existe; `verificar.sh` en verde; instalado en el iPhone y **aceptado por el autor**.
- [x] **T2. C3 — Cabecera con logo, nombre y "+".** RF-4, RF-5, RF-6, RF-7, RNF-2
  - Hecho cuando: `Logo.imageset` generado; la captura del simulador muestra los tres elementos en una línea con los centros alineados (±1 pt) y la cabecera fija al desplazar; con texto XXXL el nombre no se corta; `verificar.sh` en verde; instalado y **aceptado**.
- [x] **T3. C4 — Paleta con los colores del logo.** RF-8, RF-9, RF-10, RF-11, RNF-1, RNF-5
  - Hecho cuando: `EstiloTests` (contraste en claro y en oscuro) pasa, primero en rojo; capturas en claro y en oscuro de la lista, un formulario y la pantalla vacía revisadas; `verificar.sh` en verde; instalado y **aceptado**.
- [x] **T4. C2 — Pantalla de arranque y animación.** RF-12, RF-13, RF-14, RF-15, RF-16, RF-17
  - Hecho cuando: `ArranqueTests` (duraciones) pasa, primero en rojo; `Fondo.colorset` coincide con la paleta (test); `UILaunchScreen` configurado; `verificar.sh` en verde; instalado y **aceptado**.
- [x] **T5. Documentación y pruebas manuales.** Criterios de finalización
  - Hecho cuando: `AGENTS.md` y `MEMORY.md` al día, la lista de pruebas manuales escrita abajo con el resultado de cada cambio, y `verificar.sh` en verde.

## Pruebas manuales (iPhone del autor)

### T1 — Nombre: ✅ aceptado por el autor (2026-12-12)
Verificado aquí: `comprobar-textos.swift` falló con "TomaAlDia" y pasa con "Toma al Día"; la app compilada
tiene `CFBundleDisplayName = Toma al Día`, `es.lproj/InfoPlist.strings` con los dos textos y el mismo
identificador; `devicectl` lista la app instalada como "Toma al Día".

1. Pantalla de inicio y biblioteca de apps: bajo el icono pone "Toma al Día" (si sale el nombre antiguo, reiniciar: caché de iOS).
2. Ajustes → aparece "Toma al Día".
3. Abre la app: tus medicamentos siguen ahí (no se han perdido datos).
4. Título de la pantalla principal: "Toma al Día". Pantalla vacía (si la ves): "…y Toma al Día te avisará…".
5. Una notificación de prueba muestra "Toma al Día" como app.

### T2 — Cabecera: ✅ aceptado por el autor (2026-12-12)
Verificado aquí: `verificar.sh` en verde. Capturas del simulador: logo, nombre y "+" en una línea con los
centros alineados (oscuro y claro); con texto XXXL el nombre se parte en dos líneas sin cortarse y el logo y
el "+" mantienen 44 pt. De paso, `generar-icono.sh` pasa a dibujar con AppKit (`renderizar-svg.swift`) y
`comprobar-recursos.sh` detecta un icono vacío (probado con uno negro).

1. Abre la app: arriba, el logo redondeado, "Toma al Día" y el "+" en la misma línea, bien alineados.
2. Desplaza la lista (si tienes bastantes medicamentos): la cabecera se queda fija y la lista pasa por debajo.
3. Pulsa "+": salen "Nuevo medicamento" y "Nueva alternancia", como antes.
4. Ajustes → Accesibilidad → Pantalla y tamaño del texto → Texto más grande al máximo: el nombre no se corta.

### T3 — Estética: ✅ aceptado por el autor (2026-12-12)
Verificado aquí: `EstiloTests` falló primero (no existía la paleta) y ahora pasa: todas las parejas de texto
≥ 4,5:1 e iconos ≥ 3:1 en claro y en oscuro, también el texto blanco de "Reprogramar" al deslizar.
Capturas del simulador de la lista (claro y oscuro) y de la pantalla vacía (oscuro) revisadas. Los
formularios y la pantalla de reprogramar no se pueden abrir desde la terminal: quedan para el iPhone.

1. Pantalla principal en oscuro: fondo negro verdoso, tarjetas gris verdoso, "Próxima" en verde, campanas
   en verde y despertadores en naranja. Repite en modo claro: fondo menta suave y tarjetas blancas.
2. Abre "Nuevo medicamento" y edita uno existente: mismo fondo y tarjetas; "Guardar", "Cancelar",
   selectores y pasos en verde; "Eliminar medicamento" sigue en rojo.
3. Desliza un medicamento: "Reprogramar" en verde oscuro, "Eliminar" en rojo. Abre "Reprogramar": mismo estilo.
4. Cambia entre claro y oscuro con la app abierta: los colores cambian al momento.

### T4 — Arranque: ✅ aceptado por el autor (2026-12-12)
Comprobado también en un simulador iPhone 17 Pro Max (iOS 26.5): arranque, animación, permisos tras la
animación, cabecera en claro y oscuro, texto XXXL y pantalla vacía.
Verificado aquí: `ArranqueTests` falló primero (no existía `Arranque`) y ahora pasa (duración total 1 s,
fundido reducido 0,4 s, `Fondo.colorset` = `Paleta.fondo`, existe `LogoArranque`). Secuencia de capturas
del simulador: pantalla de arranque → mismo logo en la app sin salto → pausa → el logo sube y encoge hasta la
cabecera → aparecen nombre y lista. Por el camino se corrigieron dos fallos vistos en las capturas (dos logos
fundiéndose y animación lanzada antes de medir la cabecera). Xcode añadió `CFBundleName` al catálogo de
Info.plist: ahora vale "Toma al Día".

1. Cierra la app del todo (deslízala hacia arriba en el selector de apps) y ábrela: logo grande en el centro,
   pausa breve, el logo sube a la cabecera y aparecen el nombre y la lista. Todo en ≤ 1 s.
2. Ve a otra app y vuelve: aparece directamente, sin animación.
3. Ajustes → Accesibilidad → Movimiento → Reducir movimiento activado, cierra la app y ábrela: el logo no
   se mueve, se desvanece y aparece la pantalla. (Vuelve a desactivarlo después si quieres.)
4. Abre la app tocando una notificación con la app cerrada: animación y después la lista.
5. En modo claro, la pantalla de arranque sale con fondo menta; en oscuro, negro verdoso. Si ves la pantalla
   de arranque antigua (en blanco), reinicia el iPhone: es la caché de iOS.

### T5 — Cierre (2026-12-12)
Los cuatro cambios (C1 nombre, C3 cabecera, C4 estética, C2 arranque) están aceptados por el autor.
`verificar.sh` en verde. `AGENTS.md` y `MEMORY.md` actualizados.
