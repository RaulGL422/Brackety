---
paths: ["app/**", "admin/**", "packages/**"]
---
# Reglas front (Flutter 3.47.x / Dart 3.13, Android + web)

## Estructura
- `app/lib/features/<feature>/` y `admin/lib/features/<feature>/` con `data/` (repositorio, DTO), `state/` (providers) y `ui/` (pantallas y widgets).
- Sin ciclos entre features (el CI falla con uno, `tools/code_metrics.py`). Capas de la app, de abajo arriba: `legal`, `appearance` → `auth` → `match`, `events` (datos del evento) → `offline` → `scoreboard`, `phase`, `league`… → `mat`, `club` (panel), `home`. Lo que usan dos features baja a la de debajo; si la de abajo necesita algo de la de arriba, expone un provider y `main.dart` registra el de arriba (`offlineRegistrations`).
- `app/lib/core/` y `admin/lib/core/`: solo lo propio de cada app (router, arranque).
- `packages/brackety_core/`: todo lo que usan las dos apps (config de API, red, layout responsive, tema, i18n común, pantalla Conexión). Antes de crear algo en una app, buscar aquí; si lo necesitan ambas, va aquí. Exporta solo por `lib/brackety_core.dart`.

## Convenciones
- Estado: Riverpod. Navegación: go_router. HTTP: dio. Persistencia local/offline: drift (SQLite; en web, IndexedDB/WASM). Versiones exactas se fijan al crear el proyecto, no de memoria.
- Widgets pequeños y `const` siempre que se pueda; evitar árboles anidados de más de ~4 niveles: extraer widget.
- Nada de lógica de negocio en widgets: va en providers/repositorios.
- Cero strings fijos: todo por i18n (`es`, `en`). Fechas y números con `intl`.
- Listas largas con `ListView.builder`. Imágenes con tamaño y caché. Evitar rebuilds amplios (`select` en Riverpod).
- Peso del bundle web: sin paquetes que no se usen; revisar tamaño en cada release.
- Lints estrictos compartidos en `packages/brackety_core/lib/analysis_options.yaml` (app y admin lo incluyen): reglas nuevas ahí, nunca en una sola app. Un `// ignore:` siempre con el motivo.

## Rendimiento (motivo de elegir esto sobre la experiencia previa)
- Medir antes de optimizar, pero prohibido: setState global, providers que reconstruyen pantallas enteras, listas sin builder.
- Pantallas de marcador y tapiz: tamaño táctil grande, cero animaciones pesadas, funcionar sin red.

## Responsive
Toda pantalla funciona en móvil, tablet y escritorio con las clases de ventana de `docs/07-diseno.md` (`WindowSize`, `AdaptiveScaffold` y `adaptiveShellRouter` de `brackety_core`). Decidir por ancho, nunca por `Platform`/`kIsWeb`.

## Backend
La URL de la API llega solo por `API_BASE_URL` (`--dart-define-from-file=env/<destino>.json`); nunca URLs fijas en código. Ver `docs/08-ejecucion-local.md`.

## Accesibilidad, organización y seguridad del diseño (reglas duras)
- Detalle y lista completa: `docs/07-diseno.md`, «Reglas duras». Una pantalla que no las cumple no se fusiona.
- Propuestas: `.claude/rules/design-proposals.md`.
- **Skill `frontend-design` obligatoria al empezar** a diseñar o cambiar una pantalla (antes de escribir el widget), no solo al final. Después, capturas con Playwright de las pantallas tocadas (solo esas) en 360×800, 800×1280 y 1440×900 con `tools/ui_check.cjs` antes de pedir revisión (`docs/producto/calidad.md`).
- Cada pantalla tocada pasa en su widget test las guías de Flutter (`androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`) y se prueba con texto al 200 % sin desbordes, en los 3 tamaños.
- Se pueden crear pantallas nuevas o dividir una si así se ordena mejor la información: mejor dos pantallas claras que una saturada.
- Arrastrar siempre con alternativa de un toque (botón «Mover a…»): WCAG 2.5.7.

## Tests
Widget tests por pantalla crítica y unit tests de lógica; golden tests solo si el diseño está cerrado.
