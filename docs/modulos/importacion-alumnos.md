# Módulo · importación masiva de alumnos (prototipo)

Pedido por Raul el 2026-11-02 para inscribir muchos alumnos a la vez en pruebas in situ. Amplía las inscripciones del prototipo (`prototipo-f1.md`); una inscripción importada es igual que una hecha a mano.

## Objetivo
El club rellena la plantilla CSV, la app la lee en el dispositivo (sin IA); el club revisa, corrige y confirma; se inscriben todos de una vez. Pasos: Plantilla → Subir → Revisar.

## Reglas
### Subir
- Botón "Importar alumnos" en Inscripciones: siempre, para quien inscribe.
- Un archivo CSV (o TXT) con la cabecera de la plantilla. `;` o `,`, con o sin BOM, UTF-8 o Latin-1 (Excel), comillas RFC 4180.
- Lectura en la app: la cabecera distinta, una fila con columnas de más, un sexo, estatura o peso ilegibles son errores con su línea; no se envía nada hasta corregir el archivo. Una fecha que no es un día real llega tal cual al servidor, que la marca.
- Formato pedido (con plantilla CSV descargable): una fila por alumno con nombre, apellidos, fecha de nacimiento (dd/mm/aaaa), sexo, estatura en cm (opcional), peso en kg (opcional), categoría (opcional). Sexo: Mujer/M/F u Hombre/H.
- Consentimiento obligatorio antes de enviar (texto versionado, ver Legal). Cubre el "el tutor está de acuerdo" de cada menor de la lista.

### Revisar (nada se guarda aún)
- Una fila por alumno: correcta (con su categoría), error (qué falla, en concreto) o aviso.
- Errores: falta un dato obligatorio (también el sexo), fecha inválida o futura, estatura fuera de 50-250 cm, peso fuera de 10-250 kg o con más de un decimal, sin categoría para su edad, repetido en la lista, ya inscrito (mismo nombre, apellidos y nacimiento).
- Categoría escrita que no cuadra con la edad: error con dos botones, "Usar la indicada" o "Usar la de su edad"; al elegir deja de ser error.
- El club edita cualquier fila (mismo formulario que "Añadir"), la quita o añade otra. Cada cambio se revalida.
- "Inscribir N alumnos" solo sin errores.

### Inscribir
- Todo o nada (decidido por Raul): el servidor revalida la lista entera; si una fila falla, no se guarda ninguna y vuelve a la revisión con las filas marcadas.
- Límite: 200 alumnos por importación.

### Categoría elegida
- Hoy la categoría sale de la edad el día del evento. Nuevo: una inscripción puede llevar una categoría elegida; si la lleva, manda esa.
- Un único punto del código resuelve la categoría de un alumno (grupos, equipos, puntuaciones, listas).
- El formulario de inscripción tiene el mismo selector ("Automática por edad" por defecto).
- Con grupos o equipos no cambia (como la fecha de nacimiento).

## Legal
- Sin encargados de tratamiento nuevos: el CSV no sale del dispositivo hasta revisar (Raul, 2026-12-09: fuera la lectura con IA y Anthropic).
- Texto del consentimiento (v2): "Confirmo que todos los alumnos de esta lista, y sus tutores si son menores, han aceptado inscribirse en este evento sin excepción." (v1 mencionaba la IA.)

## Datos
- `participant` + `category_id` (nullable, FK a `event_category`): categoría elegida.
- `participant_import` (evento, cuenta, nº de alumnos, versión del consentimiento, hora). Sin nombres ni archivos.

## API
- `POST /events/{id}/participants/import` (club, JSON: filas + `consentVersion`) → 201 con el número inscrito, o 422 con los errores por fila.
- `POST /events/{id}/participants/import/check` (club, JSON: filas) → valida las filas leídas del CSV y tras cada cambio.
- Errores: 400 sin el consentimiento actual o con más de 200 filas.

## Pantallas
- Inscripciones: botón "Importar alumnos".
- Plantilla: descargarla y cómo rellenarla.
- Subir: elegir el CSV; errores por línea; consentimiento; "Revisar N alumnos".
- Revisar: revisión (lista en móvil, tabla en escritorio): estado por fila, editar, quitar, añadir, elegir categoría; "Inscribir N alumnos".
- Responsive, textos i18n.

## Offline
No aplica: revisar e inscribir necesitan conexión.

## Tests
- Back: validación de filas (cada error), categoría que no cuadra y elección, duplicados en lista y con inscritos, todo o nada, consentimiento obligatorio, solo club, límite de filas, categoría elegida en grupos y puntuaciones.
- Front: lector CSV (`import_csv_test.dart`); subir, errores por línea, revisar y editar, inscribir, en 3 tamaños.

## Estado
Diseñado 2026-11-02. Paso 1 (back) hecho 2026-11-02: `ParticipantImportControllerTest`, `ListReadingTest`; lectura real probada en local con una foto ficticia (Sonnet: ~0,013 $ y ~9 s por foto). Paso 2 (front) hecho 2026-11-02: `importing/ui/import_screen.dart` (ruta `/events/{id}/club/import`), selector de archivos propio en `core/upload` (web), selector de categoría en el formulario; widget tests en 3 tamaños; probado por Claude en Chrome sin interfaz con la foto ficticia y texto pegado (escritorio y móvil). La prueba destapó que Claude juntaba alumnos repetidos: el prompt ahora pide conservar cada aparición. Paso 3 (despliegue) hecho 2026-11-02: la imagen de la api trae Claude Code nativo (sin Node, versión fijada, sin autoactualización); `ANTHROPIC_API_KEY` en el compose; pasos en `09-despliegue.md`. Clave creada por Raul y puesta en la Pi (2026-11-10, v0.3.1): el botón aparece. Falta: confirmar el DPA y una lectura real en la Pi con una lista ficticia.
Sin IA (2026-12-09, `feat/inscripciones`): lector CSV en la app, fuera `ClaudeListReader`, `/read`, `/available`, `ANTHROPIC_API_KEY` y Claude Code de la imagen.
