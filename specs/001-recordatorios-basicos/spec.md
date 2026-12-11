# Spec 001 — Recordatorios básicos
Estado: aprobada

> RF-19, RF-20 y RNF-6 quedan sustituidos por la spec 002 (sonidos propios e icono): cada tipo de
> aviso tiene su propio sonido (`toma_aviso` y `toma_alarma`) en lugar de la voz "Tómate la pastilla".

## Contexto y objetivo
Quiero que el iPhone me avise en el minuto exacto de cada toma de medicación, sin apuntarlo en
papel ni poner alarmas a mano en el Reloj. Tiene que servir para las pautas habituales:
- diarias a horas fijas;
- cada N horas desde una primera toma;
- cada N días, semanas o meses (pastillas semanales o mensuales);
- dos medicamentos que se alternan, por ejemplo ibuprofeno y paracetamol cada 4 horas.

La app **solo avisa**. No lleva registro de si te la has tomado: si te la tomas, cierras el aviso y
listo. Si te retrasas, entras en la app, pulsas "Reprogramar", indicas a qué hora te toca la
siguiente y el horario se recalcula desde ahí.

## Usuarios
- Una persona que se medica a sí misma y usa su propio iPhone. No hay cuentas ni varios perfiles.

## Historias de usuario
- HU-1. Como usuario, quiero dar de alta un medicamento con su pauta, para que la app me avise de cada toma.
- HU-2. Como usuario, quiero elegir para cada medicamento si me avisa con una notificación o con una alarma, para que los importantes suenen aunque tenga el móvil en silencio.
- HU-3. Como usuario, quiero alternar dos medicamentos cada X horas, para no tener que calcular a mano a qué hora toca cada uno.
- HU-4. Como usuario, quiero reprogramar una pauta cuando me retraso, para que las siguientes tomas se recalculen.
- HU-5. Como usuario, quiero ver la lista de mis medicamentos con su próxima toma, para comprobar que todo está bien programado.
- HU-6. Como usuario, quiero editar o eliminar medicamentos y alternancias, para adaptar la app cuando cambia el tratamiento.

## Definiciones
- **Medicamento**: nombre, dosis opcional en texto libre ("600 mg", "1 comprimido") y tipo de aviso.
  Cada medicamento tiene siempre exactamente una pauta. No existe el estado "sin pauta".
- **Tipo de aviso**:
  - *Notificación*: aviso con sonido que respeta el modo silencio y la Concentración del iPhone.
  - *Alarma*: suena como el despertador del iPhone, aunque estén activados el modo silencio o la Concentración.
- **Pauta**: cuándo toca un medicamento. Puede ser de cuatro tipos:
  - *Diaria*: de 1 a 12 horas fijas del día (por ejemplo, 09:00 y 21:00), todos los días.
  - *Cada N horas*: tomas separadas exactamente N horas reales, a partir de una hora de referencia.
  - *Cada N días, semanas o meses*: tomas a la misma hora local, cada N días, semanas o meses a
    partir de una hora de referencia. El día de la semana o del mes es el de la referencia.
  - *En alternancia*: el medicamento pertenece a una alternancia.
- **Hora de referencia**: fecha, hora y minuto de una toma de la pauta. A partir de ella se calculan
  todas las demás, hacia delante. Los segundos son siempre :00.
- **Alternancia**: dos medicamentos que se turnan con un intervalo de H horas entre una toma y la
  siguiente. Tiene una hora de referencia y el medicamento que toma en ella. Ejemplo: H = 4,
  referencia 08:00 con ibuprofeno → 08:00 ibuprofeno, 12:00 paracetamol, 16:00 ibuprofeno…
  Cada medicamento se toma, por tanto, cada 2·H horas.
- **Intervalo de la pauta**: N horas (cada N horas); N días, semanas o meses (cada N días, semanas o
  meses); 2·H horas (alternancia). Las pautas diarias no tienen hora de referencia.
