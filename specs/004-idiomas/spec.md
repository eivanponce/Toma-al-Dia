# Spec 004 — Idiomas
Estado: implementada

## Contexto y objetivo
La app solo está en español. Para publicarla en todo el mundo (spec 006) tiene que hablar el idioma de
cada usuario: textos, nombre, fechas, horas y plurales. Los textos ya están en catálogos, así que se trata
de añadir traducciones y de que los formatos dejen de estar fijados en español.

Esta spec cubre todos los idiomas que admite iOS salvo los que se escriben de derecha a izquierda
(árabe, hebreo…), que irán en una spec posterior.

Esta spec **sustituye** RF-1 y RF-2 de la spec 003 para los idiomas distintos del español: el nombre bajo
el icono y en la cabecera es el traducido (anexo A). En español sigue siendo "Toma al Día".

## Usuarios
- Cualquier persona que use la app en su iPhone, en su idioma.
- El autor (español), que sigue usando la app en español.

## Historias de usuario
- HU-1. Como usuario extranjero, quiero ver la app en mi idioma, para entender cada pantalla y cada aviso.
- HU-2. Como usuario, quiero ver las fechas y las horas como las uso yo (formato de mi región, 12 o 24 horas), para no confundirme de toma.
- HU-3. Como usuario, quiero que el nombre bajo el icono esté en mi idioma, para reconocer la app.

## Definiciones
- **Idioma del iPhone**: el idioma que iOS usa para la app. Es el idioma general del iPhone o el que el usuario elija solo para esta app en *Ajustes → Toma al Día → Idioma*.
- **Idiomas admitidos**: español (idioma base) y los del anexo A.
- **Nombre traducido**: el nombre de la app en cada idioma (anexo A). En la App Store el nombre sigue siendo "Toma al Día" en todos los países (spec 006).
- **Formato regional**: el orden de día y mes, los nombres abreviados de días y meses, el separador, las cifras y el reloj de 12 o 24 horas, según la región y los ajustes del iPhone (no según el idioma de la app).
- **Textos del sistema**: los que pone iOS y la app no controla (diálogo de permiso de notificaciones, botón "Detener" de la alarma en iOS 26.1+). Los traduce iOS.

## Requisitos funcionales
- RF-1: EL SISTEMA muestra en el idioma en uso todos los textos propios de la app: pantallas, botones, errores, aviso de permisos, notificaciones, alarmas, el recordatorio "Abre…", la explicación del permiso de alarmas y el nombre corto de la app.
- RF-2: EL SISTEMA usa el primer idioma de la lista de idiomas preferidos del iPhone que esté entre los idiomas admitidos; las variantes se agrupan con su idioma (portugués de Portugal → portugués de Brasil, inglés británico → inglés, español de México → español, francés de Canadá → francés, chino de Hong Kong o Taiwán → chino tradicional). SI ninguno de los idiomas preferidos está admitido, ENTONCES EL SISTEMA muestra la app en inglés.
- RF-3: EL SISTEMA muestra bajo el icono, en Ajustes y en la cabecera de la app el nombre traducido del idioma en uso (anexo A). En español sigue siendo "Toma al Día".
- RF-4: EL SISTEMA muestra las horas y fechas (próxima toma, selectores, horas de las pautas diarias y rangos de error) con el formato regional del iPhone, incluido el reloj de 12 o 24 horas, aunque el idioma de la app sea otro (inglés con región España → "Wed 16 Dec, 21:00").
- RF-4b: EL SISTEMA calcula siempre las tomas y los avisos con el calendario gregoriano, en la zona horaria del iPhone, aunque el iPhone use otro calendario (budista, japonés, islámico…). Las fechas se muestran con el calendario del usuario.
- RF-5: EL SISTEMA une las listas de nombres de medicamentos (avisos agrupados, aviso de permisos) con la conjunción y la puntuación del idioma en uso ("Ibuprofen and Paracetamol", "Ibuprofène et Paracétamol").
- RF-6: EL SISTEMA usa la forma de plural correcta de cada idioma en los textos con cantidades del anexo B ("cada hora", "cada 2 horas", "cada 5 horas" y sus equivalentes, también en idiomas con varias formas de plural como el ruso, el ucraniano o el polaco).
- RF-6b: EL SISTEMA muestra cada texto con cantidad como una frase completa con su unidad ("Cada 2 semanas"); no compone frases uniendo piezas traducidas por separado.
- RF-6c: EL SISTEMA compara los nombres de medicamentos repetidos (RF-2 de la 001) y los ordena en los avisos agrupados con las reglas del idioma en uso (en turco, "İlaç" e "ilaç" son el mismo nombre).
- RF-7: EL SISTEMA no traduce los datos que escribe el usuario (nombre y dosis de los medicamentos).
- RF-8: CUANDO el usuario cambia el idioma del iPhone (o el de la app), EL SISTEMA muestra la app en el idioma nuevo la próxima vez que se abre, y los avisos se vuelven a programar con los textos del idioma nuevo (RF-27 de la 001).

