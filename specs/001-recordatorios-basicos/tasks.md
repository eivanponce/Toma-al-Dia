# Tareas 001 — Recordatorios básicos

> Salen 12 tareas (más de 10). El usuario pidió hacer la spec completa de una vez, así que no se divide.

- [x] **T1. Modelo del motor y cálculo de tomas de las pautas diaria, cada N horas y cada N días/semanas/meses.** RF-3, RF-4, RF-5, RNF-5
  - Hecho cuando: los tests de cruce de medianoche, referencia pasada y futura, diaria a media mañana, horario de verano (Europe/Madrid) y mensual el día 31 pasan con `swift test`.
- [x] **T2. Cálculo de tomas de las alternancias.** RF-10, RF-16
  - Hecho cuando: los tests del orden ibuprofeno → paracetamol → ibuprofeno con H = 4, con referencia pasada y futura, pasan.
- [x] **T3. Validación de medicamentos, pautas, alternancias y rango de la referencia.** RF-2, RF-3, RF-4, RF-5, RF-6, RF-11
  - Hecho cuando: los tests de nombre (vacío, espacios, 41 caracteres, repetido sin distinguir mayúsculas ni tildes), dosis, horas repetidas, rangos de N y H y referencia fuera de ±1 intervalo pasan.
- [x] **T4. Planificador de avisos: agrupación, máximos, horizonte y recordatorio.** RF-18, RF-26, RF-28
  - Hecho cuando: los tests de agrupación por minuto y tipo, recorte a 63 notificaciones, recordatorio con recorte y sin él, y horizonte de 7 días pasan.
- [x] **T5. Reprogramación y referencia propuesta.** RF-7, RF-32
  - Hecho cuando: los tests de "la próxima toma como referencia" (en medicamento y en alternancia) y de la nueva referencia y medicamento que empieza pasan.
- [x] **T6. Modelos SwiftData y conversión al motor.** RF-1, RF-13, RF-15
  - Hecho cuando: los tests de la app (contenedor en memoria) convierten un medicamento de cada tipo de pauta y una alternancia en las `EntradaDePlan` esperadas, y borrar una alternancia borra sus medicamentos.
- [x] **T7. Programadores de notificaciones y alarmas, sonido y replanificador.** RF-17–21, RF-26–28
  - Hecho cuando: los tests del `Replanificador` con dobles pasan (cancela todo, programa el plan, el recordatorio y para ante `maximumLimitReached`), y la app compila con UserNotifications y AlarmKit.
- [x] **T8. Permisos, arranque y refresco en segundo plano.** RF-24, RF-25, RF-27
  - Hecho cuando: compila, `Info.plist` contiene `NSAlarmKitUsageDescription`, `UIBackgroundModes` y `BGTaskSchedulerPermittedIdentifiers`, y la app replanifica al pasar a activa. Prueba manual: al primer arranque pide los dos permisos.
- [x] **T9. Pantalla principal.** RF-25, RF-29, RF-33, RF-34, RF-35
  - Hecho cuando: compila. Captura del simulador con datos de ejemplo y el estado vacío revisada (claro, oscuro, texto grande).
- [x] **T10. Formulario de medicamento y editor de pauta (alta, edición, borrado).** RF-1–9, RF-14
  - Hecho cuando: compila. Prueba manual: crear, editar y borrar un medicamento de cada tipo de pauta, y ver los errores de validación.
- [x] **T11. Formulario de alternancia y reprogramar.** RF-10–15, RF-29–32
  - Hecho cuando: compila. Prueba manual: crear, editar y borrar una alternancia, quitar un medicamento (con y sin rescate) y reprogramar un medicamento y una alternancia.
- [x] **T12. Textos, audio y pruebas manuales finales.** RF-19, RF-20, RNF-3, RNF-4, RNF-6
  - Hecho cuando: `comprobar-textos.swift` pasa dentro de `verificar.sh`, existe `convertir-audio.sh` y la lista de pruebas manuales del iPhone físico está escrita abajo.

## Verificado aquí
- `./scripts/verificar.sh` en verde: 34 tests del motor, 7 de la app y todas las claves de texto en el catálogo.
- Capturas del simulador con `-datosDeEjemplo`: la lista en claro y en oscuro, con texto de Accesibilidad
  XXXL (los nombres se parten sin cortarse) y el estado vacío con sus dos botones. Al arrancar se pide el
  permiso de notificaciones (RF-24).

## Pruebas manuales pendientes (iPhone físico)
Preparación: la firma ya está configurada (equipo WVFGV5D7N2). `xcodegen generate`, abrir
`TomaAlDia.xcodeproj`, elegir tu iPhone y ejecutar.

1. **Permisos (RF-24, RF-25)**: primer arranque → pide notificaciones y alarmas. Deniega uno y crea un
   medicamento de ese tipo → la pantalla principal muestra "Faltan permisos" con "Abrir Ajustes".
2. **Alarma (RF-17, RF-21, HU-2)**: medicamento "Prueba alarma", tipo Alarma, cada 1 h con la primera
   toma 2 minutos más tarde. Activa el modo silencio y la Concentración y cierra la app → suena a su
   minuto, a pantalla completa, solo con "Detener", y se repite hasta pulsarlo.
3. **Notificación (RF-17, RF-21, RF-22)**: lo mismo con tipo Notificación y sin modo silencio → llega a su
   minuto, suena una vez, y al tocarla se abre la pantalla principal.
4. **Coincidencia (RF-18)**: dos medicamentos con notificación a la misma hora → un solo aviso con los
   dos nombres. Uno con alarma y otro con notificación a la misma hora → cada uno por su lado.
5. **Alternancia (RF-10, RF-16)**: ibuprofeno (alarma) y paracetamol (notificación) cada 4 h → avisan en
   orden y cada uno con su tipo. En la lista: "Próxima: … · <medicamento>".
6. **Reprogramar (RF-29–32)**: desliza un medicamento cada 8 h → "Reprogramar" con el minuto actual
   puesto → guarda → "Próxima" pasa a +8 h. En una alternancia, elige a quién le toca y comprueba el orden.
7. **Quitar de una alternancia (RF-14)**: edita la alternancia → "Quitar de la alternancia" → se abre
   "Nueva pauta" para el otro: guarda una pauta (se queda) o cancela (se borra).
8. **Validaciones (RF-2–6, RF-11)**: nombre vacío, repetido ("ibuprofeno" frente a "Ibuprofeno"),
   41 caracteres y horas diarias repetidas → no deja guardar y explica el motivo.
9. **Sonido**: sustituida por las pruebas de la spec 002.
10. **Recordatorio (RF-28)**: medicamento cada 1 h con notificación → 63 avisos (unos 2,6 días). No abras
    la app en ese tiempo → con el último llega "Abre TomaAlDia para seguir recibiendo los avisos".
11. **Aspecto (RNF-4)**: los formularios con el texto más grande y en modo oscuro, sin texto cortado.
