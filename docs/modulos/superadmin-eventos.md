# Superadmin · bloquear, corregir y borrar eventos

Parte de `superadmin-reportes.md`.

## Objetivo
Parar un evento mientras se revisa, corregir sus datos o quitarlo, sin perder nada por error.

## Reglas (Raul, 2026-12-29)
- **Bloquear = solo mirar**: el club y su equipo lo ven con un aviso, sin cambiar nada, tampoco el marcador. Descargar sigue permitido.
- **Combate en curso al bloquear**: su reloj se para solo (parada automática en su historial) y sigue desde ahí al desbloquear. Un «parar» que un móvil sin conexión apuntó después va a la revisión del club.
- **Liga con una fase bloqueada**: desde esa fase no se cambia nada de la liga; desde otra sí, salvo los puntos por asistir de la bloqueada; también se puede cerrar y entregar sus premios.
- **Borrar**: solo esa fase; si era la única, también la liga. Desaparece al momento, se recupera durante 30 días y después se borra del todo.
- **Corregir**: nombre, fecha y dueño. La fecha no se cambia con grupos hechos (la edad depende de ella). El dueño cambia en la liga entera: el nuevo deja sus tapices y conserva los deportes propios que ya usa el evento. En una competición, el nombre cambia también en su liga.
- Los accesos por QR se borran con su fase, salvo los que siguen en otra.
- Correo al dueño al bloquear, desbloquear, borrar y recuperar; nunca con el motivo.
- Todo pide motivo y queda en la auditoría; borrar pide además escribir el nombre.

## Datos
`event`: `blocked_at` y la fecha de borrado. Auditoría `admin_audit`.

## API
- Bajo `/api/v1/admin/events/{id}`: `PUT` (corregir), `POST /block`, `/unblock`, `/delete` y `/restore`.
- Recuperar da 409 `PHASE_TAKEN` (otra fase ocupa su número) u `OWNER_DELETED`.
- Evento bloqueado: toda escritura responde 409 `EVENT_BLOCKED` (`EventBlock`, antes del controlador, así ningún endpoint nuevo se olvida). Lo que no cambia el evento lleva `@AllowedWhenBlocked`.
- Evento borrado: igual, con `EVENT_DELETED`, a quien tenía papel en él.

## Pantallas
Boceto aprobado por Raul (2026-12-29): https://claude.ai/artifact/JZbmHoqdDa1spkpuydXX5r.
- Admin: columna Estado en la lista; en la ficha, avisos, «Corregir datos», «Bloquear» y, aparte, los cambios que cortan el evento.
- App: franja «Evento bloqueado» en todas las pantallas del evento (`BlockedEventFrame`), que aparece y se va sin recargar. Los botones que cambian algo desaparecen (`UnlessBlocked`, `MyEvent.changes`). El marcador pasa a la vista de mirar y Ajustes solo abre Descargas. Los ajustes de la liga y preparar fase no se abren (`eventRoute(onlyToChange)`).

## Offline
Lo apuntado sin conexión (marcador, grupos, premios, advertencias) espera en el dispositivo hasta que se desbloquee (o se recupere, si se borró) y no frena lo de otros eventos ni una versión nueva de la app; se reintenta cada 30 s. El encargado ve cuántas acciones esperan.

## Tests
`AdminEventLifecycleTest`; admin `event_hold_test`; app: `offline_sync_test`, `helper_offline_test` y los casos «blocked» de inicio, liga, panel, tapiz, marcador y podios, en 3 tamaños.

## Estado
En pruebas (#350).
