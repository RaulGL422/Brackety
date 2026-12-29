# Módulo · superadmin-reportes

## Objetivo
Panel exclusivo de Raul (web `admin`) y sistema de reportes de usuarios.

## Acceso
Usuario único definido por variables de entorno + Cloudflare Access. Sin otro registro. Auditoría de cada acción.

## Funciones
- Métricas: usuarios, eventos, actividad, errores.
- Usuarios: listar, buscar, bloquear/desbloquear, borrado RGPD con auditoría.
- Cuentas de soporte (Raul, 2026-11-25): el superadmin activa o quita «soporte» a una cuenta, con motivo (auditoría `SUPPORT_CHANGED`). Solo ellas, y cualquiera en debug, ven la pantalla Conexión de la app (al final de Ajustes); los clientes nunca.
- Entidades y clubes: **verificar** (insignia) para evitar suplantación.
- Eventos: listar, bloquear, corregir, borrar y recuperar, con motivo y auditoría: `superadmin-eventos.md`.
- Operaciones de evento (pedidas por Raul para la F1, 2026-11-10), con motivo obligatorio y auditoría:
  - **Reiniciar un combate**: se borran sus acciones y las del móvil guardadas para revisión; vuelve a pendiente.
  - **Deshacer un grupo**: se borran el grupo y sus combates (también los disputados); sus alumnos vuelven a estar sin grupo. Un equipo fantasma del grupo se borra con él.
  - **Vaciar la competición**: se borran todos los grupos, combates y equipos (decidido por Raul: los equipos también); se conservan configuración, tapices, encargados e inscritos. El siguiente grupo vuelve a ser el 1.
  - **Finalizar a la fuerza** (Raul, 2026-12-15): finaliza la fase aunque haya combates en curso o en revisión (quedan sin jugar) o no haya empezado; el club la reabre. Ya finalizada, 409. Auditado como `CONTROL_CHANGE`.
- Rankings: recálculo.
- **Reportes**: listado con quién lo envió, tipo, estado y notas.

## Reportes
- Se puede reportar un error técnico o un evento en el que se participa. Usuario y contenido, cuando la app tenga algo que reportar de ellos.
- Los envía cualquiera con sesión, también con acceso por QR (que deja de ver los suyos cuando acaba su acceso). Máximo 10 al día por cuenta.
- Campos: tipo, motivo (120), descripción (2000), autor, evento, estado (abierto / en revisión / cerrado) y notas (solo del superadmin).
- Al crear uno llega un email a `SUPERADMIN_EMAIL` con el tipo y el enlace al panel, nunca con lo escrito: puede nombrar a un menor.
- El autor ve el estado del suyo, no las notas.
- Se borra un año después de cerrarse (reabrirlo para la cuenta) o, si no se cierra, dos años después de enviarse. Si se borra la cuenta del autor (o el evento), el reporte sigue sin nombrarlo.
- En el portátil del pabellón se quedan en su base de datos: no llegan a la Pi.

## Datos
`report`, `admin_audit` (con `reason` desde las operaciones de evento), `verification`.

## API (hecho)
- Todo bajo `/api/v1/admin/**`: Cloudflare Access y token de superadmin.
- `GET /metrics`: usuarios (activos, sin verificar, altas y borrados pendientes, organizadores por validar, sesiones abiertas, bloqueos activos, por perfil), eventos (total, hoy o después, inscritos, importaciones y alumnos importados en 7 días), actividad (en 24 h: combates terminados, acciones del marcador sin las automáticas, grupos creados; ahora: en curso y en revisión) y servidor (5xx desde el arranque, de los temporizadores `http.server.requests` de Spring; se reinicia con la API). Nada se guarda aparte.
- `GET /users?q&page&size`: cuentas, más nueva primero; `q` busca en el email y en el nombre de la organización (los comodines de LIKE son texto). `GET /users/{id}`: perfiles, métodos de acceso, eventos propios y donde ayuda, última sesión, suspendida desde, fecha de purga.
- Con `{"reason"}` y auditoría: `POST /users/{id}/suspend` y `/unsuspend` (204, idempotentes) y `/delete` (`{deletesOn}`): el mismo borrado lógico que pide el usuario (email, purga a los 30 días, se puede restaurar entrando); dueño de eventos, 409 `OWNS_EVENTS`. Cuenta borrada o inexistente, 404.
- `GET /events?page&size` (size 1-100, por defecto 20; más nuevo primero): `items` con tapices, inscritos, grupos, combates terminados y totales; `total`.
- `GET /events/{id}`: tapices con su encargado, grupos por número con sus combates en orden (lado = nombre o número de equipo, marcador, estado, en revisión).
- `POST /matches/{id}/reset`, `POST /groups/{id}/dissolve` (204) `POST /events/{id}/clear-competition` (`{groups, teams}`) y `POST /events/{id}/finish` (204), con `{"reason"}` (1-300). Sin motivo, 400 y nada cambia. Inexistente, 404.
- Reportes del usuario (fuera de `/admin`, con sesión): `POST /api/v1/reports` (`{type: ERROR|EVENT, reason, description, eventId}`; `eventId` solo y siempre con EVENT; evento sin papel en él, 404; más de 10 en 24 h, 409 `TOO_MANY_REPORTS`) y `GET /api/v1/reports` (los 50 últimos suyos). También salen en su exportación de datos.
- `GET /reports?status&page&size` y `PUT /reports/{id}` (`{status, notes}`, 204): auditoría `REPORT_REVIEWED` con el cambio de estado, sin las notas.
- Bajo el bloqueo de fila del combate (reiniciar) o del evento (deshacer y vaciar), como el marcador y crear grupo.

