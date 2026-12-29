# Premios y pantalla de la liga

Decidido por Raul el 2026-12-15 sobre el canvas «Pantalla de la liga · rediseño»
(https://claude.ai/artifact/1ow49Skkyesbh1Fm4VjpXa). Regla de siempre: lo más configurable (ajuste del
evento por defecto; la categoría puede cambiarlo). Dos ramas: `feat/liga` (A) y `feat/premios` (B).

## A · Pantalla de la liga (`feat/liga`)
- `/leagues/<fase>` rehecha como en el canvas, página 1: banda de tinta con la liga y la fila de fases;
  tarjeta «Qué toca ahora» con la acción del momento (preparar la Fase N, abrir la fase de hoy, entregar
  premios, cerrar, reabrir); clasificación en tabla por categoría (chips), puntos por fase en columnas,
  medallas, corte del podio, avisos y descalificaciones; «Descargar» con CSV, por categoría y PDF.
- Móvil: columnas F1-F4 compactas; el detalle (asistir + combates) al tocar a la persona.
- Fases previstas: solo en Ajustes de la liga › Fases; en la pantalla, tocar una lleva allí.
- **Ajustes de la liga** (pantalla nueva, índice + página como Ajustes de la fase): Nombre, Fases,
  Puntos por asistir, Podios y clasificación, Premios (de B), Entrega de premios, Cerrar la liga.
  Sustituye al diálogo «Editar la liga» y al plan de fases de la pantalla.
- **Puntos por asistir**: valor de la liga para todas las fases (10 en Yoseikan); una fase puede tener
  otro. Sale de Ajustes de la fase.
- **Reglamento**: por fase, como hoy.
- **Entrega de premios de la liga** (canvas, página 3): podio final por categoría (y general si está
  activa) con «Marcar entregado» / «Deshacer», quién y cuándo, sin red como Podios. Cada categoría se
  entrega al acabar sus combates en la última fase. Con empate sin decidir no se entrega.
- Entregan el club y los ayudantes con el permiso **Podios** de la última fase. Sin permiso nuevo.
- Si tras entregar cambia el podio: aviso «El podio cambió después de entregar» con antes y después; la
  entrega sigue marcada.
- **Cerrar la liga** con categorías sin entregar: avisa cuántas faltan y deja cerrar; se reabre.
- Servidor: tabla `league_prize_delivery` (liga, categoría o null = general, quién, cuándo, foto del
  podio), `GET /api/v1/events/{id}/league/prizes`, `PUT …/league/prizes/{categoría}` (permiso club o
  Podios de la última fase), cola sin red (`OfflineOpsKeys`).
- Escenario nuevo con una liga de 4 fases (2 jugadas, la 3.ª hoy) para Playwright y pruebas a mano.

## B · Ajuste «Premios» (`feat/premios`)
- Página «Premios» en Ajustes del evento (torneo y fase) y en Ajustes de la liga. Absorbe el podio de
  «Podios y empates»; queda «Empates».
- **Torneo / fase**: sin premios, por grupo (lo de hoy) o por clasificación de la categoría. Evento por
  defecto; cada categoría puede cambiarlo.
- **Liga**: al final (por categoría; también la general si está activa) o ninguno, y además en cada fase:
  ninguno, medallas de la fase (por grupo o por clasificación de la categoría) o solo el ganador de la
  categoría. Todo configurable por liga.
- **Sin premios** oculta: «Medallas por entregar» en Directo, la pantalla Podios, el atajo «Entregador de
  premios» y su permiso, y las medallas en clasificaciones. Directo deja de mirar `isCompetition` (#294) y
  mira el ajuste.
- **Premios especiales**, en el mismo ajuste (torneo, liga y premios por fase): «Asistencia completa»
  (solo liga: vino a todas las fases) y «Mejor club», calculado por medallero o por suma de puntos (lo
  elige el club).
- **Puestos asegurados** (opción, no siempre): «Avisar y dejar entregar». Un puesto está asegurado si
  quien le sigue no lo alcanza ganándolo todo en las fases que faltan. Máximo por combate guardado en
  cada prueba (lo rellena la plantilla del deporte: tambo 15, suelo 29, derribos 30; expresión técnica
  vacío). Una fase futura sin configurar o de otro deporte sin tope indicado: no se asegura nada.
- **Podios del ayudante**: filtros Categoría y Por entregar / Entregados; sin filtro por prueba. El
  orden lo elige el club en el ajuste «Premios» (torneo, fase o liga): «Lo último primero» o «Por
  categoría»; el ayudante no lo cambia. Valor inicial: premios al final → por categoría; por grupo o
  al acabar la categoría → lo último primero. En la última fase de una liga con premios al final,
  pestaña «Premios de la liga» (usa los endpoints de A).

## Orden
A primero. B empieza en paralelo desde `development`; la pestaña «Premios de la liga» de Podios y los
puestos asegurados esperan a que A esté fusionada.

## Estado
- A hecho (#296, #300).
- B en parte: sin premios o por grupo y el orden de Podios (#330). Lo demás, en `../pendientes-ajustes.md`.
