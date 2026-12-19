# XIV Trofeo Marcial de Navidad (2026-12-20)

Competición aparte de la liga, en Vejer (10:00-13:30), de 5 a 13 años. Reglamento de la entidad: PDF de Raul (fuera del repo, lleva datos de contacto); resumido abajo. Va en la **Pi** (Raul, 2026-11-29). Prueba in situ con el staff hacia el **2026-12-13**.

## Formato
- Grupos de 3 a 5 (de 4 por defecto), con comodines, como en la F1. Medallas solo por la clasificación total, no por prueba.
- Cada categoría tiene su **lista ordenada de pruebas**, cada una con su reglamento (tiempo, límite, acciones, bloqueos, desempate).
- En cada tapiz, cuando todos sus grupos acaban una prueba, el tapiz pasa a la siguiente, hasta la última.
- Clasificación del grupo sumando todas las pruebas: 1 primero, 1 segundo y 2 terceros. Orden: más victorias, más puntos, menos advertencias y, en último caso, elige el encargado (queda quién y cuándo).

## Pruebas
| Edad | Prueba | Tiempo | Gana | Acciones | Empate |
|---|---|---|---|---|---|
| 5-7 | Suelo (quitar el pañuelo) | 45 s | 1 | Quitar el pañuelo +1 | Encargado |
| 5-7 | El duelo (atrapar el kombo) | Sin tiempo | 1 | Atrapar el kombo +1 | Nulo: se sigue |
| 5-7 | Lucha pie | 45 s | 3 | Sacar del cuadrado, llegar a la espalda, derribar: +1 | Encargado |
| 8-10 | Defensa y contraataque de pie | 1:30 | 5 | Agarre de espalda +1, proyectar +1, proyección completa +2 | Encargado |
| 8-10 | Defensa y contraataque en suelo | 1:30 | 16 | Inversión +2, inmovilización lateral +3, montada +4, montada trasera +4, juji gatame +5 | Último en puntuar, encargado |
| 11-13 | Proyección y suelo (una sola prueba) | 2:00 | 8 | Proyección completa +2, incompleta +1, inmovilización 5 s +2 (repetible) | Último en puntuar, encargado |

- Juji gatame: solo tras las demás técnicas salvo la inversión (requisito).
- Sin otros bloqueos: lo que el reglamento no dice, se puede repetir (Raul).
- Advertencias: no dan puntos; el encargado advierte y descalifica a mano (Raul).
- Motivos de advertencia: cada prueba, sus actos prohibidos y detrás los del punto 4 (golpear, pellizcar, pelo, cabeza, violencia).
- Simultáneo (pañuelo, kombo): no puntúa nadie y se sigue; no hace falta acción.

## Qué se construye
- **Porqué del punto**: las acciones tienen nombre y valor; varias pueden valer lo mismo. El punto guarda cuál fue (`match_event.reason`); si el valor tiene varias, es obligatorio.
- **Bloqueos por acción** (por luchador): repetición libre, una vez por combate, o «hasta» otra acción o «Reiniciar posición». Requisitos: acciones previas. Pedido de Raul para el grappling (tras +3, no otro +3 hasta un +4 o reiniciar): se configura igual.
- **Decisión del encargado** como desempate final (`MAT_MANAGER`), registrada.
- **Pruebas sin reloj** (duración 0).
- Puntos fuera de tiempo: ya existen (`pointsAfterTime`, F1-3); se activan por prueba.

