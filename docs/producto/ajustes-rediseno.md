# Rediseño de Ajustes y panel del club

Diseño aprobado por Raul el 2026-12-19: canvas «Ajustes y panel del club · desenredo» (https://claude.ai/artifact/Dqoi5oU1bRdA4VvrNVXLaF). Lo que queda para más adelante, en `docs/pendientes-ajustes.md`.

## Ramas
- Todo va en `feat/ajustes-rediseno` (desde `development`): migración grande; se fusiona a `development` cuando esté entero.
- Excepción: «Últimos resultados» va directo a `development` (`feat/latest-results`).
- Cuatro sesiones en paralelo, una rama cada una desde `feat/ajustes-rediseno` y PR hacia ella: `feat/ajustes-deporte`, `feat/ajustes-categorias`, `feat/ajustes-evento`, `feat/ajustes-personas`.
- Ninguna sesión necesita lo de otra. Cada una hace su parte del modelo de datos, su migración y sus tests.
- Migraciones: cada sesión usa su hora para no chocar: deporte `V20261220_1000`, categorías `V20261220_1100`, evento `V20261220_1200`, personas `V20261220_1300` (sufijos `_01`, `_02`… si necesita varias).
- Navegación: la sesión Evento monta el menú lateral y el índice agrupado; las demás añaden su página a la navegación que haya hoy. Al fusionar, la entrada se coloca en su grupo (choque de texto, no de lógica).
- Orden en cada sesión (Raul, 2026-12-19): primero el desarrollo completo, después los tests; los ejecuta el CI de la PR, no la sesión en local.
- Al cerrar cada sesión: modelo entidad-relación de su parte en este doc (sección Datos), tests ampliados y una línea en `estado.md`.

## Sesión 1 · Deporte y pruebas (`feat/ajustes-deporte`)
- Modo: «El mismo deporte para todo el evento» / «Varios deportes dentro del mismo evento». Se puede cambiar mientras no haya grupos; con grupos se bloquea y explica por qué.
- Elegir deporte: buscador por nombre, lista con scroll, Filtros bloqueado («Próximamente»), sin «Otro deporte»; caja «¿No está tu deporte?» con «Crear deporte». Lo creado es solo del club que lo crea.
- Prueba como página: nombre, duración, gana quien llega a, descanso, modalidad Individual / Por equipos (personas por equipo), acciones que puntúan, reglamento.
- Advertencias en escalera (1.ª, 2.ª, 3.ª… con lo que suma el rival), «La última descalifica», resumen en palabras, motivos del deporte o propios.
- «Quién la juega» sale de la prueba (se elige en Categorías).
- Empates dentro de la prueba: comparten / criterios ordenables (entre ellos, puntos a favor, diferencia, menos advertencias) / si siguen: enfrentamiento de desempate o lo decide el club. Una categoría puede tener los suyos (página «Empates» de la categoría).
- «Cambiar prueba» con enfrentamientos jugados: bloqueado; «Editar prueba» sí.
- Nombre del sitio de juego según el deporte (tapiz, pista, campo…), cambiable por el club; los textos lo usan.
- Quitar el apartado «Empates» suelto si queda dentro de la prueba. «Advertencias» (Raul, 2026-12-19): sin apartado propio; los motivos generales van arriba de Pruebas y cada prueba puede tener los suyos.

## Sesión 2 · Categorías (`feat/ajustes-categorias`)
- Categorías como pantalla (no diálogo): lista general y página de cada una.
- Nombre organizado y edad con sus campos (la edad cuenta el día del evento).
- Divisiones anidadas (p. ej. sexo › peso): sexo, peso, estatura y grado o nivel.
- Juntar divisiones con pocos inscritos: la app avisa y quien crea grupos decide a mano.
- Sin peso (o estatura) apuntado en una división que lo pide: «Falta el peso», fuera de grupos hasta que se apunte.
- Fuera el apartado «Peso y estatura»: se piden solos si una categoría se divide por ellos.
- «Cómo compite» con sus páginas: Pruebas (qué pruebas juega la categoría, antes en la prueba), Formato (Grupos; Eliminatoria bloqueada), Tapices.

## Sesión 3 · Evento, documentos, tapices y premios (`feat/ajustes-evento`)
- Menú lateral en escritorio (Directo, Inscripciones, Resultados, Ajustes), encogible a iconos; recuerda el estado en el dispositivo. Barra inferior en móvil.
- Índice de Ajustes en grupos: El evento, Deporte, Personas, Datos. Una sola cabecera por apartado; diálogos de Ajustes pasan a pantalla.
- Evento: datos del evento y formato con Eliminatoria bloqueada.
- Reglamento y documentos: «Reglamento de {deporte}» / «Reglamento general», reglamento por prueba; documentos de interés con nombre, descripción y quién los ve (por tipo de ayudante o «Todo el personal»). Solo PDF. Solo club y personal, nada público.
- Personal: el botón «Reglamento» del tapiz pasa a «Documentos» para todo el personal (reglamentos con el de la prueba actual primero y documentos de interés).
- Tapices dentro de Ajustes con «En uso». Dejar uno fuera de uso con un grupo a medias pide a qué tapiz moverlo. Los ayudantes con «Panel de control» cambian encargado y «En uso» desde Directo.
- Premios: Cómo se entregan (Sin / Por grupo / Por clasificación), medallas, orden en Podios, Mejor club (se marca entregado en Podios), por categoría. Fase de liga: «Como la liga» o «Propio de esta fase». Empates de la clasificación con las reglas de Empates. Al pasar a «Sin premios» se guardan las entregas. Puesto no asegurado: «Entregar igualmente» pide confirmación.
- Borrar pantallas sin uso y «Recuperar un dispositivo sin conexión». Desplegables con scroll en móvil.

## Sesión 4 · Personal, clubes y ficha (`feat/ajustes-personas`)
- Personal agrupado (encargados, ayudantes, pendientes de entrar) y página de cada persona: Qué hace (7 papeles) y Qué puede hacer (permisos).
- Añadir persona: Por email o Por QR, nombre y papel. QR: código, «Esperando a que entre…», usuario y contraseña de reserva. En su página: «Nuevo QR y contraseña» y «Quitar acceso».
- Clubes: lista y página del club con cifras, inscritos y su ficha; «Descargar listado» en PDF y hoja de cálculo, y «Descargar todos los listados».
- Ficha del deportista (sustituye la actual): grupo con «N ganados · N perdidos», enfrentamientos, advertencias, puesto; en ligas, bloque «En la liga» con puesto general y fases jugadas. Añade pagado / no pagado, consentimientos y foto (nunca pública).
- Quitar la hoja «Ver sus combates».
- Cada club inscrito ve las fichas de sus propios deportistas desde su cuenta.
- Puntos en la tabla del grupo: fuera en torneos, se quedan en fases de liga.

## Datos
Cada sesión escribe aquí su parte del modelo (tablas, relaciones, migración de los datos de hoy).

### Sesión 1 · Deporte
```
account 1─n sport_template (owner_account_id, null = oficial) 1─n sport_template_version
event ─ sport_version_id → sport_template_version
event 1─1 event_options (several_sports)
event 1─n modality (sport_code, tie_rules jsonb) ; category.podium › modality.tie_rules › event_options.podium
```
- `sport_template.owner_account_id` (uuid, sin FK; `V20261220_1000`): null = deporte oficial; con valor, solo lo ve esa cuenta. Los datos de hoy no cambian.
- «Crear deporte» copia las reglas de `OTHER` con el nombre dado (`CUSTOM_xxxxxxxx`, v1). Máx. 30 por cuenta; nombre único entre los visibles.
- `event_options.several_sports` y `modality.sport_code` (`V20261220_1000_01`): modo «varios deportes»; solo se cambia sin grupos y cada prueba lleva su deporte.
- `modality.tie_rules` (`V20261220_1000_02`): empates propios de la prueba; orden: categoría › prueba › evento (medallas siempre las de la categoría o del evento).
- `GET /events/disciplines?q=` devuelve oficiales + propios sin `OTHER`; `POST /events/disciplines` crea. Los eventos que ya tienen `OTHER` lo conservan.

### Sesión 3 · Evento
- `event_document` (`V20261220_1200`): id, `event_id` → `event` (borrado en cascada), nombre, descripción, `audience` (`ALL` o tipos de ayudante separados por coma, `StaffKind`; `V20261220_1400` pasa los antiguos roles), archivo, PDF, fecha.
- `PodiumRules.prizes` (`NONE` / `BY_GROUP`, por defecto `BY_GROUP`) va dentro del JSON de premios del evento y de la categoría: sin migración.

### Categorías (sesión 2)
- `event_category.divisions` (jsonb, lista, de fuera adentro) sustituye a `division`: cada nivel es `SEX` (con `sex`), `WEIGHT` o `HEIGHT` (con `over`/`upTo`). Migración `V20261220_1100`: la clase de hoy pasa a lista de uno.
- Una categoría = una hoja que compite (los grupos, podios y participantes siguen apuntando a su id). «Dividir» crea una hoja por combinación sexo › peso › estatura.
- Encaje: edad y todos los niveles. Dos categorías de las mismas edades solo conviven si algún par de niveles es disjunto.
- Sin el dato que pide un nivel: `missingMeasure` en el participante y sin categoría hasta apuntarlo. Dividir por peso o estatura sube a «obligatorio» lo que estuviera en «No se pide».
- Fuera «Peso y estatura» de Ajustes.
- Grado o nivel: no hecho (el deportista no tiene ese dato aún), en `docs/pendientes-ajustes.md`.
- «Cómo compite» va como secciones plegables de la página de la categoría (Formato, Tapices, Pruebas, Premios), no como subpáginas; la elección de pruebas sigue en Ajustes › Pruebas.

### Personas (sesión 4, `V20261220_1300__participant_paid.sql`)
- `participant` + `paid` (no nulo, `false`), `paid_changed_by` → `account` (al borrar la cuenta, nulo) y `paid_changed_at`. Sin historial: la última vez. Los inscritos de hoy quedan «no pagado».
- `PUT /events/{id}/participants/{pid}/paid` con permiso Inscripciones; la respuesta del inscrito lleva `paid`, `paidBy` y `paidAt`. Columna «Pagado» en la descarga de inscritos.
- Expediente del deportista: + `groupId` y `notes` (notas fuera de combate, solo para el club). Clasificación del grupo: + `losses`.
- Personal, Clubes y ficha no cambian tablas: personal (`event_staff`, permisos, QR) y clubes (`organization`, `event_organization`) siguen igual.

## Tests
- Servidor: servicio y controller de cada regla nueva, migración probada con datos de escenario (`docs/08-ejecucion-local.md`), matriz de permisos de los endpoints nuevos.
- Front: widget test de cada pantalla nueva en 3 tamaños.

## Estado
- 2026-12-19: diseño aprobado y dudas contestadas.
- Sesión 1: hecho selector con buscador, «Crear deporte» y sin «Otro deporte» (deporte obligatorio, ligas incluidas), modo un deporte / varios, escalera de advertencias, empates en la prueba (los de la categoría, en «Podio y empates») y bloqueo del cambio de deporte con enfrentamientos jugados. El paquete del servidor local lleva todo ello. Falta: nombre del sitio de juego (ver `pendientes-ajustes.md`).

- Sesión 3 (#322 y #326): hecho menú encogible, Tapices dentro de Ajustes (sin «Recuperar un dispositivo»), grupos del índice, Reglamento y documentos (con reglamento por prueba), «Documentos» para todo el personal, una cabecera por apartado en móvil, Formato con Eliminatoria bloqueada y Premios (sin premios / por grupo). Orden en Podios hecho (en `PodiumRules.order`, sin migración). Falta: Premios por clasificación, por categoría, Mejor club, puestos asegurados y ocultar el permiso de Podios; encargado desde Directo para ayudantes (pide servidor). «En uso» desde Directo y los diálogos de Ajustes a pantalla: hechos. Lo que falta, en `pendientes-ajustes.md`.
- 2026-12-19: sesión 4 (Personas) programada en `feat/ajustes-personas`.
