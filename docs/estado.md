# Estado del proyecto

Última actualización: 2026-12-29. Única fuente de "qué está hecho". El detalle de cada cosa vive en su doc; aquí solo el estado.

- **Momento**: Trofeo de Navidad jugado el 2026-12-20 con la v0.13.0. Se corrigen sus dos fallos (`producto/feedback-trofeo.md`).
- **Próximo hito**: Fase 2 de la liga el 2027-01-24 (`producto/roadmap.md`).
- **Producción**: v0.13.0 en la Pi (`brackety.rgal.dev`, #336). En `development`, sin publicar, solo infraestructura (#339-#345).

Estados: **pendiente** · **en curso** · **en pruebas** (hecho; falta la prueba a mano de Raul, lista en `pendientes.md`) · **cerrado**.

## Ahora
| Qué | Doc | Estado |
|---|---|---|
| TR-1: editar pruebas y reglas con la competición en marcha | `producto/feedback-trofeo.md` | en pruebas |
| TR-2: grupos sin tapiz hasta enviarlos | `producto/feedback-trofeo.md` | en pruebas |
| Plantilla de la Fase 2 (armas) | `reglamentos/yoseikan-2027.md` | espera las reglas de Raul |

## Módulos
| Módulo | Estado | Nota |
|---|---|---|
| `infra-deploy` | cerrado (2026-10-30) | |
| `entornos` | cerrado (2026-12-28) | Producción y debug en la Pi |
| `auth` | en pruebas | Tareas 1-9 de 9; Mi cuenta y Ajustes de la app (#219) |
| `perfiles-menores` | pendiente | |
| `legal-paginas` | en pruebas | Puerta legal (#198), nueva aceptación si cambia un texto (#199) |
| `eventos` | en curso | Asistente (#276), comenzar y finalizar (#129), Ajustes (#319); falta duplicar, ceder y borrar |
| `inscripciones` | en curso | A mano, CSV (#253) y pagado; falta que se inscriba el alumno |
| `ayudantes-permisos` | en curso | Invitaciones, QR y tipos de ayudante (#284); falta delegar permisos |
| `puntuacion` | en curso | Reglas por prueba y deportes propios (#321); faltan F2 y F3 de la liga |
| `liga` | pendiente | |
| `liga-fases` | en pruebas | Fases, puntos por asistir, pantalla y premios (#296) |
| `torneo` | en curso | Por grupos, jugado el 20-12; falta la eliminatoria |
| `marcador-tapiz` | en curso | Usado en la F1, el grappling y el Trofeo |
| `tiempo-real` | cerrado (2026-12-20) | WebSocket con sondeo de respaldo |
| `offline` | en pruebas | Marcador, grupos y podios sin red |
| `ranking` | en curso | Por evento y liga; falta temporada, club y visibilidad |
| `notificaciones` | pendiente | Propuesta de correos a Raul |
| `superadmin-reportes` | en curso | Operaciones, métricas, plantillas (#288) y usuarios; reportes (#347) y bloquear, corregir y borrar eventos (#350) en pruebas |

## Eventos jugados
| Evento | Fecha | Qué salió de él |
|---|---|---|
| Fase 1 de la liga | 2026-11-14 | `producto/feedback-f1.md`, hecho |
| Grappling FELODA | 2026-11-21 | `historico/feedback-grappling.md`, hecho |
| Trofeo de Navidad | 2026-12-20 | `producto/feedback-trofeo.md`, en curso |

## Fuera de los módulos
| Qué | Doc | Estado |
|---|---|---|
| Sistema de diseño | `07-diseno.md` | cerrado (2026-10-30) |
| Trofeo de Navidad: pruebas, podios, empates, advertencias fuera de combate | `producto/competicion-2026-12-20.md` | cerrado (2026-12-20) |
| Montar y comenzar el evento | `producto/montar-evento.md` | cerrado (#246); restos en `pendientes.md` |
| Panel del club | `producto/panel-club-rediseno.md` y `-2.md` | cerrado (#250, #252, #253, #261) |
| Asistente de eventos y liga | `producto/asistente-eventos.md` | en pruebas (#276, #278, #280) |
| Ajustes rediseñados | `producto/ajustes-rediseno.md` | hecho (#319, #329-#335); restos en `pendientes-ajustes.md` |
| Premios y pantalla de la liga | `producto/premios.md` | A hecho (#296); B en parte (#300, #330) |
| Exportar a medida | `producto/exportaciones.md` y `exportaciones-descargas.md` | en pruebas (#191, #195, #196, #237) |
| Visor del reglamento en la app | `modulos/marcador-tapiz.md` | en pruebas (#282) |
| Grappling FELODA | `producto/grappling.md` | cerrado (#151-#160, #249) |
| Equipos y comodines | `modulos/prototipo-f1-equipos.md` | en pruebas |
| Importación de alumnos | `modulos/importacion-alumnos.md` | en pruebas; sin IA desde #253 |
| Servidor del pabellón y paquete | `modulos/servidor-local.md` | en curso: 3 de 4; falta el ensayo con varios dispositivos |
| Plantillas de deporte | `producto/plantillas-deporte.md` | paso 1 y «Crear deporte» (#321); sin catálogo compartido |
| Modelo de datos | `producto/modelo-datos.md` | M1 y M2a-c hechos; falta M2d; M3-M6 en la etapa 3 |
| M3: individual = entrada de 1 | `producto/m3-entradas.md` | diseño; sin empezar |
| Plan de limpieza | `producto/plan-limpieza.md` | L0-L3 hechas; siguiente L4, tras el 24-01 |
| Seguridad, rendimiento y endpoints | `producto/auditoria-seguridad.md` | hecho (#207); restos en `pendientes-tecnico.md` |
| Batería del servidor y tests QA | `04-testing.md` | cerrado (GR-8, #243, #262) |
| Revisión de diseño | `producto/diseno-revision.md` | en curso: qué queda, en su Estado |
| Copias cada hora a Google Drive | `09-despliegue-backups.md` | hecho; falta confirmarlo en la Pi (`pendientes.md`) |
| Debug: versión numerada y «Cambios» | `modulos/entornos.md` | cerrado (#197, #201) |
| Actualización obligatoria (web y admin) | `01-arquitectura.md` | en pruebas (#200, #256); Android, sin canal |
| Cuentas de soporte | `modulos/superadmin-reportes.md` | en pruebas (#203, #288) |