## Pasos (rama `feat/pruebas`, una PR en borrador)
1. Reglas: porqué, bloqueos, requisitos, reinicio, decisión del encargado y sin reloj, en Java y Dart con `spec/scoring/pruebas.json`. Hecho.
2. Pruebas por categoría: cada combate lleva su prueba; el marcador usa sus reglas. Hecho: `PUT /events/{id}/tests` (solo el club; una prueba con combates empezados solo cambia de nombre; la que usa una categoría no se borra), `testIds` en cada categoría (fija en cuanto tiene grupos), `fight_match.modality_id`; un grupo juega cada pareja una vez por prueba, en el orden de la categoría. El paquete del pabellón las lleva (versión 5 solo si hay pruebas). Una fase siguiente de liga no copia las pruebas.
3. Tapiz: pasa a la prueba siguiente al acabar sus grupos. Hecho: el tapiz solo propone combates de la primera prueba que le queda pendiente (contando todos sus grupos); los de una prueba posterior salen con el aviso «primero se acaba la prueba anterior», pero se pueden abrir a mano (un combate atascado no para el tapiz). La previsión del tablero sigue el mismo orden.
4. Clasificación del grupo sumando las pruebas. Hecho: `GET /events/{id}/groups/{groupId}/standings` (puesto 1, 2 o 3; del tercero abajo, todos terceros; un comodín no puntúa pero sus combates cuentan para el rival) y `PUT …/tiebreak` (club, control o el encargado del tapiz del grupo; solo con el grupo acabado y solo para el empate al 1.º o 2.º; guarda quién y cuándo; si un combate reabierto cambia el empate, vuelve a decidir). Las advertencias las cuenta el marcador (`MatchWarnings`). Grupos de 3 o 5: misma regla (Raul, 2026-11-30: en uno de 5, el 4.º y el 5.º también son terceros).
5. Marcador: elegir el porqué, botones bloqueados, reiniciar y decisión del encargado (pantalla con Raul). Marcador igual que el boceto (opción B, tema del dispositivo): banda con «Combate X de Y» y «prueba X de Y»; esquinas con «Rojo · club», nota de descanso antes de empezar y «Gana» al acabar; [+N|−N] con el porqué debajo y candado discontinuo con «Falta: …»; franja con reloj, nota, «Reiniciar», el botón del momento y «…» (ajustar reloj, cancelar); pie con «Último: …» y Deshacer/Corregir; hoja de avisos con los motivos a un toque; el combate acabado se queda en el marcador con «Siguiente combate». Clasificación del grupo hecha: botón «Clasificación» en cada grupo del tablero (encargado y club, con conexión); provisional mientras quedan combates; con el grupo acabado, el empate al 1.º o 2.º se ordena arrastrando o con Subir/Bajar y se guarda.
6. Escenario `trofeo-navidad` en debug y día completo en `TournamentDayTest`. Hecho: escenario (`08-ejecucion-local.md`) y `ChristmasTrophyDayTest`, que juega el Trofeo entero por la API desde el escenario (aparte de `TournamentDayTest`, ligado a la liga).
7. Pantalla para crear las pruebas y elegirlas por categoría (sin ella, el evento real de la Pi no se puede montar): con Raul. Hecho: Ajustes del club, sección «Pruebas». Cada prueba en su página (nombre, duración con 0 = sin tiempo, límite, puntos tras el tiempo, acciones con repetición y requisitos, desempates en orden); al renombrar o quitar una acción se corrigen las que la nombran. «Pruebas de cada categoría»: elegir y ordenar (arrastrar o Subir/Bajar). Lo que no edita (avisos, finales, clasificación) se guarda como venía.
8. Advertencias y notas fuera de combate (Raul, 2026-12-18), solo desde «Clasificación» del tapiz o del grupo: tocar a un niño abre su ficha (panel a la derecha en pantalla ancha, hoja desde abajo en el móvil). Club, control o el encargado del tapiz del grupo. La advertencia es del grupo entero (motivo de la lista global o «Otro motivo»), cuenta en «menos advertencias» y no da puntos al rival ni descalifica; con los premios entregados ya no se pone ni se quita. La nota es texto libre, no cambia la clasificación y solo la ven el club y el staff del tapiz (nunca Directo ni descargas). Quitar pide confirmar y guarda quién y cuándo. Sin red, esperan en el dispositivo. Salen en la descarga de grupos y en la ficha del alumno en la liga como «fuera de combate». API: `GET|POST …/groups/{groupId}/remarks`, `DELETE …/remarks/{remarkId}`.
9. Ficha del grupo (Raul, 2026-12-18): la misma en «Resultados», Directo y la Clasificación del encargado. Tabla completa, empate y, para el club y el encargado del tapiz del grupo, la lista de advertencias, descalificaciones y notas con rival, prueba y reloj; cada una abre su combate. «Resultados» (solo «Por grupos», sin descargas) la ve en una competición todo ayudante con Ver, Control, Revisión o Podios; la mesa de medallas solo ve las medallas. El motivo solo lo leen el club y el encargado (menores): `GET …/remarks` pide lo mismo que ponerlas. Las del combate en curso cuentan al acabarlo. Escritorio: ficha a la derecha; móvil: pantalla propia.