- **Toma**: un momento concreto (fecha, hora y minuto) en el que toca un medicamento.
- **Próxima toma**: la primera toma posterior al momento actual.
- **Reprogramar**: indicar a qué hora toca la próxima toma (y, en una alternancia, de qué
  medicamento). Esa hora pasa a ser la nueva hora de referencia.
- **Pantalla principal**: la lista de medicamentos y alternancias de la app.

## Requisitos funcionales

### Medicamentos
- RF-1: CUANDO el usuario guarda un medicamento nuevo con datos y pauta válidos, EL SISTEMA lo guarda y programa los avisos de sus tomas futuras.
- RF-2: SI el nombre está vacío o solo tiene espacios, tiene más de 40 caracteres (sin contar los espacios del principio y del final), coincide con el de otro medicamento (sin distinguir mayúsculas ni tildes) o la dosis tiene más de 30 caracteres, ENTONCES EL SISTEMA no guarda el medicamento e indica qué campo falla.
- RF-3: EL SISTEMA solo acepta pautas diarias de 1 a 12 horas distintas, en horas y minutos.
- RF-4: EL SISTEMA solo acepta pautas cada N horas con N entero de 1 a 24.
- RF-5: EL SISTEMA solo acepta pautas cada N días, semanas o meses con N entero de 1 a 30. SI el día del mes de la referencia no existe en un mes, ENTONCES EL SISTEMA programa esa toma el último día de ese mes.
- RF-6: SI la hora de referencia está más de un intervalo de la pauta antes o después del momento actual, ENTONCES EL SISTEMA no la acepta e indica el rango permitido. Se aplica al crear, al editar y al reprogramar.
- RF-7: CUANDO el usuario abre la edición de un medicamento o de una alternancia, EL SISTEMA propone como hora de referencia su próxima toma. En la alternancia, propone también el medicamento al que le toca.
- RF-8: CUANDO el usuario guarda la edición de un medicamento, EL SISTEMA cancela sus avisos anteriores y programa los nuevos.
- RF-9: CUANDO el usuario elimina un medicamento que no está en una alternancia y lo confirma, EL SISTEMA lo borra y cancela sus avisos pendientes.

### Alternancias
- RF-10: CUANDO el usuario crea una alternancia, introduciendo en una misma pantalla nombre, dosis y tipo de aviso de los dos medicamentos, el intervalo H (entero de 1 a 12), la hora de referencia y el medicamento que empieza, EL SISTEMA guarda los dos medicamentos y la alternancia, y programa las tomas turnándolos cada H horas.
- RF-11: SI algún medicamento de la alternancia incumple RF-2, o los dos tienen el mismo nombre, ENTONCES EL SISTEMA no guarda la alternancia e indica qué falla.
- RF-12: CUANDO el usuario edita una alternancia, EL SISTEMA permite cambiar los datos de los dos medicamentos, el intervalo H, la hora de referencia y el medicamento que toca en ella. Al guardar, cancela los avisos anteriores y programa los nuevos.
- RF-13: CUANDO el usuario elimina una alternancia y lo confirma, EL SISTEMA borra la alternancia y sus dos medicamentos, y cancela sus avisos.
- RF-14: CUANDO el usuario quita uno de los dos medicamentos de una alternancia y lo confirma, EL SISTEMA borra ese medicamento y la alternancia, y pide una pauta para el otro medicamento. SI el usuario no le da una pauta válida (cancela), ENTONCES EL SISTEMA borra también el otro medicamento.
- RF-15: EL SISTEMA no permite cambiar la pauta de un medicamento que está en una alternancia, salvo mediante RF-14.
- RF-16: EL SISTEMA avisa de cada toma de una alternancia con el tipo de aviso del medicamento al que le toca.

