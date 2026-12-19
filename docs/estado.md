# Estado del proyecto

Última actualización: 2026-12-15. Única fuente de "qué está hecho". El detalle de cada cosa vive en su doc; aquí solo el estado.

- **Momento**: Fase 1 de la liga jugada el 2026-11-14 con éxito. Pausa para organizarse y limpiar (`producto/roadmap.md`).
- **Próximos hitos**: competición el 2026-12-20 y Fase 2 el 2027-01-24.
- **Producción**: v0.9.0 en la Pi (`brackety.rgal.dev`, desplegada el 2026-12-02, #232); v0.10.0 etiquetada (#244), pendiente de desplegar. Todo lo de abajo está fusionado en `development` salvo que diga otra cosa.

Estados: **pendiente** · **en curso** · **en pruebas** (hecho; falta la prueba a mano de Raul, lista en `pendientes.md`) · **cerrado**.

## Ahora
- Calidad (`producto/plan-limpieza.md`): L0 completa (2026-11-20): métricas en el CI (#137), ArchUnit (#138), lints estrictos (#139), casos de reglas compartidos (#142) y comprobación de oro (#143, #149). Destapó el orden de nombres con acento en Linux (#144). L1 hecha (#194). L2 y L3 hechas (#207). Siguiente: L4.
- Grappling FELODA (`producto/grappling.md`): G1-G5 fusionadas (#151, #153-#159); release v0.8.0 (#160).
- Acceso por QR para ayudantes y encargados sin cuenta (`modulos/ayudantes-permisos.md`): fusionado (#162), release v0.8.1.
- Tras el grappling del 2026-11-21: superioridad en Ajustes (#165). Arreglos GR-1 a GR-12 para el 20-12 (`producto/feedback-grappling.md`): GR-3 (#169), GR-11 (#170), GR-10 (#171) y GR-2 (#172, #173) hechos; GR-5 (#174, #175), GR-4 (grupos por tapiz), GR-1 (marcador del encargado), GR-8 sesiones (#179), matriz de permisos (#180), día completo de torneo (#181), concurrencia (#182, #183), ataques (#184, #187), migración, liga de dos fases y equipos (#190): GR-8 completo; repaso de diseño de GR-2, GR-4 y GR-5 (#193); resto pendiente. GR-7 y GR-12, pantalla a pantalla con Raul.
- GR-1 marcador del encargado rediseñado (escritorio, tablet y móvil; porqué de cada punto; grappling v2), #249.
- Marcador: advertencias y descalificación con el tiempo acabado (`decisiones.md`, 2026-12-18), #309.
- Exportaciones a medida (`producto/exportaciones.md`): paso 1 (#186, #188) y servidor y pantalla (#191), permiso de datos personales y «Para publicar» (#195) y auditoría de descargas (#196) en pruebas.
- Trofeo de Navidad del 20-12 (`producto/competicion-2026-12-20.md`), rama `feat/pruebas` (#220): pasos 1 (porqué del punto, bloqueos, decisión del encargado, sin reloj), 2 (pruebas por categoría) 3 (el tapiz pasa de prueba), 4 (clasificación del grupo), 5 (marcador), 6 (escenario y día completo) y 7 (pantalla de pruebas) hechos; falta la prueba a mano de Raul.
- Prioridad hasta el 20-12 (`producto/competicion-2026-12-20.md`): P0-2 y P1-12 hechos (#225); TN-1 (tipo del evento, sin «Fase» en competiciones, #226); TN-6 (marcador: acción abajo a la izquierda, Deshacer a la derecha, tocar el reloj para ajustarlo, confirmar Finalizar, #228); TN-3 (encargado: «Abrir el evento» y pestañas Mi tapiz/Combates/Clasificación/Reglamento o Más), #229); TN-4 (Combates: recomendado arriba y la cola en orden con la prueba de cada combate), #230); TN-7 (crear grupos: por estatura, lo hecho plegado arriba, el grupo abajo, aviso con «Deshacer», #231); TN-1 repaso de pantallas y descargas (#235); TN-2 (panel del club, opción B, #236); mesa de medallas (permiso `PODIUMS` y pantalla «Podios», #239); ensayo local del Trofeo y sus 8 arreglos (`fix/ensayo-trofeo`); cada descarga, a medida (`producto/exportaciones-descargas.md`, #237); rediseño de la pantalla del encargado (Combates y Clasificación, panel lateral en escritorio, #247); crear grupos del ayudante rehecho y comodines como opción avanzada (#248).
- Montar el evento: hecho (`producto/montar-evento.md`, #246).
- Panel del club, rediseño (`producto/panel-club-rediseno.md` y `-2.md`): hecho (#250, #252); Inscripciones e importar CSV sin IA (#253); tarjeta de tapiz de Directo (Ahora, Después, Todo el tapiz, #261).
- «Árbitro» pasa a «Encargado» en app, código y BD (`decisiones.md`): hecho (#251).
- Permisos al crear el QR de ayudante y `ayudante2` (solo podios) en el Trofeo: en pruebas (#254).
- Simulación del Trofeo ampliada (caos, todos los desempates en grupos de 3/4/5, opciones del escenario guardadas): #262.
- «Premios entregados» en Podios (compartido, deshacer, sin red): Podios, Directo y resultado bloqueado al entregar: en pruebas (#263).
- Aviso de empate por decidir (ventana al acabar el grupo, aviso fijo en Combates, contador en Clasificación y Directo): en pruebas (`feat/tie-alert`).
- Asistente: deporte opcional, clases de peso/estatura, botones al final del paso y «Más opciones»: en PR (`feat/asistente-ux`).
- Cambio de prueba bien visible (aviso en el marcador, prueba de cada categoría en Mi tapiz): en pruebas (#316).
- Plantillas de evento en producción y cuenta de soporte por script (`09-despliegue.md`): servidor, script y pantallas del superadmin hechos (#288).
- Directo: medallas solo en torneos y con scroll, «Combates repartidos» arriba, 5 últimos resultados y «Ver más» (#294). Superadmin: «Finalizar a la fuerza» (`modulos/superadmin-reportes.md`, #295).
- Rediseño de la pantalla de la liga, premios configurables y ajustes de fase/torneo/liga: propuesta en otra sesión (`feat/liga`).
- Pantalla de la liga y premios (`producto/premios.md`): decidido, en curso (`feat/liga`, #296; `feat/premios`).
- Clasificación del encargado: los grupos acabados se despliegan con su tabla y los desempates decididos marcados: en PR (`feat/staff-done-standings`).
- Pantalla de la liga y premios (`producto/premios.md`): decidido, en curso (`feat/liga`, #296). Ajuste «Premios» (B): propuesta de lo que faltaba en el canvas, esperando a Raul (`feat/premios`).
- Pantalla de la liga y premios (`producto/premios.md`): bloque A hecho (`feat/liga`, #296); `feat/premios` en curso.
- Rediseño de Ajustes, sesión 2 (categorías: pantalla, divisiones anidadas, falta el peso): en PR hacia `feat/ajustes-rediseno` (`feat/ajustes-categorias`).
- Rediseño de Ajustes, sesión 3 (`producto/ajustes-rediseno.md`): en PR hacia `feat/ajustes-rediseno` (`feat/ajustes-evento`), parcial.
- Esperando a Raul: puntuación de la F2 y las preguntas de `pendientes.md`.

## Módulos
| Módulo | Estado | Nota |
|---|---|---|
| `infra-deploy` | cerrado (2026-10-30) | |
| `entornos` | en curso | Producción y debug en la Pi |
| `auth` | en pruebas | Tareas 1-9 de 9; registro, contraseña y QR rediseñados; Mi cuenta y Ajustes de la app, por páginas (#219) |
| `perfiles-menores` | pendiente | |
| `legal-paginas` | en pruebas | Pasos 1-2, puerta legal (#198) y nueva aceptación si cambia un texto (#199), páginas rediseñadas |
| `eventos` | pendiente | Adelantado: comenzar, finalizar y reabrir la fase (#129); rediseño en `producto/eventos-ux.md` |
| `inscripciones` | pendiente | Adelantado por el prototipo y la importación |
| `ayudantes-permisos` | pendiente | Adelantado: invitaciones (#122), permisos por persona (#130, #131, #133, #192) y tipos de ayudante (#284) |
| `puntuacion` | pendiente | Tambo y grappling como plantillas de datos (paso 1); plan en `producto/plantillas-deporte.md` |
| `liga` | pendiente | |
| `liga-fases` | en pruebas | Fases, reinscripción, puntos por asistir, podios; Mis eventos por estado; pantalla, ajustes y premios de la liga (#296) |
| `torneo` | pendiente | Lo pide la competición del 20-12 |
| `marcador-tapiz` | pendiente | Adelantado por el prototipo |
| `tiempo-real` | en pruebas | Avisos por WebSocket con sondeo de respaldo |
| `offline` | pendiente | Adelanto de la F1 (marcador, web del pabellón) en pruebas |
| `ranking` | pendiente | Adelantado: global opcional (#123), CSV y PDF por categoría, nombres de archivo (#132) |
| `notificaciones` | pendiente | Propuesta de correos a Raul |
| `superadmin-reportes` | en curso | Operaciones de evento, métricas y usuarios; faltan reportes |

## Fuera de los módulos
| Qué | Doc | Estado |
|---|---|---|
| Sistema de diseño (tokens, página Diseño) | `07-diseno.md` | cerrado (2026-10-30) |
| Diseño neutro multideporte | `07-diseno.md` | en pruebas: pantallas de la F1; el resto, en `producto/diseno-revision.md` |
| Prototipo F1 (grupos, tablero, marcador, panel del club) | `modulos/prototipo-f1.md` | en pruebas; usado en la F1 |
| Prototipo F1: equipos y comodines | `modulos/prototipo-f1-equipos.md` | en pruebas |
| Importación masiva de alumnos | `modulos/importacion-alumnos.md` | en pruebas; falta el DPA |
| Servidor del pabellón y paquete del evento | `modulos/servidor-local.md` | en curso: pasos 1-3 de 4; falta el ensayo con varios dispositivos |
| Arreglos tras la F1 (F1-1 a F1-7, F2-1, F2-2, F2-4) | `producto/feedback-f1.md` | en pruebas; F2-3 pasa a exportaciones |
| Modelo de datos | `producto/modelo-datos.md` | M1 y M2a-c hechos; falta M2d; M3-M6 en la etapa 3 |
| CI por componentes | `producto/calidad.md` | cerrado (#124) |
| Auditoría y plan de limpieza | `producto/auditoria-codigo.md` | L0 en curso |
| Seguridad, rendimiento, BD y endpoints | `producto/auditoria-seguridad.md` | en curso (`chore/hardening`) |
| Tests QA: inyección en descargas, fuzzing de la API, sincronización offline | `04-testing.md` | en pruebas (`chore/tests-qa`) |
| M3: individual = entrada de 1 | `producto/m3-entradas.md` | diseño; migración tras el 20-12 |
| Copias cada hora a Google Drive (rclone) | `09-despliegue-backups.md` | en pruebas: falta configurarlo en la Pi |
| Servidor: banner y estado al arrancar | `09-despliegue.md` | en pruebas (#128) |
| Debug: compilación numerada y `CHANGELOG.md` | `09-despliegue.md` | en pruebas (#197) |
| Actualización obligatoria (web y admin) | `01-arquitectura.md` | en pruebas (#200, recarga sin caché #256) |
| Pantalla «Cambios» de debug con buscador | `modulos/entornos.md` | en pruebas (#201) |
| Cuentas de soporte y Conexión solo para ellas | `modulos/superadmin-reportes.md` | en pruebas (#203) |
| Fuera `maxGroupsPerMat` | `producto/calidad.md` | cerrado (#134) |
| Plugins `playwright` y `frontend-design` | `08-ejecucion-local.md` | cerrado (#54) |
| Plantillas de deporte y arbitraje | `producto/plantillas-deporte.md` | paso 1 hecho (deportes como plantillas en BD); sin editor; preguntas en `pendientes.md` |
| Grappling FELODA (G1-G5) | `producto/grappling.md` | G1-G4 fusionadas (#151, #153-#158); G5 hecha |
| Trofeo: grupo creado, tapiz del club, pantalla completa, Clasificación | `producto/competicion-2026-12-20.md` | en pruebas (#274) |
| Pruebas: descanso, advertencias y reglamento propios | `producto/competicion-2026-12-20.md` | en pruebas (#270) |
| Página 404 | — | en pruebas (#273) |
| Asistente de eventos, liga por fases (plan, entre fases, cerrar), borradores | `producto/asistente-eventos.md` | en pruebas (#276) |
| Preparar fase: encargado de cada tapiz | `producto/asistente-eventos.md` | en PR (#278) |
| Visor del reglamento dentro de la app | `modulos/marcador-tapiz.md` | en PR (#282) |
| Advertencias y notas fuera de combate | `producto/competicion-2026-12-20.md` | en PR (#315) |
| Ficha del grupo: clasificación y advertencias en Resultados, Directo y encargado | `producto/competicion-2026-12-20.md` | en PR (`feat/group-sheet`) |
| Quién gana: puntos junto a cada nombre y «Gana» (tablero, cola, ficha, historial, descargas) | `modulos/marcador-tapiz.md` | en PR (`fix/match-winner`) |
| Últimos resultados con quién gana, cómo acabó y filtro por tapiz | `producto/ajustes-rediseno.md` | hecho (#320) |
| Rediseño de Ajustes y panel del club (4 sesiones) | `producto/ajustes-rediseno.md` | en curso: sesiones 1 (#321), 2 (#323), 3 (#322, #326) y 4 (#324) en `feat/ajustes-rediseno` |
