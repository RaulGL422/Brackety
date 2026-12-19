# Pendientes del rediseño de Ajustes

Decisiones y reparto en `producto/ajustes-rediseno.md`. Propuesta en el canvas «Ajustes y panel del club · desenredo» (https://claude.ai/artifact/Dqoi5oU1bRdA4VvrNVXLaF). Nada se programa sin el «sí» de Raul.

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
- Ajustes › Advertencias (lista de motivos del evento) se queda por ahora: quitarlo exige que cada prueba tenga su lista y que todo evento muestre al menos una prueba, con migración de las listas de hoy.
