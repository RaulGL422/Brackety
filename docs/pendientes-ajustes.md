# Pendientes del rediseño de Ajustes

Diferencias con la propuesta, pantalla a pantalla: `pendientes-ajustes-fidelidad.md`. Decisiones y reparto en `producto/ajustes-rediseno.md`. Propuesta en el canvas «Ajustes y panel del club · desenredo» (https://claude.ai/artifact/Dqoi5oU1bRdA4VvrNVXLaF). Nada se programa sin el «sí» de Raul.

## Más adelante (Raul, 2026-12-19)
- [ ] Catálogo de deportes compartido: cualquiera podrá crear un deporte para los demás (pueden ser cientos). «Elegir deporte» ya lleva buscador por nombre, lista con scroll y «Crear deporte»; falta el botón Filtros (sale bloqueado, «Próximamente»).
- [ ] Preparar los equipos antes de empezar el evento, para que un torneo por equipos (por ejemplo, de fútbol) llegue montado.
- [ ] Eliminatoria (cuadro): sale bloqueada en Evento y en cada categoría hasta que exista.

- [ ] Cuenta del club inscrito: que cada club vea las fichas de sus deportistas desde su cuenta (hoy los clubes son del organizador, sin cuenta).
- [ ] Foto del deportista en la ficha (nunca pública): no hay dónde subir ni guardar fotos.
- [ ] Ficha: el puesto en la cola del tapiz de cada enfrentamiento pendiente (hoy solo el tapiz).

## Lo que conlleva el rediseño
- [ ] Rehacer el modelo de datos (entidad-relación desde cero) y su migración: sin datos duplicados, inútiles ni en sitios equivocados.
- [ ] Ampliar los tests para cubrir cada detalle del cambio (servidor, pantallas y migración con datos de escenario).

- Categorías (sesión 2): grado o nivel como división; hace falta el dato en el deportista (campo, importación, formulario). Subpáginas reales de «Cómo compite» y elegir las pruebas desde la categoría.
- Nombre del sitio de juego según el deporte (tapiz, pista, campo…), cambiable por el club: unos 140 textos dicen «tapiz», con género. Hacerlo en una rama propia cuando las cuatro sesiones estén fusionadas.

## Premios (sesión 3, lo que falta)
- [ ] Por clasificación: medallas según la clasificación de la categoría, empates con las reglas de Empates.
- [ ] Premios propios por categoría y fase de liga («Como la liga» / «Propio de esta fase»).
- [ ] Mejor club (por medallero o suma de puntos), «Asistencia completa» en ligas, marcado como entregado en Podios.
- [ ] Puestos asegurados: «Avisar y dejar entregar» y «Entregar igualmente» con confirmación; máximo por combate en cada prueba.
- [ ] Ocultar el permiso de Podios con «Sin premios» (los diálogos de personal no reciben el evento hoy).
- [ ] Cambiar el encargado de un tapiz desde Directo para ayudantes con Panel de control: el servidor no les deja leer la lista de personal.
- [ ] Revisión visual con Playwright de lo de las sesiones 1 a 4.


## Visto probando en develop (Raul, 2026-12-20; no urgente)
- [ ] Premios › «Por categoría»: solo lleva a Categorías y descoloca la navegación (hay que recargar). Quitarlo o que abra los premios de esa categoría.
- [ ] iPhone: «atrás» dentro de una categoría vuelve al panel de Ajustes, carga mal y hay que recargar. Probable causa: la página de categoría no tiene dirección propia.
- [ ] Advertencias de cada prueba con etiquetas, como las generales (hoy una por línea).
- [ ] En cada prueba, una casilla para que el árbitro vea también las advertencias generales en los avisos.
