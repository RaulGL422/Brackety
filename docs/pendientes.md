# Pendientes

Lo que espera a alguien, ordenado por quién tiene que actuar. Lo hecho se borra (queda en git y en `decisiones.md`).

## 1. Preguntas para Raul
### Antes de la Fase 2 (2027-01-24)
- [ ] Puntuación de la F2 (armas) y tiempo de la ronda de suelo (`reglamentos/yoseikan-2027.md`).
- [ ] Confirmar el orden de fases: F1 suelo, F2 armas, F3 expresión técnica, F4 derribos.
- [ ] Amonestaciones del tambo por modalidad, fase y categoría, y sus motivos (reglamento, cap. 3.1). Puntos por asistir: 10 por ahora.
- [ ] Reglas de Suelo, Derribos y Expresión técnica (escala de cada prueba: kata, derribos al muñeco, saco, arco).

### Producto
- [ ] Combate de desempate: usa la primera prueba de la categoría. ¿Elegir la prueba al lanzarlo?
- [ ] Documentos: ¿vale el reparto por tipo de ayudante cuando la persona tiene permisos propios? (`decisiones.md`, 2026-12-20).
- [ ] Correos: elegir de la lista (`modulos/notificaciones.md`) y si vale enviar resultados; llevan datos de menores (`06-legal-rgpd.md`).
- [ ] Grupo con sobrante: promedio por combate, puntos brutos o caso a caso.
- [ ] Equipos en torneos: plantilla, suplentes, entrenadores y si hay ranking de equipos (`modulos/prototipo-f1-equipos.md`).
- [ ] Deportes compartidos (`producto/plantillas-deporte.md`): ¿dueño la cuenta o el club? ¿galería pública o por enlace? ¿moderación previa o denuncias? ¿autor visible?
- [ ] Grappling: un combate reabierto por un punto olvidado no lo admite si el tiempo acabó. ¿Se permite sumar al corregir, como en tambo?
- [ ] Una persona va a una sola categoría por evento. ¿Gi y sin gi como dos eventos, o varias categorías por persona?
- [ ] Foto de perfil: ¿quién la ve? ¿y en menores? Nunca pública (`06-legal-rgpd.md`).
- [ ] Gestión del club (`producto/gestion-club.md`): ¿se amplía el alcance? Si se cobra o factura: forma jurídica, asesor y contratos.
- [ ] Pantalla de la grada: ¿saltar sola al combate nuevo del tapiz? Hoy, con botón.
- [ ] «Duplicar evento»: salía en la propuesta de eventos y no está hecho. ¿Sigue haciendo falta con el asistente?

- [ ] Liga con una fase bloqueada (`modulos/superadmin-eventos.md`): ¿se puede cerrar o entregar sus premios desde otra fase? Hoy sí (propuesta: dejarlo).
- [ ] Bloquear con un combate en curso: el reloj sigue corriendo y el tiempo se pierde. ¿Pararlo al bloquear? (propuesta: sí).

### Técnicas y diseño
- [ ] Reglas del backend sin cumplir (`producto/auditoria-codigo.md`, punto 8): ¿paginación solo en listados del superadmin?
- [ ] Diseño: ¿color de acento solo para navegación y enlaces? (`producto/diseno-revision.md`).
- [ ] Organizadores sin CIF español (NIF, NIE, extranjeros): ¿se admiten?
- [ ] Registro con el email de una cuenta borrada hace más de 30 días y sin purgar: el aviso ofrece cancelar el borrado y ya no se puede. ¿Callar o mensaje distinto?
- [ ] ¿Textos de error también en el servidor, o solo la app traduce por `code`?
- [ ] Aviso "tu email ha cambiado": sin canal de soporte no hay recuperación si lo cambió un atacante.
- [ ] Exportación de datos sin el `sub` de Google: confirmarlo en la revisión legal.
- [ ] Endpoints E1-E3 y CSP completa: `producto/auditoria-endpoints.md` y `auditoria-seguridad.md`.

