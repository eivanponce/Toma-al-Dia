# Spec 002 — Sonidos propios e icono de la app
Estado: aprobada

## Contexto y objetivo
El autor ha creado dos sonidos propios (`toma_aviso` y `toma_alarma`) y el logo de la app. Quiero que:
- cada tipo de aviso suene con su propio sonido, para saber de oído si es una notificación o una alarma;
- la app se reconozca por su icono en la pantalla de inicio, en la biblioteca de apps, en Ajustes y
  en las notificaciones.

Esta spec **sustituye** RF-19, RF-20 y RNF-6 de la spec 001, que pedían un único sonido (una voz
"Tómate la pastilla") para los dos tipos de aviso. El resto de la spec 001 no cambia.

## Usuarios
- La misma persona de la spec 001: se medica a sí misma con su propio iPhone.

## Historias de usuario
- HU-1. Como usuario, quiero que las notificaciones y las alarmas suenen distinto, para saber sin mirar el móvil qué tipo de aviso es.
- HU-2. Como usuario, quiero ver el logo de TomaAlDia como icono de la app, para encontrarla y reconocer sus avisos.

## Definiciones
- **Sonido de aviso**: el audio `toma_aviso` del autor.
- **Sonido de alarma**: el audio `toma_alarma` del autor.
- **Sonido utilizable**: está incluido en la app, dura como mucho 30 segundos y está en un formato
  que iOS acepta para avisos (CAF, WAV o AIFF).
- **Icono**: el logo del autor (cápsula verde y blanca con un círculo naranja con una marca de
  verificación, sobre fondo verde claro).

## Requisitos funcionales
- RF-1: CUANDO llega una toma con tipo de aviso notificación, EL SISTEMA reproduce una vez el sonido de aviso, también cuando el aviso agrupa varios medicamentos y tanto con la app abierta como cerrada.
- RF-2: CUANDO llega una toma con tipo de aviso alarma, EL SISTEMA reproduce el sonido de alarma hasta que el usuario pulsa "Detener" o iOS la corta según su propio límite.
- RF-3: SI el sonido de un tipo de aviso no es utilizable, ENTONCES EL SISTEMA usa en ese tipo de aviso el sonido por defecto del sistema.
- RF-4: CUANDO se envía la notificación "Abre TomaAlDia para seguir recibiendo los avisos", EL SISTEMA usa el sonido de aviso.
- RF-5: EL SISTEMA muestra el logo del autor como icono de la app en la pantalla de inicio, en la biblioteca de apps, en Ajustes y en las notificaciones. En la pantalla de las alarmas es deseable, pero depende de iOS y su ausencia no cuenta como fallo.

## Requisitos no funcionales
- RNF-1: El autor declara que los sonidos y el logo son suyos (generados con IA) y que su licencia permite publicarlos. No se usan bancos de sonidos ni imágenes de terceros.
- RNF-2: La verificación del proyecto falla si alguno de los sonidos incluidos en la app falta, no está en CAF o dura más de 30 segundos.
- RNF-3: El icono se genera a partir del logo a 1024 × 1024 px, sin canal de transparencia, y la app compila sin avisos sobre el icono.
- RNF-4: Todos los archivos originales del autor (WAV, CAF, OGG y SVG) se conservan sin modificar en el proyecto. A la app solo llegan los sonidos en CAF y el icono generado. Si el autor cambia un original, los archivos de la app se pueden regenerar con un comando. Ejemplo de duraciones actuales: aviso 1,25 s, alarma 5,9 s.
- RNF-5: En los modos oscuro y tintado de iOS, el icono es la adaptación automática que hace el sistema a partir del logo. No hay variantes propias.
- RNF-6: El icono se genera solo con herramientas que incluye macOS. La app no gana dependencias.

## Casos límite
- Una notificación y una alarma en el mismo minuto (RF-18 de la 001): cada una suena con su propio sonido.
- El recordatorio "Abre TomaAlDia…" coincide con una toma de notificación: son dos notificaciones y cada una suena con el sonido de aviso.
- La alarma dura más que su sonido: iOS lo repite en bucle. Si iOS no repite un sonido propio, se acepta su comportamiento (que suene una vez o como iOS decida) y se anota como limitación conocida.
- Se cambia un original por otro de más de 30 segundos: la verificación falla (RNF-2). Si aun así llegara a la app, ese tipo de aviso usa el sonido del sistema (RF-3).
- Los nombres que usa la app para los sonidos son fijos: renombrar un original no cambia los avisos.
- Tras actualizar la app, los avisos ya programados suenan con el sonido anterior hasta que se abre la app y se replanifican (RF-27 de la 001). Se acepta.
- Volumen: lo controla iOS. La notificación usa el volumen del timbre y la alarma el de alarma.
- Con el modo silencio activado, la notificación no suena (respeta el modo silencio) y la alarma sí, con su sonido.

## Fuera de alcance
- Elegir el sonido desde la app, por medicamento o de entre los del sistema.
- La voz "Tómate la pastilla" de la spec 001 (queda sustituida por estos dos sonidos).
- Cambiar o forzar el volumen de los avisos.
- Iconos alternativos que el usuario pueda elegir, variantes de temporada y variantes propias para los modos oscuro y tintado.
- Usar el logo dentro de las pantallas de la app (por ejemplo, en el estado vacío).

## Criterios de finalización
- Todos los RF están cubiertos por un test automático o por una prueba manual escrita, y han pasado.
- Prueba manual en el iPhone físico:
  - Una notificación suena con `toma_aviso`.
  - Una alarma suena con `toma_alarma` también en modo silencio, y se anota si iOS la repite en bucle.
  - El aviso "Abre TomaAlDia…" suena con `toma_aviso`.
  - El icono aparece en la pantalla de inicio, en la biblioteca de apps, en Ajustes y en las notificaciones.
- La spec 001 indica que RF-19, RF-20 y RNF-6 quedan sustituidos por esta spec.
- `./scripts/verificar.sh` en verde.

## Dudas abiertas
- Ninguna.