## Requisitos no funcionales
- RNF-1: Todos los textos de los catálogos (incluidas sus formas de plural) tienen traducción en todos los idiomas admitidos. La verificación del proyecto falla si falta alguna; también cuando Xcode añade sola una clave nueva sin traducir. Todo texto nuevo se traduce a todos los idiomas en la misma tarea.
- RNF-2: Ningún texto traducido se corta. Se comprueba con capturas automáticas de la pantalla principal (con datos de ejemplo) en todos los idiomas admitidos, y con los formularios en una muestra en el iPhone del autor: alemán, ruso, japonés, inglés y francés. Los idiomas con palabras largas se parten en varias líneas.
- RNF-3: Las traducciones las hace Claude a partir del español. Su calidad es buena pero no la de un traductor nativo; se revisarán con nativos en los idiomas con más usuarios cuando los haya (fuera de esta spec).
- RNF-4: Los nombres traducidos (anexo A) los aprueba el autor y caben bajo el icono sin cortarse con el tamaño de texto normal. Lo comprueba un test que mide su ancho real con la letra que usa iOS bajo los iconos; si alguno no cabe, se propone uno más corto al autor.
- RNF-6: Las cifras propias de cada idioma (si el sistema las usa) se respetan.
- RNF-5: El código, los identificadores, las specs y la documentación siguen en español (constitución, principio 6).

## Casos límite
- Idioma no admitido (por ejemplo, árabe): la app sale en inglés (RF-2).
- Usuario con el iPhone en inglés y región España: textos en inglés y fechas con el formato de España (RF-4).
- Reloj de 12 horas: "9:00 PM" en la próxima toma y en los selectores.
- Avisos agrupados de varios medicamentos en japonés o chino: la lista usa la puntuación de esos idiomas (RF-5).
- Cambio de idioma con avisos ya programados: siguen en el idioma anterior hasta que se abre la app (RF-8).
- Nombre de la alarma (AlarmKit) y de la notificación: en el idioma del iPhone en el momento de programarlas.
- Plurales con 0 o con números grandes no aplican: los intervalos van de 1 a 30.
- iPhone con idiomas "árabe, español": la app sale en español (RF-2). Solo "árabe": en inglés.
- Calendario budista o islámico: "cada mes desde el 5 de enero" avisa el 5 de cada mes gregoriano (RF-4b).

## Fuera de alcance
- Idiomas que se escriben de derecha a izquierda (árabe, hebreo, persa, urdu): spec posterior.
- Traducir la ficha de la App Store (nombre, subtítulo, descripción, capturas): spec 006.
- Un selector de idioma dentro de la app (iOS ya lo ofrece en Ajustes).
- Revisión de las traducciones por nativos.
- Traducir los sonidos (son tonos, sin voz).

## Criterios de finalización
- Capturas automáticas de la pantalla principal en todos los idiomas admitidos, revisadas sin textos cortados (RNF-2).
- Tests automáticos: elección de idioma (RF-2), calendario gregoriano (RF-4b), plurales (RF-6), comparación de nombres (RF-6c), ancho de los nombres traducidos (RNF-4) y comprobación de que no falta ninguna traducción (RNF-1).
- Prueba manual en el iPhone del autor: cambiar el idioma de la app en Ajustes y verla en inglés.
- `./scripts/verificar.sh` en verde.

## Anexo A — Idiomas admitidos y nombre traducido (aprobados por el autor el 2026-12-12)
| Idioma | Código | Nombre propuesto |
|---|---|---|
| Español (base) | es | Toma al Día |
| Inglés (idioma por defecto) | en | Dose on Time |
| Portugués (Brasil) | pt-BR | Dose em Dia |
| Francés | fr | Prise à Temps |
| Alemán | de | Tablettenzeit |
| Italiano | it | Dose Puntuale |
| Chino simplificado | zh-Hans | 按时服药 |
| Chino tradicional | zh-Hant | 按時服藥 |
| Japonés | ja | お薬タイム |
| Ucraniano | uk | Ліки вчасно |
| Ruso | ru | Пора принять |
| Catalán | ca | Presa al Dia |
| Checo | cs | Léky včas |
| Croata | hr | Na vrijeme |
| Danés | da | Pilletid |
| Neerlandés | nl | Pil op Tijd |
| Finés | fi | Lääkeaika |
| Griego | el | Ώρα χαπιού |
| Hindi | hi | समय पर दवा |
| Húngaro | hu | Gyógyszeridő |
| Indonesio | id | Minum Obat |
| Coreano | ko | 제때 복용 |
| Malayo | ms | Ubat Tepat |
| Noruego (bokmål) | nb | Pilletid |
| Polaco | pl | Leki na czas |
| Rumano | ro | Doza la timp |
| Eslovaco | sk | Lieky načas |
| Sueco | sv | Medicintid |
| Tailandés | th | กินยาตรงเวลา |
| Turco | tr | İlaç Vakti |
| Vietnamita | vi | Uống Thuốc |

> Medido el 2026-12-12: el límite real bajo el icono es de unos 81–82 pt (en ruso, «Напоминания», 81,1 pt, cabe entera).
> «Пора принять» (81,3 pt) y «Dose Puntuale» (81,8 pt) quedan justo en el límite: riesgo aceptado por el autor.
> «Приём вовремя» y «Ώρα φαρμάκου» no cabían y se cambiaron con su aprobación.

## Anexo B — Textos con cantidades (RF-6)
- Cada N horas (pauta y paso del formulario).
- Cada N días, cada N semanas, cada N meses (pauta y paso del formulario, con la unidad incluida).
- Alternos cada N h (descripción) y "cada N h entre una toma y la siguiente" (paso de la alternancia).

## Dudas abiertas
- Ninguna.
