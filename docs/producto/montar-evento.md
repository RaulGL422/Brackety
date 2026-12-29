# Montar un evento: opciones avanzadas y franja de comenzar

**Cerrado** (#246). Queda la comprobación 7 (jornada 2 de una liga).

Decidido con Raul (2026-12-06) y hecho en `feat/trofeo-montaje` (#246). Maquetas en el lienzo «Brackety · Trofeo» (artifact de Claude).

## 1. Crear: lo raro, en «Opciones avanzadas»
> Superado (2026-12-12): crear es el asistente de `asistente-eventos.md` y las opciones avanzadas desaparecen (se activan solas con las pruebas).

Decidido por Raul: lo raro va en casillas dentro de «Opciones avanzadas», no a la vista. Sin campos de número ahí: descanso y diferencia siguen en Ajustes → Evento y reglas. El paso a paso tras crear, para más adelante.

**A la vista en «Nuevo evento»**: tipo (Liga o Torneo), nombre, fecha (en liga, la de la 1.ª jornada), deporte y tapices. Una liga nace con 10 puntos por asistir (se cambian en Ajustes).

**«Opciones avanzadas»** (plegado; el mismo bloque en Ajustes → Evento y reglas, para cambiarlo después):
| Opción | Por defecto | Qué cambia | Restricción |
|---|---|---|---|
| Varias pruebas por categoría | apagada | Aparece la sección Pruebas en Ajustes y cada categoría elige las suyas y su orden | No se apaga si una categoría con grupos tiene pruebas; al apagarla, las demás pierden las suyas |
| Categorías por equipos | apagada | Aparecen la duración y los puntos de equipos en Evento y reglas y la casilla de equipo en cada categoría | No se apaga mientras haya una categoría por equipos |
| Comodines | apagada | El ayudante puede completar un grupo o un equipo con alguien que ya tiene grupo; sus combates no le puntúan. Apagada, no ve la opción y el servidor los rechaza (`WILDCARDS_OFF`) | Los comodines ya puestos se quedan al apagarla |
| Liga: clasificación global | apagada | Igual que hoy (al crear; después, en Liga) | — |

- El deporte se sigue eligiendo con varias pruebas: da los motivos de advertencia, las medidas y el marcador base; cada prueba pone su tiempo, límite y acciones.
- Pruebas y los campos de equipos se ocultan hasta encender su casilla. Crear una prueba o una categoría por equipos enciende la suya.
- Se guardan en `event_options`. Un evento sin fila (anterior o cargado de un paquete) tiene encendido lo que ya usa, y los comodines siempre (los tenía todos).

## 2. Franja de comenzar (opción B)
Decidido por Raul: opción B, la lista de comprobación con el botón, solo para quien puede comenzar.

**Cuándo sale**
- Antes del día del evento: nada (hoy sale siempre).
- El día del evento (fecha del evento = hoy, hora del dispositivo) o después si nadie lo comenzó: la franja.
- Ayudantes sin «Comenzar y finalizar»: nada (ver 3).
- Comenzado o finalizado: la franja de hoy, sin cambios («En curso» con Finalizar, «Finalizado» con Reabrir).
- Solo para el club o quien tenga «Comenzar y finalizar el evento», arriba de su panel.

**Comprobaciones**, en este orden. Cada una con icono y palabra, y al tocarla lleva a su sitio.
| # | Comprobación | Correcta (se ve) | Aviso (no bloquea) |
|---|---|---|---|
| 1 | Inscritos | «24 inscritos», y «en 3 categorías» si hay más de una | «Nadie inscrito todavía» (se puede inscribir el mismo día) |
| 2 | Inscritos fuera de toda categoría | — (no sale) | Solo con varias categorías: «3 inscritos fuera de las categorías: no entrarán en ningún grupo» |
| 3 | Medidas obligatorias que faltan | — | «5 sin estatura: no podrán entrar en un grupo» |
| 4 | Reglas de los combates | Un deporte: «Combates de 1:00, a 15 puntos» (y «equipos de 3:00» si hay equipos). Varias pruebas: «Cada categoría con sus pruebas» | Varias pruebas: «2 categorías sin pruebas: jugarán con las reglas del evento» |
| 5 | Tapices con encargado | «3 tapices con encargado» | «Tapiz 3 sin encargado: no recibirá grupos»; ninguno: «Ningún tapiz tiene encargado: no se pueden repartir grupos» |
| 6 | Quién hace los grupos | — | Sin ayudante con permiso de grupos: «Los grupos los haces tú» (nota, sin color de aviso) |
| 7 | Liga, jornada 2 o siguiente | — | «12 de otras jornadas sin reinscribir», con «Reinscribir» (nota). Sin hacer |

**Categorías: los casos**
| Caso | Qué sale | Cómo se llega |
|---|---|---|
| Sin categorías | Nada de categorías: van todos juntos | Al crear el evento nace una categoría «Todas las edades» (sin límite de edad). La primera categoría que cree el club la sustituye si aún no tiene grupos; con grupos, se queda y avisa |
| Una sola categoría | «24 inscritos»; sin línea de categorías | La de arriba o una creada a mano |
| Varias, todos caben | «24 inscritos en 3 categorías» | — |
| Varias, alguno no cabe por edad | El aviso 2 | Se arregla con su categoría a mano en Inscritos o ampliando edades |
| Por equipos | Igual, contando equipos y sueltos | — |

Alternativas descartadas para «sin categorías»: avisar «Sin categorías no se pueden hacer grupos» (hoy; obliga a crear una aunque vayan todos juntos) o que el servidor agrupe sin categoría (cambia grupos, clasificación y descargas).

**Restricciones**
- Solo bloquea el contacto de privacidad del servidor (lo exige la API): botón desactivado y «No se puede comenzar: el servidor no tiene contacto de privacidad. Avisa a quien lo administra». La vista de la fase lo dice (`privacyContact`).
- Todo lo demás avisa y deja comenzar: el día del evento se inscribe, se mide y se asignan encargados sobre la marcha.
- Las correctas, como mucho tres líneas (1, 4 y 5); los avisos, todos. Sin avisos, el título dice «Todo listo para comenzar».
- Salen de los ajustes y los inscritos del evento, como «Te falta para el día» de Ajustes; esa tarjeta sigue en Ajustes los días de antes.
- Cabe en media pantalla; si no, se desplaza dentro.
- Al pulsar no hay confirmación (como hoy): lo que haría falta confirmar ya está en la lista.

## 3. Ayudantes y encargados antes de comenzar
Decidido por Raul: sin franja; no entran al evento hasta que el club lo comience.
- En Mis eventos su tarjeta se ve con un candado y no abre: «Se abre cuando el club lo comience». Al comenzar se abre sola (Mis eventos se refresca al volver y cada poco).
- Excepción (Raul, 2026-12-06): quien inscribe entra antes al panel, solo a Inscripciones; quien mide o hace equipos, a Grupos. Lo demás (grupos, control, podios, su tapiz) espera.
- El servidor ya rechaza lo demás antes de comenzar (`PHASE_NOT_STARTED`); esto solo cambia la app.

## 4. «Pendiente de ti» en Directo
Decidido por Raul: opción 1. Hecho en `feat/trofeo-montaje`: sin la tarjeta; la revisión y el tapiz sin encargado, en la tarjeta de su tapiz («Revisar», «Asignar encargado»); «Sin grupo» es un número del resumen para quien puede hacer grupos.
