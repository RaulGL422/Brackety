# Pendientes · liga y premios

Preguntas del rediseño de la pantalla de la liga (canvas «Pantalla de la liga · rediseño», 2026-12-15). Nada se programa sin la respuesta de Raul. Enlazado desde `pendientes.md`.

## Pantalla de la liga
- [ ] Tarjeta «Qué toca ahora» como único sitio de la acción principal (preparar, abrir la fase de hoy, entregar, cerrar, reabrir).
- [ ] Fases previstas: solo en Ajustes de la liga › Fases, o también editables desde la pantalla.
- [ ] Clasificación en móvil: columnas F1-F4 compactas o desplazamiento lateral.

## Entrega de premios de la liga
- [ ] «Cerrar la liga» exige todas las categorías entregadas o solo avisa (propuesta: avisa).
- [ ] La entrega se abre solo con todas las fases acabadas (propuesta) o también antes.
- [ ] Quién marca entregado: el club y ayudantes con permiso Podios en la última fase (propuesta), o hace falta «Todas las fases».
- [ ] Cada categoría se entrega al acabar sus combates en la última fase, sin esperar a las demás (propuesta).
- [ ] Resultado corregido tras entregar que cambia el podio: aviso en la categoría (propuesta) o deshacer la entrega.
- Servidor propuesto: tabla `league_prize_delivery` (liga, categoría o general, quién, cuándo, foto del podio), `GET …/league/prizes`, `PUT …/league/prizes/{categoría}`, cola sin red como Podios.

## Ajuste «Premios» (evento por defecto, la categoría lo cambia)
- [ ] Crear el ajuste con: sin premios, por grupo (hoy), por clasificación de la categoría.
- [ ] Fase de liga: nunca da premios, o también puede elegir «por clasificación de la categoría».
- [ ] Liga: al final por categoría, por categoría y general, o ninguno.
- [ ] Liga, en cada fase: ninguno, por grupo, por clasificación de la categoría o solo el ganador; además o en vez de los del final.
- [ ] Puestos asegurados antes del final: no, avisar, o avisar y dejar entregarlos ya. Máximo por fase según el reglamento (tambo 15, suelo 29, derribos 30 por combate, grupos de 4). Expresión técnica sin tope: ¿lo pone el club o no se calcula?
- [ ] Premios especiales: asistencia completa, mejor club, campeón de fase. ¿Alguno?
- [ ] Sin premios oculta: «Medallas por entregar» en Directo, Podios, el ayudante «Entregador de premios» y su permiso, y las medallas en clasificaciones. ¿También en descargas y PDF?
- [ ] Al existir, «Medallas por entregar» en Directo depende del ajuste y no de `isCompetition` (#294).
- [ ] Página propia «Premios» en Ajustes que absorbe el podio de «Podios y empates» (queda «Empates»).

## Podios (ayudante)
- [ ] «Ordenar: Lo último primero / Por categoría» y filtros Categoría y Prueba o división (hoy no hay). ¿«Por categoría» por defecto?
- [ ] Pestaña «Premios de la liga» en Podios de la última fase para el ayudante con permiso Podios.

## Ajustes de la fase (tabla del canvas, página 5)
- [ ] Puntos por asistir: un valor de la liga (recomendado), por fase como hoy, o de la liga con excepción por fase.
- [ ] Reglamento: uno de la liga que heredan las fases, o por fase como hoy (recomendado).
- [ ] Fase de liga: ocultar las medallas de la categoría y el podio por grupo (desde #294 no entrega).
- [ ] Aviso al renombrar una categoría en una fase (parte su clasificación de liga).
- [ ] Nuevo «Ajustes de la liga»: nombre, fases, podios y clasificación general, entrega de premios y cerrar.
