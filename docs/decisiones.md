# Decisiones

Formato: fecha · decisión · motivo. Las nuevas se añaden al final de este archivo; cuando pase de 12.000 caracteres,
lo anterior pasa a un archivo con la fecha de su primera decisión.

Anteriores:
- `decisiones-2026-10.md` y `decisiones-2026-10-b.md`: octubre (stack, arquitectura, reglas base).
- `decisiones-2026-11-01.md`: del 1 al 10 de noviembre (auth, prototipo, Pi).
- `decisiones-2026-11-11.md`: del 11 al 16 de noviembre (F1 y lo que salió de ella).
- `decisiones-2026-11-17.md`: del 17 al 24 de noviembre (modelo de datos, grappling, GR-1 a GR-5, plantillas).
- `decisiones-2026-11-24.md`: del 24 al 30 de noviembre (ramas y CI, sesiones, panel del club, Pi y BD).

- 2026-12-01 · «Combates» del árbitro (TN-4, opción B): arriba el combate recomendado o el que está en curso; debajo la cola en el orden de juego, cada combate con su prueba («Suelo (pañuelo) · 1/3»), una línea donde cambia de prueba y «Listos» tras el grupo; «Jugados», el último primero; «Nada por jugar» cuando todo está disputado. El tablero manda la prueba y la hora de fin de cada combate · Raul eligió B y pidió el estado en la 2.ª línea para no cortar nombres.
- 2026-12-01 · Crear grupos (TN-7, opción A): orden por estatura de entrada; los grupos hechos plegados arriba con «Deshacer» y la lista solo con quien falta (con comodín vuelven a salir, con su grupo); el grupo nuevo abajo con tamaño, huecos, comodín, tapiz y «Crear grupo»; al crear, aviso arriba con «Deshacer» en vez del diálogo · Raul eligió A. Los avisos siguen arriba, no abajo como en el boceto, porque abajo están las acciones.
- 2026-12-02 · La release a `main` (PR y push) no pasa los tests en el CI, solo docs y métricas; la batería completa (5 semillas) corre en local antes · Raul: no repetir en GitHub lo que ya ha pasado en local.
- 2026-12-02 · Competición sin nada de liga (TN-1): el inicio decide por el tipo guardado, no por el número de fases; sin puntos por asistir (el servidor los deja a 0) ni hoja de liga, y descargas sin «fase» en nombre ni título. Textos comunes (Personal, QR) dicen «el evento». Motivo: Raul, «Torneo ≠ liga».
- 2026-12-02 · Panel del club (TN-2, opción B): Directo, Inscripciones, Resultados y Ajustes con iconos; Directo con avance, «Pendiente de ti», previsión del día (también en móvil) y tarjetas por tapiz; descargas en Resultados; Ajustes como índice de secciones con «Te falta para el día» (sin el email de privacidad, cosa de la Pi; pruebas solo si el evento las tiene) · Raul eligió B frente a una pestaña Resumen aparte.
- 2026-12-02 · Presupuesto de tests en local: solo las clases tocadas, una ejecución a la vez, nunca suites enteras ni días completos fuera de la release; el resto lo prueba el CI de la PR · Raul: dos horas y cientos de miles de tokens en tests innecesarios en TN-2.
- 2026-12-02 · Invitaciones sin pantalla de aceptar: abrir el enlace con la cuenta invitada entra en el evento; el botón solo queda para reintentar tras un fallo · Raul: sobraba ese paso.
- 2026-12-02 · Toda descarga de tablas abre «Exportar a medida» ya preparada; lo ajustado se recuerda por evento, descarga y persona (`producto/exportaciones-descargas.md`). Motivo: Raul, para el 20-12.
- 2026-12-03 · El Trofeo del 20-12 se juega contra la Pi por internet, no con el portátil del pabellón · Raul.
- 2026-12-06 · «Pendiente de ti» fuera de Directo: la revisión y el tapiz sin árbitro van en la tarjeta de su tapiz y «Sin grupo» es un número del resumen · Raul (opción 1): hacer grupos es del ayudante, no una tarea del club.
- 2026-12-06 · Franja de comenzar: opción B (lista de comprobación y botón), solo el día del evento o después sin comenzar; reglas en `producto/montar-evento.md` · Raul.
- 2026-12-06 · Varias pruebas por categoría, en «Opciones avanzadas» al crear y en Ajustes, no a la vista; el paso a paso tras crear, para más adelante · Raul: es un caso raro.
- 2026-12-06 · «Opciones avanzadas» al crear solo con casillas (varias pruebas, equipos; en liga, puntos por asistir y clasificación global); descanso y diferencia, solo en Ajustes · Raul.
- 2026-12-06 · Ayudantes y árbitros sin franja de comenzar: no entran al evento hasta que el club lo comience · Raul.
- 2026-12-06 · Un evento nace con la categoría «Todas las edades»; la primera del club la sustituye si no tiene grupos · Raul.
- 2026-12-06 · Antes de comenzar, quien inscribe, mide o hace equipos entra solo a eso; el resto del personal, nada · Raul.
- 2026-12-07 · Pantalla del árbitro: «Tapiz N» con el reglamento en la cabecera; pestañas Combates y Clasificación en móvil, panel lateral de clasificación en escritorio; lo que frena un combate en una etiqueta con tooltip; hora prevista en el encabezado de la prueba y en la fila al mantener pulsado o con el ratón · lienzo aprobado por Raul.
- 2026-12-08 · Comodines, opción avanzada apagada por defecto en un evento nuevo; los eventos anteriores la conservan encendida · Raul.
- 2026-12-08 · Crear grupos del ayudante: «Entrar al evento» en su tarjeta; sin la franja «En curso» (salvo quien puede finalizar); pestañas Sin grupo/Grupos hechos; columnas que ordenan al tocar su título; «Por edad» junto al título; bandeja plegable con tamaño, comodín y tapices en lista con su carga · Raul (lienzo de propuesta).
- 2026-12-08 · Marcador del árbitro: un +N por valor y, si tiene varias acciones, siempre un diálogo para elegir cuál; con una, directo. Nunca un botón por acción en pantalla · Raul: no llenar la pantalla; no se sabe cuántas tendrá cada deporte.
- 2026-12-08 · Grappling: una acción por cosa vista (+1 Salida, Ataque; +2 Derribo, Inversión, Derribo rápido; +3 Montada lateral, Derribo de amplitud; +4 Montada, Espalda), plantilla v2; los eventos ya creados pasan a ella salvo si el club cambió sus acciones · Raul: saber luego por qué fue cada punto.
- 2026-12-08 · Cada categoría elige cómo van sus combates a los tapices: cada grupo en su tapiz o repartidos entre los libres; sin activarlo, ningún grupo se reparte, tampoco los de equipos · Raul: lo más personalizable.
- 2026-12-08 · Podio y empates configurables («Podios y empates» en Ajustes): medallas por puesto y qué hacer si empatan (compartir, criterios en orden, combate o lo decide el club); valor del evento y cada categoría puede tener el suyo · Raul: no es cosa suya, el 20-12 es 1, 1 y 2 terceros.
- 2026-12-08 · «Árbitro» pasa a «Encargado» en toda la app y en el código · Raul.
- 2026-12-08 · Importar alumnos ofrece un texto para cualquier IA externa que rellene la plantilla, con aviso de datos personales; la app no usa IA · Raul.
- 2026-12-09 · «Encargado» en inglés es «Mat manager» (`matManager`, `MAT_MANAGER`); también la decisión del combate («Decisión del encargado»); sin compatibilidad con apps instaladas (hay que actualizarlas); un `.brackety` anterior se sigue cargando; las cuentas de prueba `arbitroN` no cambian · Raul.
- 2026-12-09 · Importar alumnos lee el CSV en el dispositivo; fuera la lectura con IA del servidor y Anthropic como encargado; consentimiento v2 · Raul.
- 2026-12-09 · El QR de ayudante enseña los permisos y el club marca los que quiera al crearlo (p. ej. solo «Podios» para ver resultados); el de encargado sigue con su tapiz · Raul.
- 2026-12-09 · Trofeo: del tercero abajo, todos bronce (en un grupo de 5, el 4.º y el 5.º); en Ajustes, 3 terceros. Cambia el «2 terceros» del 2026-12-08 · Raul.
- 2026-12-10 · Cada prueba tiene su descanso mínimo (sin él, el del evento), sus advertencias (motivos de la lista global o propios, puntos por advertencia y descalificación) y, opcional, su PDF de reglamento; el global sigue aparte · Raul.
- 2026-12-10 · Trofeo: grupo creado en ventana grande (número, tapiz, nombre y club; no se cierra sola); tapiz del club sin recomendado («Esperando combate» o en directo; listas plegadas); pantalla completa con aviso de combate nuevo solo con botón; Clasificación con empates primero y acabados plegados; reglamento de cada prueba desde Mi tapiz › Reglamento, sin botón en el marcador · Raul.
- 2026-12-10 · «Premios entregados» en Podios: compartido, guarda quién y cuándo, se deshace, funciona sin red; lo entregado se pliega al final; también en Directo. Solo se entrega con el empate decidido y, entregado, el resultado no se edita hasta deshacerlo · Raul.
- 2026-12-10 · Tapiz con varias categorías de pruebas distintas: cada categoría pasa a su siguiente prueba al acabar la suya, sin esperar a las demás del tapiz (antes el tapiz se quedaba sin recomendación si la otra estaba en descanso) · Raul.
- 2026-12-10 · Crear grupos abre con 4 huecos dentro del rango de la categoría (antes, el máximo) · Raul.
- 2026-12-09 · Empate por decidir: al acabar el grupo se abre sola la ventana para el encargado (una vez); luego aviso ámbar fijo en Combates y contador en Clasificación; no bloquea el siguiente combate, sin sonido ni vibración; el club también decide desde Directo; el árbitro sin encargo no lo ve · Raul.
- 2026-12-12 · Crear liga o torneo con un asistente por pasos (borrador en el servidor, creación de una vez y atómica con los mismos servicios que Ajustes); preparar cada fase con el mismo asistente; todo lo creado se edita en Ajustes · Raul.
- 2026-12-12 · Cómo se compite (equipos, grupos, ida y vuelta, tapices) es de cada prueba y se guarda en sus categorías; una categoría puede tener su variante de la prueba (también otras acciones); las categorías son solo nombre y edades · Raul.
- 2026-12-12 · Sin «Papel» en el equipo: cada persona lleva sus permisos; en liga, «Todas las fases» o «Solo esta fase», editable después · Raul.
- 2026-12-12 · Fuera las opciones avanzadas: varias pruebas, equipos y tapices repartidos se activan con lo que usan las pruebas; los comodines van con las pruebas · Raul.
- 2026-12-12 · Liga con número de fases y fases previstas; sin número, Mis eventos pregunta «¿Sigue la liga?»; cerrar la liga solo la pasa a Finalizados y se puede reabrir; los puntos por asistir no se piden al crear (10 en liga) · Raul.
- 2026-12-12 · Las cuentas QR no crean eventos ni borradores · seguridad (lo destapó la matriz de permisos).
- 2026-12-12 · Comodines apagados por defecto en los eventos nuevos; con pruebas, Ajustes › Evento y reglas oculta las reglas de combate del evento (duración, puntos, diferencia) y deja el descanso · Raul.
- 2026-12-13 · Preparar la fase: paso «Tapices y encargados» tras «Qué se trae», un encargado por tapiz (nunca dos tapices), sin QR; fuera el interruptor «Tapices con sus encargados» · Raul.
- 2026-12-14 · Deporte opcional al crear: «Ninguno de la lista» es «Otro deporte» (plantilla `OTHER`) y las reglas van en Pruebas. Con un deporte con reglas y sin «Varias pruebas», no hay paso Pruebas: una prueba con sus reglas para todas las categorías · Raul.
- 2026-12-14 · Categorías con clase de peso o estatura dentro de sus edades (`division`); dos categorías comparten edades solo con clases separadas. Sin medir, el inscrito va a la primera clase de su edad hasta el pesaje · Raul.
- 2026-12-14 · Asistente: «Atrás/Siguiente» al final del paso (en móvil, uno bajo otro) y «Guardar borrador» con texto arriba en todos los tamaños. Lo que casi nadie toca va plegado en «Más opciones» (prueba, categoría, Evento y reglas, Datos) · Raul.
- 2026-12-14 · Reglamento en visor propio (pdfrx) en Android y web: en el escritorio del encargado, panel junto al combate; en móvil y fuera del tapiz, pantalla completa. Buscar, índice del PDF, «Descargar PDF» en «Más» y última página por dispositivo · Raul.
- 2026-12-14 · Permisos del personal: desplegable «Tipo de ayudante» (7 tipos y «Personalizado», nada marcado al crear). «Importar CSV» pasa a «Resolver revisiones» y «Podios» siempre con «Ver» · Raul.
- 2026-12-14 · URLs cortas: cada id del path en 22 caracteres (base64url) y la del encargado `/events/<e>/mat/<m>?number=N`. El número no sustituye al id: sin red se abre por el id; `number` titula la pantalla si el tablero no carga · Raul.