### Avisos
- RF-17: CUANDO llega el minuto de una toma (hora:minuto configurados, con los segundos a :00), EL SISTEMA avisa con el tipo de aviso del medicamento, mostrando su nombre y, si la tiene, su dosis.
- RF-18: CUANDO varias tomas coinciden en el mismo minuto y tienen el mismo tipo de aviso, EL SISTEMA envía un único aviso que nombra a todos esos medicamentos. Si los tipos son distintos, cada tipo avisa por su lado.
- RF-19: EL SISTEMA usa en todos los avisos un único sonido propio de la app: una voz en español que dice "Tómate la pastilla".
- RF-20: SI el sonido propio no está disponible o no se puede usar en un tipo de aviso, ENTONCES EL SISTEMA usa en ese tipo de aviso el sonido por defecto del sistema.
- RF-21: EL SISTEMA reproduce el sonido de una notificación una sola vez. La alarma repite su sonido hasta que el usuario pulsa "Detener" o el sistema la corta, y no ofrece posponer.
- RF-22: CUANDO el usuario toca una notificación, EL SISTEMA abre la app en la pantalla principal.
- RF-23: EL SISTEMA no pide ni guarda confirmación de que la toma se ha hecho. Una toma pasada no cambia ninguna toma posterior.
- RF-24: CUANDO la app se abre por primera vez, EL SISTEMA pide los permisos de notificaciones y de alarmas.
- RF-25: MIENTRAS falte el permiso de un tipo de aviso que usa algún medicamento, EL SISTEMA muestra en la pantalla principal un aviso con los medicamentos afectados y un acceso a los Ajustes del iPhone.
- RF-26: EL SISTEMA mantiene programados por adelantado los avisos de los próximos 7 días, hasta el máximo de avisos que permita el iPhone para cada tipo.
- RF-27: CUANDO la app se abre, vuelve a primer plano o el sistema la despierta en segundo plano, EL SISTEMA vuelve a programar todos los avisos desde ese momento.
- RF-28: MIENTRAS haya algún aviso programado, EL SISTEMA programa una notificación "Abre TomaAlDia para seguir recibiendo los avisos" a la hora del último aviso programado del tipo que antes se agote (o del último aviso, si ninguno se agota antes de los 7 días). Cada vez que se vuelve a programar (RF-27), esa notificación se mueve.

### Reprogramar
- RF-29: EL SISTEMA ofrece "Reprogramar" en los medicamentos con pauta cada N horas o cada N días, semanas o meses, y en las alternancias, desde la pantalla principal y desde su edición. No lo ofrece en las pautas diarias.
- RF-30: CUANDO el usuario pulsa "Reprogramar", EL SISTEMA muestra un selector de fecha y hora de la próxima toma, con el minuto actual ya puesto y limitado por RF-6.
- RF-31: MIENTRAS se reprograma una alternancia, EL SISTEMA permite elegir también a qué medicamento le toca esa próxima toma.
- RF-32: CUANDO el usuario guarda la reprogramación, EL SISTEMA usa la fecha y hora elegidas como nueva hora de referencia (y, en una alternancia, el medicamento elegido como el que toma en ella), cancela los avisos anteriores y programa las tomas posteriores al momento actual.

### Pantalla principal
- RF-33: EL SISTEMA muestra en la pantalla principal los medicamentos y las alternancias, cada uno con su nombre, dosis, una descripción de la pauta, el tipo de aviso y la próxima toma (con la fecha si no es hoy).
- RF-34: MIENTRAS no haya ningún medicamento, EL SISTEMA muestra un mensaje con accesos para añadir un medicamento o una alternancia.
- RF-35: CUANDO pasa la hora de la próxima toma mostrada, EL SISTEMA la actualiza a la siguiente en menos de un minuto.

## Requisitos no funcionales
- RNF-1: Todos los datos se guardan solo en el iPhone. La app no se conecta a internet.
- RNF-2: El aviso de una toma llega dentro de su minuto previsto.
- RNF-3: Todos los textos de la app están en español.
- RNF-4: Las pantallas funcionan con el tamaño de texto más grande de Accesibilidad y en modo oscuro, sin texto cortado.
- RNF-5: En las pautas cada N horas y en las alternancias, las tomas están separadas exactamente por N (o H) horas reales, también cuando cambia el horario de verano. Las pautas diarias y las de cada N días, semanas o meses mantienen su hora local.
- RNF-6: El audio "Tómate la pastilla" lo aporta el autor del proyecto (generado con IA), con una licencia que permita publicarlo. No se usan bancos de sonido de terceros. Formato: entre 2 y 5 segundos, nunca más de 30.

