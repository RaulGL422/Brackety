# Montar un evento: opciones avanzadas y franja de comenzar

Propuesta revisada con Raul (2026-12-06). Maquetas en el lienzo «Brackety · Trofeo» (artifact de Claude). Rama `feat/trofeo-montaje`.

## 1. Crear: lo raro, en «Opciones avanzadas»
Decidido por Raul: lo raro va en casillas dentro de «Opciones avanzadas», no a la vista. Sin campos de número ahí: descanso y diferencia siguen en Ajustes → Evento y reglas. El paso a paso tras crear, para más adelante.

**A la vista en «Nuevo evento»**: tipo (Liga o Torneo), nombre, fecha (en liga, la de la 1.ª jornada), deporte y tapices.

**«Opciones avanzadas»** (plegado; el mismo bloque en Ajustes → Evento y reglas, para cambiarlo después):
| Opción | Por defecto | Qué cambia | Restricción |
|---|---|---|---|
| Varias pruebas por categoría | apagada | Aparece la sección Pruebas en Ajustes y cada categoría elige las suyas y su orden | No se apaga si una categoría tiene pruebas con combates empezados |
| Categorías por equipos | apagada | Aparecen la duración y los puntos de equipos en Evento y reglas y la casilla de equipo en cada categoría | No se apaga con equipos creados |
| Liga: puntos por asistir | 10 | Igual que hoy | Recalcula la clasificación |
| Liga: clasificación global | apagada | Igual que hoy | — |

- El deporte se sigue eligiendo con varias pruebas: da los motivos de advertencia, las medidas y el marcador base; cada prueba pone su tiempo, límite y acciones.
- Hoy Pruebas y los campos de equipos se ven siempre: con esto se ocultan hasta encender su casilla.

## 2. Franja de comenzar (opción B)
Decidido por Raul: opción B, la lista de comprobación con el botón, solo para quien puede comenzar.

**Cuándo sale**
- Antes del día del evento: nada (hoy sale siempre).
- El día del evento (fecha del evento = hoy, hora del dispositivo) o después si nadie lo comenzó: la franja.
- Comenzado o finalizado: la franja de hoy, sin cambios («En curso» con Finalizar, «Finalizado» con Reabrir).
- Solo para el club o quien tenga «Comenzar y finalizar el evento», arriba de su panel.

**Comprobaciones**, en este orden. Cada una con icono y palabra, y al tocarla lleva a su sitio.
| # | Comprobación | Correcta (se ve) | Aviso (no bloquea) |
|---|---|---|---|
| 1 | Inscritos | «24 inscritos», y «en 3 categorías» si hay más de una | «Nadie inscrito todavía» (se puede inscribir el mismo día) |
| 2 | Inscritos fuera de toda categoría | — (no sale) | Solo con varias categorías: «3 inscritos fuera de las categorías: no entrarán en ningún grupo» |
| 3 | Medidas obligatorias que faltan | — | «5 sin estatura: no podrán entrar en un grupo» |
| 4 | Reglas de los combates | Un deporte: «Combates de 1:00, a 15 puntos» (y «equipos de 3:00» si hay equipos). Varias pruebas: «Cada categoría con sus pruebas» | Varias pruebas: «2 categorías sin pruebas: jugarán con las reglas del evento» |
| 5 | Tapices con árbitro | «3 tapices con árbitro» | «Tapiz 3 sin árbitro: no recibirá grupos»; ninguno: «Ningún tapiz tiene árbitro: no se pueden repartir grupos» |
| 6 | Quién hace los grupos | — | Sin ayudante con permiso de grupos: «Los grupos los haces tú» (nota, sin color de aviso) |
| 7 | Liga, jornada 2 o siguiente | — | «12 de otras jornadas sin reinscribir», con «Reinscribir» (nota) |

**Categorías: los casos**
| Caso | Qué sale | Cómo se llega |
|---|---|---|
| Sin categorías | Nada de categorías: van todos juntos | (Propuesta de Claude, falta el sí de Raul) Al crear el evento nace una categoría «Todas las edades» (sin límite de edad). La primera categoría que cree el club la sustituye si aún no tiene grupos; con grupos, se queda y avisa |
| Una sola categoría | «24 inscritos»; sin línea de categorías | La de arriba o una creada a mano |
| Varias, todos caben | «24 inscritos en 3 categorías» | — |
| Varias, alguno no cabe por edad | El aviso 2 | Se arregla con su categoría a mano en Inscritos o ampliando edades |
| Por equipos | Igual, contando equipos y sueltos | — |

Alternativas descartadas para «sin categorías»: avisar «Sin categorías no se pueden hacer grupos» (hoy; obliga a crear una aunque vayan todos juntos) o que el servidor agrupe sin categoría (cambia grupos, clasificación y descargas).

**Restricciones**
- Solo bloquea el contacto de privacidad del servidor (lo exige la API): botón desactivado y «No se puede comenzar: el servidor no tiene contacto de privacidad. Avisa a quien lo administra». La app hoy solo lo sabe al fallar; `/api/v1/info` tendría que decirlo.
- Todo lo demás avisa y deja comenzar: el día del evento se inscribe, se mide y se asignan árbitros sobre la marcha.
- Las correctas, como mucho tres líneas (1, 4 y 5); los avisos, todos. Sin avisos, el título dice «Todo listo para comenzar».
- Las comprobaciones son las de «Te falta para el día» de Ajustes (misma fuente); esa tarjeta sigue en Ajustes los días de antes.
- Al pulsar no hay confirmación (como hoy): lo que haría falta confirmar ya está en la lista.

## 3. Ayudantes y árbitros antes de comenzar
Decidido por Raul: sin franja; no entran al evento hasta que el club lo comience.
- En Mis eventos su tarjeta se ve, pero no abre: «Empieza cuando el club lo comience». Al comenzar se abre sola (Mis eventos ya se refresca al volver y cada poco).
- Excepción (propuesta de Claude, falta el sí de Raul): quien tiene un permiso de preparación (inscribir, medir o equipos) entra antes, solo a esas pestañas: se inscribe y se mide antes de empezar. Sin esa excepción, la mesa de inscripción del día no podría trabajar.
- El servidor ya rechaza lo demás antes de comenzar (`PHASE_NOT_STARTED`); esto solo cambia la app.

## 4. «Pendiente de ti» en Directo
Decidido por Raul: opción 1. Hecho en `feat/trofeo-montaje`: sin la tarjeta; la revisión y el tapiz sin árbitro, en la tarjeta de su tapiz («Revisar», «Asignar árbitro»); «Sin grupo» es un número del resumen para quien puede hacer grupos.
