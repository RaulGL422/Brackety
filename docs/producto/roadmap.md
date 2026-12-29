# Hoja de ruta

Actualizada el 2026-12-29. Qué está hecho: `../estado.md`. Qué espera a Raul: `../pendientes.md`. Una PR abierta por línea de trabajo (`../03-git-workflow.md`).

## Calendario
| Fecha | Hito |
|---|---|
| 2026-11-14 | Fase 1 de la liga. Hecha |
| 2026-12-20 | Trofeo de Navidad. Hecho |
| 2027-01-24 | Fase 2 de la liga (armas) |

## Ahora · Antes del 24-01
1. Fallos del Trofeo (`feedback-trofeo.md`): TR-1 y TR-2.
2. Plantilla de la F2 (armas), en cuanto Raul dé las reglas; prueba de la liga entera con el escenario `yoseikan-liga`.
3. Los dos fallos de Ajustes (`../pendientes-ajustes.md`).
4. Producción: SSD, copias confirmadas, Resend, límite de auth en Cloudflare (`../pendientes.md`, sección 3).
5. Release con la batería completa y ensayo con el staff una semana antes.

## Después del 24-01
1. **Calidad**: L4 (panel de control único) y siguientes (`plan-limpieza.md`); modelo de datos M2d-M6 (`modelo-datos-migracion.md`), con M3 (`m3-entradas.md`) junto a L5.
2. **F3 de la liga** (expresión técnica): puntúan jueces con una escala por definir. Es lo más distinto a lo que hay; empezar pronto.
3. **Premios que faltan** (`premios.md`, bloque B) y premio general de la liga, que pide antes una clasificación general ordenada.
4. **Torneo**: eliminatoria (`../modulos/torneo.md`).
5. **Cerrar módulos en curso**: `eventos`, `inscripciones`, `ayudantes-permisos`, `puntuacion`, `ranking`, `offline`.

## Más tarde
- Módulos sin empezar: `perfiles-menores`, `liga`, `notificaciones`.
- Catálogo de deportes compartido (`plantillas-deporte.md`) y vocabulario del deporte en los textos.
- Gestión del club (`gestion-club.md`): solo tras un descubrimiento con clubes reales.

## Riesgos
| Riesgo | Mitigación |
|---|---|
| Datos reales en la SD de la Pi | SSD y copias confirmadas antes de la F2 |
| Reglas de la F2 tarde | Pedirlas ya; con «Crear deporte» se puede montar a mano |
| Refactor que rompe lo que funciona | Tests de caracterización y PRs sin cambio de comportamiento |
| Alcance sin fin (gestión del club) | Decisión explícita de Raul |