## Casos límite
- Cada N horas cruzando la medianoche (cada 8 h desde las 16:00): la siguiente toma es a las 00:00 del día siguiente.
- Hora de referencia en el pasado (dentro de RF-6): no se avisa de las tomas pasadas, solo de las futuras de la misma secuencia.
- Referencia en el futuro: no hay tomas entre el momento actual y la nueva referencia. Las que había programadas en ese hueco se cancelan.
- Pauta diaria creada a media mañana: la primera toma es la siguiente de sus horas, hoy si todavía no ha pasado.
- Cambio de horario de verano (zona horaria Europa/Madrid):
  - Si una hora local no existe ese día (por ejemplo, 02:30 al adelantar el reloj), se avisa a la primera hora válida posterior.
  - Si existe dos veces (al retrasar el reloj), se avisa solo la primera vez.
- Pauta mensual el día 31: en febrero, el 28 (o el 29), y en abril, el 30. Al mes siguiente vuelve a ser el 31.
- Cambio de zona horaria al viajar, o cambio manual del reloj del iPhone: se recalcula al abrir la app (RF-27). Las pautas diarias y las de días, semanas o meses siguen la hora local nueva. Las cada N horas y las alternancias mantienen sus intervalos reales.
- Muchas tomas (varios medicamentos cada hora): se programan las que quepan dentro del máximo del iPhone. RF-28 avisa antes de que se acaben.
- Dos tomas en el mismo minuto: RF-18.
- Horas repetidas en una pauta diaria: no se permite guardar (RF-3).
- Se borra un medicamento con un aviso a punto de sonar: el aviso ya no suena.
- Se deniega o se retira un permiso: los avisos de ese tipo no llegan y la pantalla principal muestra RF-25. Los medicamentos no cambian solos de tipo de aviso.
- El iPhone está apagado a la hora de una toma: esa toma no se avisa después. Tras reiniciar, los avisos programados siguen funcionando.
- La alarma no se detiene: el sistema la corta y esa toma no se vuelve a avisar.

## Fuera de alcance
- Marcar tomas como hechas u omitidas, historial y estadísticas de adherencia.
- Botones en el propio aviso (aparte de "Detener" en la alarma). Posponer y repetir el aviso.
- Una pantalla con el listado de las tomas del día.
- Elegir el sonido, ni por medicamento ni de entre los del sistema (iOS no deja usar sus tonos de alarma).
- Fecha de fin o duración del tratamiento, pausar un medicamento y pautas solo algunos días de la semana.
- Alternancias de más de dos medicamentos, o un medicamento en una alternancia y además con pauta propia.
- Reprogramar las pautas diarias (se cambian editando sus horas).
- Control de stock de pastillas, widgets, Apple Watch, Siri, varios perfiles, sincronización o copias en la nube.
- Otros idiomas.

## Criterios de finalización
- Todos los RF están cubiertos por un test automático o por una prueba manual escrita, y han pasado. Lo que solo se puede comprobar a mano (sonidos, alarmas, avisos reales, aspecto de las pantallas) se cubre con una prueba manual, no con un test.
- Prueba manual en un iPhone físico:
  - Un medicamento con alarma suena con el modo silencio y la Concentración activados y la app cerrada.
  - Uno con notificación suena con la app cerrada.
  - Una alternancia de ibuprofeno y paracetamol cada 4 h avisa en el orden y a las horas correctas.
  - Reprogramar desplaza las tomas siguientes.
  - Los avisos suenan con la voz "Tómate la pastilla", o con el sonido del sistema si se aplica RF-20.
  - Los avisos llegan dentro de su minuto (RNF-2).
  - Las pantallas se ven bien con el texto más grande y en modo oscuro (RNF-4).
- `./scripts/verificar.sh` en verde.

## Dudas abiertas
- Ninguna.
