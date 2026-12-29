# Fallos del Trofeo de Navidad (2026-12-20)

Lo que falló el día del evento (Raul, 2026-12-29). Formato y reglas del evento: `competicion-2026-12-20.md`.

## TR-1 · Editar una prueba en mitad de la competición
- Pasó: con combates ya empezados, una prueba solo dejaba cambiar el nombre (`TEST_RULES_LOCKED`).
- Debe: una prueba y el reglamento del deporte se editan siempre, también con la competición en marcha.
- Regla: cada combate guarda las reglas con las que empezó (`fight_match.rules`). Editar una prueba, la duración o el límite del evento vale para los combates que empiecen desde ese momento; los empezados y los acabados no cambian. Cancelar o reiniciar un combate borra las suyas: empieza de nuevo con las actuales.
- Sigue bloqueado: cambiar el deporte de una prueba con combates jugados, y añadir o quitar pruebas (o la vuelta) en una categoría con grupos: sus combates ya están creados.
- Los reglamentos en PDF nunca estuvieron bloqueados.
- Sin red: si un dispositivo empieza un combate con las reglas viejas en su caché, al sincronizar mandan las del servidor.

## TR-2 · Los grupos no van solos a un tapiz
- Pasó: al crear un grupo se asignaba un tapiz al momento.
- Debe: los grupos hechos se juntan en una pestaña y se envían desde ahí, uno a uno o todos a la vez, a un tapiz elegido o en automático (el que antes quede libre, como hasta ahora).
- Regla: un grupo hecho espera (`fight_group.waiting`) sin tapiz ni combates; sus alumnos ya cuentan como agrupados. Al enviarlo se crean sus combates.
- App: en «Crear grupos», pestaña «Por enviar» con cuántos esperan. «Enviar» en cada uno y «Enviar los N grupos»; el tapiz elegido (o «Automático») vale para ambos. Desde «Grupos por tapiz» sale un acceso si queda alguno.
- En automático se envían por número y cada uno cuenta para el siguiente, así que se reparten. Los de categorías repartidas van siempre a los tapices libres.
- Todos o ninguno: si otra persona ya envió uno, no sale ninguno y la lista se actualiza (409 `GROUP_ALREADY_SENT`).
- Al finalizar la fase, el aviso dice cuántos grupos quedaron sin enviar.
- Permisos: «Crear grupos» o «Control». Deshacer, solo «Crear grupos».
- API: `POST /events/{id}/groups` con `hold: true` · `GET /events/{id}/waiting-groups` · `POST /events/{id}/waiting-groups/send` (`groupIds`, `matId` opcional). Sin `hold` (apps anteriores) el grupo sigue yendo directo a un tapiz: hay que actualizar la app de los ayudantes.

## Estado
En pruebas: falta la prueba a mano de Raul (`../pendientes.md`).
