# Pendientes

Lo que espera a alguien, ordenado por quién tiene que actuar. Lo hecho se borra (queda en git y en `decisiones.md`).

## 1. Preguntas para Raul
### Producto
- [ ] Combate de desempate: hoy usa la primera prueba de la categoría. ¿Elegir la prueba al lanzarlo?
- [ ] Tapiz con categorías de pruebas distintas (`MixedTestsMatTest`): el «paso de prueba» es del tapiz, por posición. Si lo que queda de la 1.ª prueba de una está en descanso, el tapiz no recomienda nada aunque la otra tenga su 2.ª lista. ¿Que cada categoría avance sola?
- [ ] GR-2 (cuando Raul pueda; el arreglo no la espera): probar en debug con el iPhone (Safari) el QR abierto desde la cámara y desde una web lectora; volver a entrar con usuario y contraseña. Debug ya preparado (2026-11-22): `ACCESS_TTL=1m`, cuenta `club1`/`club1`, evento «Open de Grappling». Al acabar, quitar `ACCESS_TTL` de `deploy/.env.debug` en la Pi (copia en `.env.debug.bak-gr2`) y `./deploy.sh debug`.
- [ ] Puntuación de la F2 (armas) y escalas de la F3 (`reglamentos/yoseikan-2027.md`, sección de abajo).
- [ ] Correos: elegir de la lista propuesta (`modulos/notificaciones.md`, «Propuesta a Raul») y si vale enviar resultados por correo; llevan datos de menores (`06-legal-rgpd.md`).
- [ ] F1-4: revisar la lista de motivos de advertencia del tambo (reglamento, cap. 3.1). Se cambia en `Discipline` o por evento.
- [ ] F2-4: dividir una categoría por sexo o peso, cuando una modalidad lo pida (en la F2 solo edad).
- [ ] Grupo con sobrante: promedio por combate, puntos brutos o caso a caso; será opción del evento.
- [ ] Equipos en torneos: plantilla, suplentes y entrenadores. Categorías reales por equipos y si hay ranking de equipos (`modulos/prototipo-f1-equipos.md`).
- [ ] Plantillas de deporte (`producto/plantillas-deporte.md`): ¿dueño la cuenta o el club? ¿galería pública o primero por enlace? ¿moderación previa o denuncias? ¿autor visible?
- [ ] Exportar a medida: probar la pantalla, «Para publicar», un ayudante con y sin «Descargar datos personales» y la auditoría en Personal (`producto/exportaciones.md`). Y cada descarga del panel y de la Liga abriéndose ya preparada, recordada y con «Restablecer» (`producto/exportaciones-descargas.md`).
- [ ] Grappling: un combate reabierto por un punto olvidado no lo admite (el tiempo acabó); solo quitar puntos o añadir tiempo y volver a empezar. ¿Se permite sumar al corregir, como en tambo?
- [ ] Grappling: una persona va a una sola categoría por evento. ¿Gi y sin gi como dos eventos, o varias categorías por persona?
- [ ] Torneo ≠ liga (Raul, 2026-11-21, **muy importante**): un torneo (evento suelto, p. ej. grappling) hoy se ve con fases, podio de liga, puntos por asistir y demás conceptos de liga. No tiene nada que ver con una liga: cada tipo debe mostrar solo lo suyo, en Mis eventos, panel, ajustes y clasificaciones. Revisar todas las pantallas con esa diferencia. Mis eventos ya no habla de fases en un evento de una sola; para etiquetar «Liga» o «Competición» falta guardar el tipo al crearlo. Raul (2026-11-30): ni «Fase» en un torneo, y el tipo visible en BD (TN-1, `producto/competicion-2026-12-20.md`). Repaso de pantallas y descargas hecho (TN-1): probarlo con un torneo en debug.
- [ ] Configuración del evento (Raul, 2026-11-21): da pereza configurar. Jugar con tamaños, subsecciones (desplegables) y mostrar según importancia; lo secundario, oculto tras interruptores. Rediseño en `producto/eventos-ux.md`.
- [ ] Probar a mano (Raul) montar el evento (`producto/montar-evento.md`): crear liga y torneo, opciones avanzadas, «Todas las edades», franja B el día del evento y Mis eventos de un ayudante antes de comenzar.
- [ ] Montar el evento, lo que queda (`producto/montar-evento.md`): comprobación 7 de la franja (liga, reinscribir); «Todas las edades» se guarda en español y en inglés se ve así; tests de servidor de `TESTS_IN_USE` con grupos, «Todas las edades» con grupos, opciones en la jornada 2 y `privacyContact` falso.
- [ ] Foto de perfil (Raul, 2026-11-26): poder ponerla en la cuenta (hoy, iniciales). Las fotos nunca son públicas (`06-legal-rgpd.md`): ¿quién la ve? ¿y en perfiles de menores?
- [ ] Gestión del club (`producto/gestion-club.md`): ¿se amplía el alcance? Si se cobra o factura: forma jurídica, asesor y contratos.

