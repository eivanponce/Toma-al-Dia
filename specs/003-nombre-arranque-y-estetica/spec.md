# Spec 003 — Nombre, arranque y estética
Estado: implementada

> RF-1 y RF-2 quedan sustituidos por la spec 004 para los idiomas distintos del español: el nombre bajo el
> icono y en la cabecera es el traducido (anexo A de la 004). En español sigue siendo "Toma al Día".

## Contexto y objetivo
Tras usar la app en el iPhone, el autor ha detectado unos detalles que la hacen parecer menos acabada:
- el nombre aparece como "TomaAlDia" en lugar de "Toma al Día";
- al abrirla hay una espera en blanco, sin pantalla de inicio;
- el título de la pantalla principal no está alineado con el botón de añadir y no lleva el logo;
- la estética puede mejorar, sobre todo en modo oscuro, que es el que usa el autor.

El objetivo es que la app se vea como un producto terminado, con la identidad del logo, y que cada
cambio se pueda aceptar o rechazar por separado.

## Usuarios
- La misma persona de las specs 001 y 002. Usa sobre todo el modo oscuro.

## Historias de usuario
- HU-1. Como usuario, quiero ver el nombre "Toma al Día" bien escrito en todas partes, para que la app parezca cuidada.
- HU-2. Como usuario, quiero que al abrir la app aparezca su logo y pase con una animación breve a la cabecera, para que el arranque no parezca una espera vacía.
- HU-3. Como usuario, quiero una cabecera con el logo, el nombre y el botón de añadir en la misma línea, para que se vea ordenada.
- HU-4. Como usuario, quiero que la app use los colores del logo en modo claro y oscuro, para que tenga una identidad propia y se lea bien.

## Definiciones
- **Cambio**: cada uno de los cuatro bloques de esta spec. Orden de implementación: C1 nombre → C3
  cabecera → C4 estética → C2 arranque (el arranque va el último porque usa la cabecera y los colores).
- **Arranque en frío**: la primera vez que el usuario ve la app desde que iOS la cargó en memoria
  (también si iOS la cargó antes en segundo plano para el refresco de avisos).
- **Pantalla de arranque**: lo que iOS muestra mientras carga la app. Es estática: iOS no permite animarla.
- **App lista**: el momento en que la pantalla principal está preparada para mostrarse.
- **Colores del logo**: verde azulado `#0F766E`, naranja `#F97316` y menta `#DDF4EF`. Pueden usarse
  variantes más claras u oscuras del mismo tono para cumplir el contraste (RNF-1).
- **Cabecera**: la franja superior de la pantalla principal con el logo, el nombre y el botón "+".

## Requisitos funcionales

### C1 — Nombre "Toma al Día"
- RF-1: EL SISTEMA muestra el nombre "Toma al Día" bajo el icono de la pantalla de inicio, en la biblioteca de apps, en Ajustes y en las notificaciones. En la pantalla de las alarmas es deseable, pero depende de iOS.
- RF-2: EL SISTEMA escribe "Toma al Día" en todos los textos visibles que nombran la app: la cabecera, el título y el texto del aviso "Abre Toma al Día para seguir recibiendo los avisos", la explicación del permiso de alarmas y la pantalla vacía. Ningún texto visible contiene "TomaAlDia".
- RF-3: EL SISTEMA mantiene sin cambios el identificador interno de la app, para no perder los datos guardados.

### C3 — Cabecera
- RF-4: EL SISTEMA muestra en la cabecera, en una sola línea y de izquierda a derecha: el logo, del mismo tamaño que el botón "+" (incluido su círculo); el nombre "Toma al Día", y el botón "+" en el extremo derecho.
- RF-5: EL SISTEMA alinea verticalmente el logo, el nombre y el botón "+": sus centros coinciden con una tolerancia de ±1 pt.
- RF-6: MIENTRAS el usuario desplaza la lista, EL SISTEMA mantiene la cabecera fija arriba y del mismo tamaño, y la lista pasa por debajo.
- RF-7: EL SISTEMA no muestra el título grande que tenía la pantalla principal.

### C4 — Estética con los colores del logo
- RF-8: EL SISTEMA usa el verde azulado del logo como color principal: el botón "+", los botones de la barra de los formularios ("Guardar", "Cancelar"), los selectores, los pasos, los selectores de fecha, los botones de los formularios, la próxima toma y los iconos de notificación. Los botones destructivos ("Eliminar") siguen en el rojo del sistema.
- RF-9: EL SISTEMA usa el naranja del logo para el icono de las alarmas y para el aviso de permisos.
- RF-10: EL SISTEMA usa como fondo un tono menta muy suave en modo claro y un negro con un ligero tono verde en modo oscuro. Las tarjetas de la lista se distinguen del fondo en los dos modos.
- RF-11: EL SISTEMA aplica la misma estética en la pantalla principal, en los formularios, en la pantalla de reprogramar y en la pantalla vacía.

