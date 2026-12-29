# Pendientes técnicos

Lo técnico que espera, sin fecha. Parte de `pendientes.md` (secciones 5 y 7). Lo hecho se borra.

- [ ] Producción: IP real de `CF-Connecting-IP` confiando solo en el túnel; Content-Security-Policy en nginx probada contra el despliegue real. (Revisión 2026-12-04: el rate limit por IP no es falsificable hoy; no exponer `api` fuera del túnel ni añadir `trustedProxies` a Tomcat.)
- [ ] `perfiles-menores`: las URLs de fotos nunca adivinables (id opaco, autorización por evento y permiso, nada servido como estático). Diseñarlo así desde el inicio por el RGPD; hoy no hay fotos en el servidor.
- [ ] Emails de auth a la cola con reintentos de `notificaciones`; enlaces con token en `api.log` cuando no hay Resend.
- [ ] Retirar `staffNames` (y `event_staff_name`, M6) ahora que el personal tiene cuenta propia.
- [ ] Reparto no reproducible: con la misma entrada, los empates del reparto (tapiz libre para el bote, combate propuesto) se deciden por el orden de `HashMap<UUID, …>` (`MatFloor`, `MatPlanner`, `CategoryRoster`), que cambia con los ids. Desempatar por número de tapiz, grupo y orden del combate; cambia comportamiento, PR aparte. Hasta entonces una semilla de `EventDaySimulationTest` no repite el mismo día.
- [ ] Mis eventos con texto al 200 % en un móvil: la barra superior desborda 45 px (la vio el test de accesibilidad de las pantallas sin sesión, 2026-11-26).
- [ ] Marcador: «Botones grandes para una mano» (propuesto en Ajustes de la app, 2026-11-26): rediseño del marcador, tarea aparte.
- [ ] Marcador en móvil (360 px): el texto de «Deshacer» corta el tiempo («+1 Rojo · 0…»).
- [ ] Refresh idempotente: caché en memoria, supone una sola instancia de la API.
- [ ] Register y forgot: pequeña diferencia de tiempo según exista la cuenta (aceptado por ahora).
- [ ] `opId` único por combate, no global; límite de tamaño del paquete `.brackety`; revisar CVE (Dependabot u OSV).
- [ ] Que el club ceda o borre su propio evento (módulo `eventos`): hasta entonces un dueño de eventos no puede borrar su cuenta (`OWNS_EVENTS`) sin el superadmin.
- [ ] Quitar un perfil lo borra (sin `deleted_at`): revisar cuando eventos o inscripciones lo referencien. Organizadores antiguos sin nombre ni CIF.
- [ ] Más adelante: 2FA, sesiones activas con "cerrar en todos", contraseñas filtradas, login con Apple, botón de Google en la app.
- [ ] Backup en Windows si el portátil llega a ser servidor fijo.
- [ ] Web sin conexión completa por https (la app guardada en el navegador); en http del pabellón no es posible.
- [ ] El socket no revisa sus suscripciones si sacan a alguien del staff (S4 de `producto/auditoria-seguridad.md`): solo oye «algo cambió» y se corrige al reconectar.
- [ ] Antes de borrar `docs/` (repositorio público): pasar lo imprescindible a `CLAUDE.md` o a un README.

- [ ] Subir Flutter a 3.50+ y pdfrx a la última (3.0.0 es la última que acepta Flutter 3.47).
- [ ] Tests de Flutter en Linux: pdfrx compila en C y pide `clang` (`sudo dnf install clang`).
- [ ] Tests de Flutter en Windows: desde pdfrx 3 (#339) piden un compilador de C (Visual Studio, «Desarrollo para el escritorio con C++»); sin él, `flutter test` no arranca.
- [ ] Descanso mínimo: el servidor comprueba el del evento (`MatchWriter`), no el propio de la prueba (`Modality.minRest`), que es el que enseña el tapiz.
- [ ] pdfrx descarga PDFium de GitHub al compilar Android y los tests, sin checksum: sin red, la compilación falla. Valorar cachearlo o fijarlo.

## Por investigar
- Sambo: confirmar con su reglamento oficial qué cabe ya en `ScoringRules` (escalera de amonestaciones, victoria total, último en puntuar) y qué falta (inmovilizaciones con cronómetro). Las hojas imprimen «Sumisión» para cualquier acción de victoria.
- [ ] Otras plantillas de deporte (judo, karate, taekwondo, fútbol) al llegar a `puntuacion`.
- [ ] Doble eliminación y repesca al llegar a `torneo`.
- [ ] Registro de tratamientos y plantilla de registro de brechas (RGPD).