### Técnicas y diseño
- [ ] Reglas del backend sin cumplir (`producto/auditoria-codigo.md`, punto 8): ¿borrado lógico de eventos? ¿paginación solo en listados del superadmin?
- [ ] Diseño: ¿color de acento solo para navegación y enlaces? (`producto/diseno-revision.md`).
- [ ] Organizadores sin CIF español (NIF, NIE, extranjeros): ¿se admiten?
- [ ] Registro con el email de una cuenta borrada hace más de 30 días y aún sin purgar: el aviso ofrece cancelar el borrado y ya no se puede. ¿Callar o mensaje distinto?
- [ ] ¿Textos de error también en el servidor, o solo la app traduce por `code`?
- [ ] Aviso "tu email ha cambiado": sin canal de soporte no hay recuperación si lo cambió un atacante. Definir con el email de privacidad.
- [ ] Exportación de datos sin el `sub` de Google: confirmarlo en la revisión legal.
- [ ] Endpoints E1-E3 y CSP completa: `producto/auditoria-endpoints.md` y `auditoria-seguridad.md`.

## 2. Pruebas a mano (Raul)
- [ ] «Encargado» en lugar de «árbitro»: Tapices, Personal, QR, marcador (empate «Decide el encargado») y descargas; un `.brackety` exportado antes de la actualización arranca el pabellón con sus encargados. Actualizar todas las apps Android antes del 20-12.
Todo está fusionado; falta comprobarlo en debug o en la Pi.
- [ ] «Premios entregados»: en `trofeo-navidad` con `ayudante2`, marcar un grupo (en Podios y en Directo con `club1`), deshacerlo (aviso y lista), marcar en modo avión (al volver la red lo ve el club) y ver que el encargado no puede reabrir un combate de un grupo entregado.
- [ ] QR de solo podios: en `trofeo-navidad`, crear un QR de ayudante con solo «Podios», escanearlo y ver que solo abre «Podios» (y `ayudante2`, igual).
- [ ] Panel del club rediseñado (`producto/panel-club-rediseno-2.md`): «Podios y empates» y el podio propio de una categoría; categorías con combates repartidos y su bloque en Directo; un empate por medalla (decidir el puesto y combate de desempate); añadir tapiz con encargado por QR; importar con el texto para la IA. En móvil y escritorio, claro y oscuro.
- [ ] Inscripciones e importar CSV (`producto/panel-club-rediseno.md`, 6 y 7): filtros y su número, detalle y borrar, inscribir y editar por pasos con la casilla; importar un CSV guardado desde Excel (con y sin «CSV UTF-8») y otro con un error, para ver la línea. En móvil y escritorio, claro y oscuro.
- [ ] GR-10: subir el PDF del reglamento desde el iPhone (Safari) y abrirlo (#171).
- [ ] GR-11: Ajustes con Guardar; añadir un tapiz, salir y volver (#170).
- [ ] `auth` completo: registro, login y bloqueo, verificación, recuperación, Google, perfiles, cambio de email, borrado y restaurar, exportación; admin con superadmin (`modulos/auth.md`).
- [ ] `legal-paginas`: páginas, casilla del registro, pie y ajustes.
- [ ] Grappling (G1-G5): escenario `grappling`; marcador, prórroga, puntos de clasificación y «Nuevo evento» (`producto/grappling.md`).
- [ ] Liga y fases: liga primero, podios de un toque, reinscripción, puntos por asistir (#81, #86, #89).
- [ ] Tiempo real: el marcador, el tablero, Tapices y Puntuaciones se actualizan solos.
- [ ] Offline: marcador sin red en APK y web, revisión del club (Aplicar o Descartar) con un combate en revisión, rescate por CSV.
- [ ] Pabellón: superadmin del portátil, .zip del evento, importar resultados en la Pi, permisos de «Personal» en el paquete (#133).
- [ ] Importación de alumnos: una lectura real en la Pi.
- [ ] Prototipo y F1: crear grupos con tapiz, marcador con reglas y mesa, comodines (#104, F1-2), feedback in situ, inhabilitar tapiz (#97, #105), propuestas estables (#100), advertencias en la ficha (#99), diálogos en móvil (#98).
- [ ] Datos tras la F1: M1 reglas (#107), alumno único (#109), club único (#111), sexo y peso (#112), peso obligatorio (#113), edades mezcladas (#114).
- [ ] Antes de desplegar #109 en la Pi: `select person_id from participant group by person_id having count(distinct birth_date) > 1;` vacío. Revisar los comodines de la F1 y su clasificación.
- [ ] Descargas: CSV por categoría (#108), PDF (#110), nombres de archivo (#132).
- [ ] Fase: comenzar, finalizar con pendientes, reabrir con motivo y correo del día siguiente (#129).
- [ ] Personal: dar y quitar permisos; ayudante solo de mirar, otro solo de alumnos, encargado que hace grupos (#130, #131). Invitar a un email real con Resend (#122).
- [ ] Debug: cargar `yoseikan-f1` en una fecha simulada, copia, cambio y restaurar (#115, #117); `./deploy.sh debug` y `debug-stop` sin tocar producción.
- [ ] Banner de arranque del servidor (#128) y rediseño neutro en las pantallas de la F1.
- [ ] Campana del marcador con un iPhone en silencio.

## 3. Raul fuera del código (cuentas y servicios)
- [ ] Cloudflare (túnel, hostnames, Access y WebSocket ya funcionan, 2026-12-03): crear la regla de límite de `/api/v1/auth/` (`09-despliegue.md`, paso 8) y entrar desde datos móviles en el iPhone y un Android (login, marcador y tablero en tiempo real).
- [ ] Resend: API key y remitente verificado en `rgal.dev`.
- [ ] Android: canal para descargar el APK; entonces la actualización obligatoria enlaza a él (`01-arquitectura.md`).
- [ ] Google Cloud: OAuth client IDs (web y Android, SHA-1 de debug y release) en `GOOGLE_CLIENT_ID`.
- [ ] Debug en la Pi: segundo túnel, Access, variables `DEBUG_*` en GitHub y `.env.debug` (`09-despliegue.md`).
- [ ] Antes del 13-12: comprar el SSD y pasar la BD (hoy en la SD); clave age guardada fuera de la Pi; copias cada hora a Google Drive (`09-despliegue-backups.md`). Neon, descartado de momento (`decisiones.md`).
- [ ] Datos de la F1 a producción (`09-despliegue.md`) cuando estén SSD, backups y Cloudflare; elegir el email de la cuenta de la entidad.
- [ ] Keystore propio para la APK (hoy firma con la clave debug).
- [ ] Antes del lanzamiento: revisión legal profesional, Google Play (12 testers × 14 días), marca "Brackety" en OEPM.
- [ ] Móvil de pruebas: autorizar la depuración USB.

## 4. Antes de cada jornada en el pabellón
- [ ] Categorías reales cargadas y `DEMO_ACCOUNTS_ENABLED=false` con datos reales.
- [ ] Trofeo 20-12 en la Pi: Ajustes con comodines y «Podios y empates» con 3 terceros.
- [ ] Portátil con BitLocker; punto de acceso con clave larga solo para el staff, sin ahorro de energía (máx. 8 dispositivos). El portátil usa el punto de acceso del iPhone y lo comparte (`modulos/servidor-local.md`).
- [ ] Móviles del staff: Android con la APK instalada; los iPhone usan la web (sin offline completo).
- [ ] Tras la jornada: borrar `brackety-data*`, el `.brackety` y las descargas del portátil.
- [ ] Sin probar aún: punto de acceso desde `start-event.ps1`, aviso UAC del firewall, arranque en un portátil limpio; reglas "java" del firewall del portátil de Raul (mantener o borrar).

## 5. Técnico, más adelante
En `pendientes-tecnico.md`.

## 6. Reglamento Yoseikan (`reglamentos/yoseikan-2027.md`)
- [ ] Tiempo de la ronda de suelo (Raul consultando).
- [ ] Escala de cada prueba de Expresión Técnica (kata, derribos al muñeco, saco, arco).
- [ ] Puntos de asistencia por fase: 10 por ahora.
- [ ] Amonestaciones del tambo por modalidad, fase y categoría.
- [ ] Confirmar el orden de fases: F1 suelo, F2 armas, F3 expresión técnica, F4 derribos.

## 7. Por investigar
- Sambo: confirmar con su reglamento oficial qué cabe ya en `ScoringRules` (escalera de amonestaciones, victoria total, último en puntuar) y qué falta (inmovilizaciones con cronómetro). Las hojas imprimen «Sumisión» para cualquier acción de victoria.
- [ ] Otras plantillas de deporte (judo, karate, taekwondo, fútbol) al llegar a `puntuacion`.
- [ ] Doble eliminación y repesca al llegar a `torneo`.
- [ ] Registro de tratamientos y plantilla de registro de brechas (RGPD).
