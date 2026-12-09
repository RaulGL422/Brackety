# Panel del club: rediseño, segunda vuelta

Sigue a `panel-club-rediseno.md`. Lienzo aprobado por Raul el 2026-12-08 («esta perfe, deja todo funcionando»). Rama `feat/trofeo-pantallas`. Decisiones en `decisiones.md` (2026-12-08).

## Objetivo
- Podio y empates decididos por el club, no fijos.
- Tapices: cada categoría elige si sus grupos van a un tapiz o se reparten.
- Resultados por grupos con su estado y el empate pendiente a mano.
- Encargado de tapiz o acceso QR en un solo diálogo.
- Importar empieza por la plantilla, con un texto para una IA externa.

## Reglas
- **Podios y empates** (Ajustes > Competición): medallas de cada metal (0 a 16 en total) en el orden de la clasificación del grupo. Empate a combates ganados: compartir el puesto, criterios en orden (enfrentamiento directo, más puntos, mejor diferencia, menos advertencias) y después compartir, combate o el club; combate de desempate en el mismo tapiz; o lo decide el club. Por defecto 1, 1 y 2 terceros, criterios puntos y advertencias, y después el club.
- Cada categoría usa el podio del evento o el suyo (diálogo de la categoría, «Podio y empates»).
- **Combates repartidos** (opción avanzada `sharedMats`): sin ella, ningún grupo se reparte, tampoco los de equipos. Con ella, cada categoría elige «Cada grupo en su tapiz» o «Repartidos»: sus combates van al primer tapiz libre.
- Un grupo acabado con empate por medalla no da podio hasta que se resuelva: el club ordena, o se juega el combate.
- El QR del encargado solo se ofrece en tapices cuyo encargado entró con un acceso QR.
- El texto para la IA avisa de que la lista lleva datos personales, a menudo de menores; la app no usa IA.
- «Ver sus combates» en Inscripciones, solo con el evento comenzado.

## Datos
- `event_options.podium` y `event_category.podium` (JSON; nulo = el por defecto o el del evento); `event_category.mat_mode` (`OWN`/`SHARED`); `event_options.shared_mats`. Migración `V20261209_1000__mats_and_podiums.sql`: los eventos con categorías por equipos conservan sus equipos repartidos.
- `fight_match.tiebreak`: el combate de desempate solo ordena a los empatados; no suma a la clasificación. Usa la primera prueba de la categoría (si tiene).

## API
- `PUT /events/{id}/settings` lleva `sharedMats` y `podium`; las categorías, `matMode` y `podium`. `PODIUM_INVALID` si no cuadra.
- `GET /events/{id}/group-results`: cada grupo con estado (`TODO`/`LIVE`/`DONE`), jugados de total, tapiz, hora de fin, empate pendiente (`DECIDE`/`MATCH`/`MATCH_RUNNING`) y filas con puesto, medalla y empate.
- `POST /events/{id}/groups/{groupId}/tiebreak-matches`: añade el combate de desempate.

## Pantallas
- **Directo**: en móvil, cada tarjeta de tapiz lleva su previsión y arriba hay chips para saltar a un tapiz; en tablet y escritorio, una previsión común. Bloque «Combates repartidos» por categoría si alguna los reparte.
- **Tapices**: «Añadir tapiz» y «Elegir encargado» abren el mismo diálogo (aquí, libre, en otro tapiz, nadie o «Lo decido después», y «¿No tiene cuenta?» con nombre y QR). Guarda al momento.
- **Resultados > Por grupos**: chips de categoría (abre en la que tenga un empate pendiente), «N de M grupos acabados. Podio: …», tarjetas con estado, «Provisional: puede cambiar», medallas y el bloque del empate.
- **Ajustes > Podios y empates**: pasos por metal con ejemplo de un grupo de 4 y de 3; opción de empate con sus criterios.
- **Inscripciones > Importar**: pasos Plantilla, Subir y Revisar; tabla de columnas, descarga, texto para la IA con «Copiar» y el aviso.
- **Descargas**: el registro de quién descargó datos personales se ve también fuera de la web.

## Offline
- Nada nuevo: el podio y los empates se calculan en el servidor; Directo y Resultados se recargan por el canal en vivo.

## Tests
- Servidor: `TestMatchesTest` (estados y empate pendiente), reglas del podio y tapices por categoría.
- App: `podium_rules_test.dart`, `club_redesign_test.dart` (podio, resultados por grupos, combates repartidos, diálogo del encargado, plantilla; 3 tamaños y texto al 200 %), `club_panel_screen_test.dart`.

## Estado
- Hecho en la rama; pendiente de probar a mano (`pendientes.md`).
- Después, en otra rama: «Encargado» pasa a «Encargado» en código, textos y BD.
