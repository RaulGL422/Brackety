# Exportaciones: cada descarga, a medida

Pedido de Raul (2026-12-02), antes del 20-12: toda descarga de CSV o PDF de la app pasa por «Exportar a medida», ajustable en cada descarga. Módulo independiente (`features/exports` en la app, `ranking/` en el servidor) que usan los demás. Base: `exportaciones.md`.

## Decisiones (Raul, 2026-12-02)
- Pulsar una descarga abre la pantalla ya preparada con esa descarga (hoja, columnas, orden, separar por, formato). «Descargar» saca el archivo tal cual o tras ajustarlo.
- Lo ajustado se recuerda por evento y descarga. Es de cada persona: un ayudante no cambia la descarga del club.
- Vista previa mejor: se parece al archivo que saldrá.

## Qué descargas
| Dónde | Descarga | Preajuste |
|---|---|---|
| Panel, menú Descargas | Clasificación (CSV) | `standings` |
| Panel | Inscritos (CSV) | `participants` |
| Panel | Combates (CSV) | `matches` |
| Panel | Línea de tiempo (CSV) | `timeline` |
| Liga | Clasificación de la liga (CSV) | `league` |
| Liga | Por categoría (.zip) | `league-by-category` |
| Liga | Por categoría (PDF) | `league-pdf` |

Siguen directas (no son tablas): exportación completa (.zip con el paquete), reglamento (PDF subido), plantilla de importación y CSV de pendientes sin conexión.

## Servidor
- Preajustes de serie en código: cada uno es un `ExportRequest` con las columnas de serie de su hoja. En una competición no hay los de liga.
- `GET .../exports/presets/{key}`: lo guardado por la persona en el evento, o el de serie; dice cuál (`saved`).
- `PUT .../exports/presets/{key}`: guarda el ajuste (se valida como una exportación). `DELETE`: vuelve al de serie.
- Tabla `export_preset` (evento, cuenta, clave, configuración JSON, fecha); se borra con el evento o la cuenta.
- Vista previa: nombre del archivo, título, cabecera y pie del PDF, apaisado, y las tablas ya separadas (nombre, cabeceras, primeras filas y total de cada una).

## App
- `openExport(context, eventId, preset)`: la única entrada; el panel y la Liga la usan en vez de descargar directo.
- La pantalla carga el preajuste; al descargar, guarda lo ajustado. «Restablecer» vuelve al de serie.
- Vista previa: PDF como hoja de papel (A4, vertical o apaisada, con título, cabecera, tabla y pie; una página por valor separado). CSV y Excel como hoja de cálculo (letras de columna, números de fila; una pestaña por hoja o por archivo del .zip). Arriba, el nombre exacto del archivo y cuántas filas.

## Pasos
1. Servidor: preajustes, guardado y vista previa nueva.
2. App: entrada única, preajuste cargado y recordado, panel y Liga por ahí.
3. App: vista previa nueva.

## Estado
Pasos 1-3 hechos (rama `feat/exportaciones-descargas`); en pruebas: Raul prueba cada descarga del panel y de la Liga, ajustar, descargar, volver a abrir y «Restablecer».