### C2 — Pantalla de arranque y animación
- RF-12: CUANDO la app arranca, EL SISTEMA muestra una pantalla de arranque con el logo centrado, con un ancho del 40 % del de la pantalla (como mucho 200 pt), sobre el color de fondo de la app. Si C4 fue rechazado, usa el fondo del sistema.
- RF-13: CUANDO la app está lista tras un arranque en frío, EL SISTEMA anima el logo desde el centro hasta su sitio en la cabecera, reduciendo su tamaño, y muestra el nombre y el contenido con un fundido en los últimos 0,3 segundos. La animación completa dura como mucho 1 segundo. Si C3 fue rechazado, el logo se desvanece en el centro en lugar de desplazarse.
- RF-14: CUANDO el usuario vuelve a la app sin que sea un arranque en frío, EL SISTEMA muestra la pantalla principal directamente, sin animación.
- RF-15: MIENTRAS esté activado "Reducir movimiento", EL SISTEMA no desplaza el logo: el logo y su fondo se desvanecen hasta dejar ver la pantalla principal, en como mucho 0,5 segundos.
- RF-16: MIENTRAS dura la animación, EL SISTEMA ignora los toques. SI la app pasa a segundo plano durante la animación, ENTONCES al volver EL SISTEMA muestra directamente el estado final.
- RF-17: CUANDO hay arranque en frío, EL SISTEMA pide los permisos del primer arranque (RF-24 de la 001) al terminar la animación. En los demás casos los pide al activarse la app, como hasta ahora.

## Requisitos no funcionales
- RNF-1: Todo el texto tiene un contraste de al menos 4,5:1 con su fondo, y los iconos de al menos 3:1, en modo claro y en modo oscuro (WCAG AA). Lo comprueba un test automático para cada pareja de color de texto o icono y fondo.
- RNF-2: Con el tamaño de texto más grande de Accesibilidad, la cabecera no corta el nombre: lo reduce o lo parte, y el logo y el botón "+" siguen visibles con su tamaño. El logo no crece con el tamaño del texto.
- RNF-3: Cada cambio (C1–C4) se puede aceptar o rechazar por separado.
- RNF-4: Los textos visibles nuevos o cambiados, incluidos el nombre bajo el icono y la explicación del permiso de alarmas, están en los catálogos de textos (constitución, principio 6).
- RNF-5: Se respetan los ajustes del sistema. Con "Reducir transparencia", iOS sustituye el cristal por un fondo opaco.

## Casos límite
- Primera vez que se abre la app: primero la animación y después los diálogos de permisos (RF-17).
- Arranque en frío al tocar una notificación: animación y después la pantalla principal.
- Lista vacía: la animación termina igual en la cabecera y debajo aparece la pantalla vacía.
- Cambio de modo claro u oscuro con la app abierta: los colores cambian al momento.
- Tras actualizar, iOS puede mostrar la pantalla de arranque o el nombre antiguos por su caché: se arregla reiniciando el iPhone (como el icono en la spec 002).
- El nombre bajo el icono es demasiado largo: iOS lo recorta con puntos suspensivos. "Toma al Día" cabe con el tamaño de texto normal.
- Búsqueda: iOS encuentra la app por su nombre visible y sin distinguir tildes ("toma al dia").

## Fuera de alcance
- Cambiar el logo o el icono (son los de la spec 002).
- Cambiar los nombres internos (código, proyecto, carpeta, identificador de la app).
- Animaciones en otras pantallas o transiciones nuevas entre pantallas.
- Elegir el tema o los colores desde la app, y variantes propias de alto contraste.
- Cambios de funcionamiento (pautas, avisos, reprogramar).
- Rediseñar los formularios más allá de aplicarles los colores y espaciados (RF-11).

## Criterios de finalización
- Cada cambio está aceptado por el autor o rechazado y deshecho, según decida.
- Tests automáticos: contraste (RNF-1), duración de la animación (≤ 1 s) y del fundido (≤ 0,5 s), y que el nombre esté en los catálogos y no quede "TomaAlDia" en ningún texto visible.
- Pruebas manuales escritas para el resto (aspecto, animación, alineación), hechas en el iPhone.
- `./scripts/verificar.sh` en verde.

## Dudas abiertas
- Ninguna.