## Fallos de la prueba de Raul (2026-11-30, antes del 20-12)
- **TN-1 · Torneo no es fase**: hoy todo empieza llamando «Fase» al evento. Un torneo o competición es un evento único; las fases (mejor «jornadas») son solo de liga. Analizar todo y que la diferencia se vea en BD (tipo guardado al crear) y en cada pantalla. Amplía «Torneo ≠ liga» de `pendientes.md`.
- **TN-2 · Panel del club dentro del evento**: rediseño visual entero (base en `diseno-revision.md`, «Panel del club»).
- **TN-3 · Entrada del encargado**: fuera sale «Abrir mi tapiz 1»; debe ser «Abrir evento» y, dentro, cada función en su pestaña.
- **TN-4 · Lista de combates del encargado**: lineal y pobre; rediseño (`diseno-revision.md`, «Tablero del encargado»). Solo en eventos con varias pruebas, cada combate dice su prueba.
- **TN-6 · Marcador**: «Finalizar» en medio confunde; la mano va abajo a la derecha (Deshacer) por costumbre. Recolocar las acciones y buscar mejor forma de ajustar el reloj que el menú «…».
- **TN-7 · Crear grupos**: rediseño entero de la pantalla (`diseno-revision.md`, «Crear grupo»).
- **TN-5 · Vocabulario genérico** (combate, luchador, tapiz): no es para el 20-12; en `diseno-revision.md`, principio 7.

## Prioridad hasta el 20-12 (2026-11-30)
Fecha tope real: el ensayo con el staff hacia el **13-12**. Lo que no esté entonces, no entra.

**P0 · Sin esto no hay evento**
1. Raul prueba el Trofeo en debug (escenario `trofeo-navidad`): lo que falle pasa delante de todo.
2. Tapiz: al acabar un descanso la lista no se refresca sola. Hecho (#225).
3. ~~TN-6 · Marcador: acciones al pie (lo irreversible lejos de Deshacer) y ajuste del reloj.~~ Hecho (opción 1).
4. ~~TN-3 · Encargado: «Abrir evento» y funciones en pestañas.~~ Hecho; el contenido de «Combates» lo rediseña TN-4.
5. ~~Release con el Trofeo y despliegue en la Pi.~~ Hecho: v0.9.0 (#232), en la Pi el 2026-12-02.
6. Pi con datos de menores: BD fuera de la SD (SSD) y copia cifrada fuera de la Pi; entrar desde datos móviles.
7. Montar el evento real (crear y comenzar: `montar-evento.md`): categorías, pruebas, encargados (QR, probar con un iPhone, GR-2) y la lista de `pendientes.md` §4.
8. Ensayo in situ con el staff (13-12).

**P1 · Se usa con prisa el día; entra si da tiempo antes del 13-12**
9. ~~TN-7 · Crear grupos: se hace el mismo día con la asistencia.~~ Hecho (opción A).
10. ~~TN-4 · Lista de combates del encargado, con la prueba de cada combate.~~ Hecho (opción B).
11. TN-1 · Torneo no es fase: tipo en BD y fuera «Fase» en los torneos; el repaso de todas las pantallas, después. Hecho el tipo (`event.kind`), la barra de estado, la etiqueta en Mis eventos y sin fase siguiente; repaso de pantallas y descargas en `feat/torneo-pantallas`. Queda la clasificación por categoría de la exportación completa (va con exportaciones).
12. Quitar un encargado sin tapiz da `MAT_MANAGER_ON_MAT`. Hecho (#225): quien pierde «Su tapiz» lo deja.

**P2 · Mejora, no bloquea**
13. TN-2 · Panel del club entero. Hecho (opción B, #236); los defectos, aparte.

**Después del 20-12**: TN-5 (vocabulario), GR-7 y GR-12, M3, limpieza L4, pruebas a mano de lo que no use el Trofeo.
