# Montar un evento: opciones avanzadas y franja de comenzar

Propuesta para revisar con Raul antes de programar (2026-12-06). Maquetas en el lienzo «Brackety · Trofeo» (artifact de Claude). Rama `feat/trofeo-montaje`.

## 1. Crear: lo raro, en «Opciones avanzadas»
Decidido por Raul: varias pruebas por categoría es un caso raro; va en una casilla dentro de opciones avanzadas, no a la vista. El paso a paso tras crear queda para más adelante.

**A la vista en «Nuevo evento»**: tipo (Liga o Torneo), nombre, fecha (en liga, la de la 1.ª jornada), deporte y tapices.

**«Opciones avanzadas»** (plegado; el mismo bloque en Ajustes → Evento y reglas, para cambiarlo después):
| Opción | Por defecto | Qué cambia | Restricción |
|---|---|---|---|
| Varias pruebas por categoría | apagada | Aparece la sección Pruebas en Ajustes y cada categoría elige las suyas y su orden | No se apaga si una categoría tiene pruebas con combates empezados |
| Categorías por equipos | apagada | Aparecen la duración y los puntos de equipos en Evento y reglas y la casilla de equipo en cada categoría | No se apaga con equipos creados |
| Descanso mínimo entre combates | el del deporte (30 s) | Igual que hoy | 0-600 s |
| Diferencia que acaba el combate | la del deporte (grappling 15) | Igual que hoy | No cambia una vez empezado un combate |
| Liga: puntos por asistir | 10 | Igual que hoy | Recalcula la clasificación |
| Liga: clasificación global | apagada | Igual que hoy | — |

- El deporte se sigue eligiendo con varias pruebas: da los motivos de advertencia, las medidas y el marcador base; cada prueba pone su tiempo, límite y acciones.
- Hoy Pruebas y los campos de equipos se ven siempre: con esto se ocultan hasta encender su casilla.
- Ajustes → Evento y reglas queda: nombre, fecha, duración y puntos individuales a la vista; lo de la tabla, plegado.

## 2. Franja de comenzar (opción B)
Decidido por Raul: opción B, la lista de comprobación con el botón.

**Cuándo sale**
- Antes del día del evento: nada (hoy sale siempre).
- El día del evento (fecha del evento = hoy, hora del dispositivo) o después si nadie lo comenzó: la franja.
- Comenzado o finalizado: la franja de hoy, sin cambios («En curso» con Finalizar, «Finalizado» con Reabrir).

**Quién ve qué**
- Club, o quien tenga «Comenzar y finalizar el evento»: la lista y el botón «Comenzar el evento».
- Ayudante, árbitro y mesa: una línea gris sin botón. «El club aún no ha comenzado el evento. Cuando lo haga podrás crear grupos» (ayudante) o «podrás arbitrar» (árbitro).
- Dónde: arriba del panel del club, de Categorías (ayudante) y del tapiz (árbitro), como hoy.

**Comprobaciones**, en este orden. Cada una con icono y palabra, y al tocarla lleva a su sitio.
| # | Comprobación | Correcta (se ve) | Aviso (no bloquea) |
|---|---|---|---|
| 1 | Inscritos | «24 inscritos en 3 categorías» | «Nadie inscrito todavía» (se puede inscribir el mismo día) |
| 2 | Inscritos sin categoría | — (no sale) | «3 inscritos sin categoría: no entrarán en ningún grupo» |
| 3 | Medidas obligatorias que faltan | — | «5 sin estatura: no podrán entrar en un grupo» |
| 4 | Categorías | dentro de la 1 | «Sin categorías no se pueden hacer grupos» |
| 5 | Pruebas (solo con varias pruebas) | «Cada categoría con sus pruebas» | «2 categorías sin pruebas: jugarán con las reglas del evento» |
| 6 | Tapices con árbitro | «3 tapices con árbitro» | «Tapiz 3 sin árbitro: no recibirá grupos»; ninguno: «Ningún tapiz tiene árbitro: no se pueden repartir grupos» |
| 7 | Quién hace los grupos | — | Sin ayudante con permiso de grupos: «Los grupos los haces tú» (informativo, sin color de aviso) |
| 8 | Liga, jornada 2 o siguiente | — | «12 de otras jornadas sin reinscribir», con «Reinscribir» (informativo) |

**Restricciones**
- Solo bloquea el contacto de privacidad del servidor (lo exige la API): botón desactivado y «No se puede comenzar: el servidor no tiene contacto de privacidad. Avisa a quien lo administra». La app hoy solo lo sabe al fallar; `/api/v1/info` tendría que decirlo.
- Todo lo demás avisa y deja comenzar: el día del evento se inscribe, se mide y se asignan árbitros sobre la marcha.
- Las correctas, como mucho tres líneas (1, 5 y 6); los avisos, todos. Sin avisos, el título dice «Todo listo para comenzar».
- Las comprobaciones son las de «Te falta para el día» de Ajustes (misma fuente); esa tarjeta sigue en Ajustes los días de antes.
- Al pulsar no hay confirmación (como hoy): lo que haría falta confirmar ya está en la lista.

## 3. «Pendiente de ti» en Directo
Decidido por Raul: opción 1. Hecho en `feat/trofeo-montaje`: sin la tarjeta; la revisión y el tapiz sin árbitro, en la tarjeta de su tapiz («Revisar», «Asignar árbitro»); «Sin grupo» es un número del resumen para quien puede hacer grupos.