## 2. Pruebas a mano (Raul)
En producción (v0.13.0), salvo lo marcado «en debug». Solo lo que el Trofeo no usó:
- [ ] Liga y fases, antes de la F2: asistente, preparar la fase, reinscripción, puntos por asistir, «¿Sigue la liga?», cerrar y reabrir, premios de la liga (`producto/asistente-eventos.md`).
- [ ] Trofeo, sin publicar (en debug): con un combate en curso, cambiar los puntos de su prueba y ver que él sigue igual y el siguiente ya no; crear varios grupos, enviar uno a un tapiz elegido y el resto a la vez en automático (`producto/feedback-trofeo.md`).
- [ ] Ajustes rediseñados: deportes propios, divisiones por sexo, peso o estatura, documentos por tipo de ayudante, ficha del deportista (`producto/ajustes-rediseno.md`).
- [ ] Descargas: cada una del panel y de la Liga abre ya preparada, se recuerda y «Restablecer»; «Para publicar» y un ayudante con y sin «Descargar datos personales» (`producto/exportaciones-descargas.md`).
- [ ] Importar un CSV guardado desde Excel (con y sin «CSV UTF-8») y otro con un error, para ver la línea.
- [ ] `auth` completo: registro, bloqueo, verificación, recuperación, Google, perfiles, cambio de email, borrado y restaurar, exportación (`modulos/auth.md`).
- [ ] Eventos desde el superadmin (sin publicar): bloquear uno con el panel del club y un marcador abiertos, desbloquearlo, corregir su nombre, borrarlo y recuperarlo; ver los correos (`modulos/superadmin-eventos.md`).
- [ ] Reportes (sin publicar): «Avisar de un problema» con una cuenta y con un acceso por QR, ver llegar el correo y cerrarlo en el superadmin (`modulos/superadmin-reportes.md`).
- [ ] `legal-paginas`: páginas, casilla del registro, pie y ajustes.
- [ ] Offline: revisión del club (Aplicar o Descartar) con un combate en revisión y rescate por CSV.
- [ ] Pabellón: .zip del evento, importar resultados en la Pi y permisos de «Personal» en el paquete.
- [ ] iPhone (Safari): subir el PDF del reglamento; QR desde la cámara y desde una web lectora; campana en silencio.
- [ ] APK: reglamento desde el tapiz (buscar, índice, descargar, volver a la misma página).
- [ ] Invitar a un email real con Resend; correo del día siguiente si no se finaliza la fase.

## 3. Raul fuera del código (cuentas y servicios)
- [ ] Confirmar en la Pi: BD en el SSD o aún en la SD, copias a Google Drive funcionando y clave age guardada fuera (`09-despliegue-backups.md`). Tocaba antes del 13-12 y no consta hecho.
- [ ] Debug en la Pi: quitar `ACCESS_TTL=1m` de `deploy/.env.debug` (copia en `.env.debug.bak-gr2`) y `./deploy.sh debug`.
- [ ] Clave SSH de la Pi: se olvidó la frase de paso; crear una nueva.
- [ ] Cloudflare: regla de límite de `/api/v1/auth/` (`09-despliegue.md`, paso 8).
- [ ] Resend: API key y remitente verificado en `rgal.dev`.
- [ ] Reportes: `ADMIN_API_BASE_URL` en el `.env` de la Pi; sin ella el correo llega sin enlace al panel.
- [ ] Google Cloud: OAuth client IDs (web y Android, SHA-1 de debug y release) en `GOOGLE_CLIENT_ID`.
- [ ] Android: keystore propio (hoy firma con la clave debug) y canal para descargar el APK; entonces la actualización obligatoria enlaza a él (`01-arquitectura.md`).
- [ ] Antes del lanzamiento: revisión legal profesional, Google Play (12 testers × 14 días), marca "Brackety" en OEPM.

## 4. Antes de cada jornada
- [ ] Categorías reales cargadas y `DEMO_ACCOUNTS_ENABLED=false` con datos reales.
- [ ] Móviles del staff: Android con la APK de la última versión; los iPhone usan la web (sin offline completo).

Solo si se juega con el portátil del pabellón (`modulos/servidor-local.md`):
- [ ] BitLocker; punto de acceso con clave larga solo para el staff, sin ahorro de energía (máx. 8 dispositivos).
- [ ] Tras la jornada: borrar `brackety-data*`, el `.brackety` y las descargas.
- [ ] Sin probar: punto de acceso desde `start-event.ps1`, aviso UAC del firewall y arranque en un portátil limpio.

## 5. Más adelante
- Permisos «Marcar pagado» (`modulos/inscripciones.md`) y «Gestionar permisos de otros» (`modulos/ayudantes-permisos.md`).
- «Todas las edades» se guarda en español: en inglés se ve así.
- Comprobación «jornada 2: sin reinscribir» de la franja de comenzar (`producto/montar-evento.md`).
- Técnico y por investigar: `pendientes-tecnico.md`. Ajustes y premios: `pendientes-ajustes.md`.