## Pantallas (hecho)
- Admin, portada: una tarjeta por cifra en secciones (Usuarios, Perfiles, Eventos, Actividad, Servidor), con actualizar. Sin color salvo combates en revisión (aviso) y 5xx (error), siempre con icono y texto.
- Admin, pestaña **Usuarios**: lista paginada con buscador (tabla o tarjetas) y la ficha de la cuenta con Suspender o Levantar la suspensión, Activar o Quitar soporte, y Borrar (escribiendo el email). El estado va con palabras.
- Admin, pestaña **Eventos**: lista paginada (tabla en escritorio, tarjetas en móvil) y, al abrir uno, su detalle en la misma pestaña.
- Importar evento (Raul, 2026-12-14): `POST /api/v1/admin/events/import?accountId&name&date` con el `.brackety` o el `.zip`. Solo a una cuenta con perfil Club; crea un evento nuevo con ajustes, pruebas, categorías, tapices (sin encargado) y reglamentos, sin inscritos, personal, clubes ni resultados. Auditoría `CONTROL_CHANGE`. `dryRun=true` (sin cuenta, nombre ni fecha) devuelve el resumen sin crear nada. Pantalla: «Importar evento» en Eventos y «Darle un evento» en la ficha de una cuenta de club; resumen «Lo que entra / Lo que se queda fuera», solo cuentas de club, fecha vacía (Raul, 2026-12-15).
- Detalle (2026-11-12): cada tapiz con su **orden previsto** (desplegable: hora estimada, grupo y combate en el orden en que el recomendador se los daría al encargado si todo va según lo previsto; `MatPlanner` simula todos los tapices a la vez); cada grupo con sus integrantes (fantasma marcado) y los equipos con sus integrantes.
- Cada operación pide el motivo; vaciar pide además escribir el nombre del evento. Al acabar recarga el detalle y la lista; un 404 recarga y avisa.

## Pantallas de reportes (hecho)
Boceto aprobado por Raul (2026-12-29): https://claude.ai/artifact/QpewCCNqptpWJTdi3iqTVx. Cambio sobre él: los filtros del superadmin van por estado.
- App, **Avisar de un problema** (`/report`): solo desde el menú de cuenta, también con acceso por QR. Formulario y «Tus avisos» (dos columnas en escritorio, apilado en el resto). Si no se envía, dice por qué y conserva lo escrito.
- Admin, pestaña **Reportes**: filtros Abiertos (al entrar), En revisión, Cerrados y Todos; lista y ficha a la vez en escritorio, la ficha encima en móvil. En la ficha se cambian el estado y las notas.
- Estados y fila de un reporte: `brackety_core` (`ReportStatus`, `ReportTile`), los mismos en las dos.

## Tests
Acceso solo con Access y credenciales, auditoría, bloqueo de usuario/evento, flujo de reportes, borrado diferido.
- Hecho: `AdminUserControllerTest` (búsqueda y páginas, comodines, ficha, suspender cierra la sesión y bloquea la entrada hasta levantarla, borrar y dueño de eventos, motivo obligatorio, solo superadmin, 404); admin `users_screen_test` en 3 tamaños; app: login de una cuenta suspendida.
- Hecho: `ReportControllerTest` (enviar y ver solo los propios, email sin lo escrito, evento ajeno, límites, 10 al día, acceso por QR, autor borrado, purga al año y reabrir) y `AdminReportControllerTest` (lista, cerrar y reabrir, notas privadas, solo superadmin). App `report_screen_test` y admin `reports_screen_test`, en 3 tamaños y con texto al 200 %.
- Hecho: `AdminMetricsControllerTest` (cifras, todos los perfiles aunque estén a 0, marcador en la actividad sin paradas automáticas, solo superadmin); admin `dashboard_screen_test` en 3 tamaños (cifras, avisos con icono, actualizar).
- Bloquear, corregir y borrar eventos: `superadmin-eventos.md`.
- Hecho: `AdminEventControllerTest` (lista paginada y límites, detalle, reiniciar y volver a empezar, deshacer y reagrupar, vaciar conservando inscritos y numerando desde 1, motivo obligatorio, solo superadmin, 404). Admin: `events_screen_test` en 3 tamaños (lista, detalle, reiniciar, cancelar, deshacer, vaciar con nombre, 404, páginas).

## Estado
En curso: operaciones de evento (#64), métricas (#67), usuarios (#68), reportes (#347, en pruebas) y bloquear, corregir y borrar eventos (#350, en pruebas).
