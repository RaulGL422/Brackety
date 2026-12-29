# Asistente de eventos y liga por fases

**Hecho** (#276, #278, #280); falta la prueba a mano de la liga (`../pendientes.md`).

Crear una liga o un torneo paso a paso, preparar cada fase siguiente y editar después todo lo creado.
Propuesta aprobada por Raul el 2026-12-12 (canvas «Liga por fases y crear evento»). Sustituye a «Nuevo evento»
y «Nueva fase» de `montar-evento.md` y `modulos/liga-fases.md`.

## Pasos
| Liga | Torneo | Preparar fase |
|---|---|---|
| Tipo · Datos · Fases · Categorías · Pruebas · Equipo · Revisar | Tipo · Datos · Categorías · Pruebas · Equipo · Revisar | Datos · Pruebas · Tapices · Qué se trae · Inscritos · Revisar |

- **Tipo**: liga (varias fases que suman) o torneo (un día).
- **Datos**: nombre; en torneo, fecha, lugar, deporte (opcional: «Ninguno de la lista» = «Otro deporte»,
  reglas en Pruebas) y tapices («Ya lo sé» o «Lo decido el día»). Con un deporte con reglas, «Varias pruebas
  en el evento» (no por defecto): sin ella no hay paso Pruebas y todas las categorías juegan sus reglas.
  Medallas, empates, peso y estatura, plegados en «Más opciones».
  Medallas y empates (el general y por categoría), peso y estatura (no se pide, opcional, obligatorio) y,
  en liga, la clasificación global.
- **Fases** (liga): número de fases, «¿Todas las fases del mismo deporte?» (sí por defecto), la fase 1
  (fecha, lugar, tapices) y lo que ya se sepa de las demás (nombre, fecha, lugar, deporte).
- **Categorías**: nombre, edades y, opcional, división por peso o estatura (límites «30, 40» crean
  -30, -40 y +40). El choque con otra categoría se ve al escribir y no deja guardar.
- **Pruebas**: desde la plantilla del deporte, copiadas de otro evento o en blanco. Cada prueba dice qué
  categorías la juegan y cómo se compite (solo o por equipos, grupos de N a M, ida y vuelta, tapiz por
  grupo o tapices libres). Una categoría puede tener su **variante** (equipos, tiempo, límite o acciones
  propias). Orden de las pruebas por categoría. Comodines, para todo el evento.
- **Equipo**: por email o con acceso QR. Sin papel: cada persona lleva sus permisos (atajos: ayudante,
  encargado de tapiz, podios). En liga, «Todas las fases» o «Solo esta fase» (el QR, siempre esta fase).
- **Revisar**: lo que falta (bloquea) y avisos (no bloquean), cada uno lleva a su paso.
- **Guardar borrador y salir** en cualquier paso: se sigue en «Mis eventos › Borradores», en cualquier
  dispositivo.
- Los puntos por asistir no se piden al crear: 10 en liga; se cambian en Ajustes de la fase.

## Preparar la fase siguiente
- Desde la pantalla de la liga o la tarjeta «Entre fases» de Mis eventos.
- Datos con lo que la liga ya sabe de esa fase. Pruebas: nuevas o copiadas de la fase anterior.
  «Qué se trae»: equipo, categorías, clubes y medidas (sí por defecto) y pruebas (no por defecto).
- «Tapices y encargados», tras «Qué se trae»: cuántos tapices y el encargado de cada uno, entre el
  equipo que viene con «Llevar su tapiz». Empieza como en la fase anterior; un tapiz nuevo, sin
  encargado. Nadie en dos tapices; sin QR (se hace en Ajustes › Tapices).
- Inscritos: todos los de la liga, a elegir (buscador, filtro por categoría, marcar lo visible) o nadie.
  Con menores, el consentimiento de tutores.

## Liga entre fases
- Mis eventos: una liga del club con su última fase acabada y fases por delante está «Entre fases»
  (primero en Próximos), con la siguiente fase prevista y «Preparar la Fase N».
- Sin número de fases: «¿Sigue la liga?». Sí prepara la siguiente; no la cierra.
- Cerrar la liga solo la pasa a Finalizados: sus resultados se pueden seguir corrigiendo y se reabre
  desde la pantalla de la liga.
- Pantalla de la liga: número de fases, cada fase prevista editable y «Cerrar la liga» / «Volver a abrir».

## Editar después (Ajustes)
- Evento y reglas: nombre, fecha y **lugar**. Con pruebas, sin las reglas de combate del evento (son de
  cada prueba); queda el descanso mínimo.
- Pruebas: la misma página de prueba que el asistente (categorías que la juegan, formato, variantes);
  «Pruebas de cada categoría» solo ordena. Comodines aquí.
- Categorías: nombre, edades y medallas. Un evento antiguo sin pruebas sigue diciendo en la categoría
  cómo compite.
- Equipo: permisos y, en liga, «Todas las fases / Solo esta fase».
- Desaparecen las opciones avanzadas (varias pruebas, categorías por equipos, tapices repartidos): se
  activan solas con lo que usan las pruebas.

## Servidor
- `POST /api/v1/events/setup`: crea el evento entero en una transacción, con los mismos servicios que
  Ajustes; si algo falla no queda nada. Devuelve los accesos QR creados para enseñarlos una vez.
- `POST /api/v1/events/{id}/league/phases`: prepara la fase siguiente (lo que se trae, pruebas, inscritos).
- `PUT /api/v1/events/{id}/league` con `plannedPhases` y el plan; `POST …/league/close {closed}`.
- `GET|POST|PUT|DELETE /api/v1/drafts`: borradores de cada cuenta (máx. 20, nadie más los ve).
- `PUT /api/v1/events/{id}/tests`: cada prueba con `format` y `plays`; las variantes son pruebas con
  `variantOf` y `categoryId`. El formato se guarda en las categorías (una sola fuente para el motor).
- Cuentas QR: no crean eventos ni borradores.
- BD (`V20261212_1000__event_wizard.sql`): `event.place`, `event_draft`, `league.planned_phases`,
  `league.closed_at`, `league_phase_plan`, variantes en `modality`, `event_staff.this_phase_only`,
  permisos en `staff_invitation`.

## Fuera por ahora
- Reglas de Suelo, Derribos y Expresión técnica: las da Raul (`pendientes.md`).
