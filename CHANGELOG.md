# Cambios

Lo que trae cada versión, para saber qué probar. Cada PR añade su línea en «Sin publicar»; en la release,
esa sección pasa a llamarse como la versión. Debug enseña su compilación junto a la versión
(«Versión 0.8.2-dev.87 (8c525af)»): el número sube con cada fusión en `development`.

## Sin publicar (en debug)

- Superadmin › Eventos: bloquear un evento (el club y su equipo lo ven, pero nadie cambia nada, tampoco el marcador; el reloj del combate en curso se para), corregir su nombre, fecha o dueño, y borrarlo con 30 días para recuperarlo. El dueño recibe un correo.
- «Avisar de un problema» en el menú de cuenta, también con acceso por QR: cuenta algo que no funciona o un problema con un evento y mira en qué punto está. En el superadmin, pestaña Reportes para revisarlos y cerrarlos.
- Política de privacidad nueva, por los avisos de problemas: al entrar, todos tienen que aceptarla otra vez.
- Una prueba y las reglas del evento se pueden cambiar con la competición en marcha: valen para los combates que empiecen desde ese momento; los ya empezados siguen con las suyas.
- Los grupos ya no van solos a un tapiz: esperan en la pestaña «Por enviar» de «Crear grupos» y se envían uno a uno o todos a la vez, a un tapiz elegido o en automático. Hay que actualizar la app de los ayudantes.

## 0.13.0 (2026-12-20)

- Ajustes › prueba: sus advertencias son etiquetas, como las generales, con la casilla «Ver también las generales» para que el árbitro tenga las dos listas en los avisos.
- Ajustes: un documento se comparte con cualquiera de los 7 tipos de ayudante; la ficha de club dice de cada inscrito si está en cola, cómo va o cómo acabó, y marca las descalificaciones; cada categoría dice en qué tapiz está.
- Ajustes como la propuesta: reglamento y documentos, cada prueba, tapices, premios, personal, clubes y empates; el nombre de cada campo va encima. Las categorías que juegan una prueba se eligen en cada categoría.
- Ajustes se parece más a la propuesta: cabecera con la ruta, índice sin iconos con resúmenes y la categoría rehecha (edades con − +, «Cómo compite» con Pruebas, Formato, Tapices, Premios y Empates).
- Ajustes › Evento: con pruebas ya no sale «Más opciones» (descanso mínimo y demás): cada prueba lleva lo suyo.
- Personal del tapiz: «Documentos» abre una sola hoja con los reglamentos (el de la prueba actual primero) y los documentos de interés, como en la propuesta. El selector de deporte es una página con buscador, contador y «Crear deporte». «Cómo compite» de una categoría son filas que abren su página.
- Ajustes › Categorías: una fila por categoría y, dentro, Divisiones por niveles (sexo, peso, estatura) con los tramos de cada sexo y el resultado con inscritos, como en la propuesta.
- Ajustes › Reglamento y documentos en tarjetas, como en la propuesta (reglamento general, el de cada prueba y documentos de interés). Ajustes › Evento ya no trae el bloque «Combates» cuando el evento tiene pruebas.
- Menú lateral como en la propuesta: banda oscura a toda la altura con el nombre del evento, botón para encogerla a iconos y el sitio actual en píldora clara (escritorio y tableta).
- Ajustes rediseñado: índice en grupos (El evento, Deporte, Personas, Datos), menú lateral que se encoge a iconos, Tapices dentro de Ajustes con «En uso» también desde Directo, formularios a pantalla completa en vez de diálogos y una sola cabecera por página en el móvil.
- Ajustes › Reglamento y documentos: documentos de interés en PDF con quién los ve (por tipo de ayudante o todo el personal); el tapiz ofrece «Documentos». Reglamento de cada prueba en la misma página.
- Ajustes › Premios: sin premios o por grupo, y orden de Podios (lo último primero o por categoría). Evento con bloque Formato (Eliminatoria, próximamente).
- Ajustes › Personal por páginas: encargados, ayudantes y pendientes de entrar; cada persona con «Qué hace» y «Qué puede hacer»; «Añadir persona» por email o por QR con el QR grande y su usuario y contraseña. Clubes: página de cada club con cifras, inscritos y «Descargar listado» (PDF u hoja de cálculo), y «Descargar todos los listados». Ficha del deportista nueva (dónde está, grupo con ganados y perdidos, advertencias y notas, premio, enfrentamientos, pagado / no pagado (y filtro «Sin pagar» en Inscripciones), consentimiento; en ligas, su puesto en la liga); sin la hoja «Ver sus combates». En torneos, la tabla del grupo cambia los puntos por las derrotas.

## 0.12.0 (2026-12-19)

- Directo › «Últimos resultados»: cada lado con su color, «Gana» junto al ganador y sus puntos; categoría, grupo y prueba; etiqueta en descalificaciones y empates que decidió el encargado; cómo acabó; filtro por tapiz.
- Resultados: cada grupo con puntos y advertencias y «Ver clasificación», que abre la ficha del grupo (a la derecha en escritorio) con todas sus advertencias, descalificaciones y notas, contra quién y con qué reloj. Los ayudantes que ven el evento ya tienen Resultados (solo lectura); la mesa de medallas solo ve las medallas, y el motivo de las advertencias solo lo ven el club y el encargado.
- Cambio de prueba bien visible: el marcador tapa el primer combate de una prueba nueva de cada grupo con su nombre y reglas hasta pulsar «Empezar» (vibra); Mi tapiz enseña la prueba de ahora de cada categoría, avisa «Ha cambiado la prueba» y, con varias categorías, la cola va en orden de juego con la prueba en cada fila y «Prueba nueva para el grupo N».
- Combates acabados (tablero y cola del encargado, ficha del combate, historial del alumno): cada uno con sus puntos al lado de su nombre y «Gana» con copa en el ganador. La cola ya no marca como ganador al descalificado ni deja sin ganador el empate decidido; la descarga de combates tampoco pone «Empate» en ese caso.
- Encargado, Clasificación: cada grupo acabado se despliega con su tabla completa; quien se desempató por orden del encargado o combate de desempate sale «desempatado».
- Marcador: con el tiempo acabado (0:00) se pueden seguir poniendo advertencias y descalificar hasta cerrar el combate.
- Liga rediseñada: fases arriba, «Qué toca ahora», clasificación por categoría con medallas y avisos; Ajustes de la liga (puntos por asistir de la liga con excepción por fase) y «Entregar los premios» por categoría. Escenario `yoseikan-liga`.
- Marcador: el móvil vibra también cuando quedan 10 segundos (con «Vibrar» activado en Ajustes).
- Clasificación: tocar a un niño abre su ficha para ponerle una advertencia fuera de combate (cuenta en el desempate) o una nota; sale en la ficha de la liga y en la descarga de grupos.
- Marcador: en un empate que decide el encargado, «Gana …» ya se lee en modo oscuro y con el competidor blanco.
- Superadmin: «Finalizar a la fuerza» en el detalle del evento (con motivo y nombre), aunque haya combates en curso o en revisión.
- Directo: «Medallas por entregar» solo en torneos (la liga entrega al acabar) y con scroll; «Combates repartidos» sube encima de los tapices; «Últimos resultados» enseña 5 y «Ver más».
- Marcador: en pantallas bajas (móvil apaisado) el nombre y la puntuación siempre se ven; si los botones no caben, encogen y la zona de botones se desplaza.
- Marcador: botón «Ver reglamento» arriba; si la prueba del combate tiene reglamento propio, abre ese directamente (si no, el general).
- Directo: pulsar un combate de «Últimos resultados» abre ese combate.

## 0.11.0 (2026-12-14)

### Nuevo
- Trofeo de Navidad (escenario): cada prueba trae su reglamento en PDF, y viajan en el paquete exportado.
- Superadmin: «Importar evento» (Eventos) y «Darle un evento» (ficha de un club) crean un evento a partir de un paquete, sin personas, con un resumen antes de crear.
- Personal: «Tipo de ayudante» en un desplegable (Administrador del evento, Encargado de tapiz, Creador de grupos, Entregador de premios…) o «Personalizado»; al crear un acceso ya no sale nada marcado. «Importar CSV» va con «Resolver revisiones» y los podios dejan ver grupos y tapices.
- Reglamento: se lee dentro de la app (buscar, índice, zoom, descargar); en el escritorio del encargado, al lado del combate.
- Crear evento: el deporte es opcional («Ninguno de la lista»); con un solo deporte no hay paso Pruebas.
- Categorías por peso o estatura dentro de sus edades (p. ej. Cadete -40 kg, -50 kg, +50 kg), al crear y en Ajustes; el choque de edades se ve al escribir.
- Asistente: «Atrás» y «Siguiente» al final de cada paso y «Guardar borrador» visible también en el móvil; los borradores salen aunque no haya eventos.
- Prueba, categoría y Evento y reglas: lo que casi nadie toca, plegado en «Más opciones».
- Preparar la fase: el paso «Tapices y encargados» deja elegir el encargado de cada tapiz entre el equipo que viene; empieza como en la fase anterior.
- Ajustes › Pruebas: cada prueba tiene su propio descanso mínimo, sus puntos y su límite de advertencias, sus motivos (o la lista global) y su PDF de reglamento. El encargado, en Reglamento, ve primero el de la prueba que se juega en su tapiz.
- Página «Esta página no existe» para una dirección que no lleva a ninguna pantalla, con la dirección y un botón a Mis eventos.
- Empate por decidir a la vista: al acabar el último combate de un grupo empatado, el encargado ve una ventana para ordenar a los empatados; si la deja, queda un aviso ámbar arriba de Combates y un contador en Clasificación. El club lo ve y lo decide en la tarjeta del tapiz de Directo.
- Inscripciones rehecha: buscador, filtros «Sin grupo» y «Faltan datos» con su número, categoría y club; avisos en ámbar; el detalle al lado en PC y a pantalla completa en móvil, con «Borrar inscripción» aparte. Importar, reinscribir y exportar en «⋮».
- Inscribir por pasos (Persona, Competición, Confirmar), con la categoría que le toca por edad y una casilla de privacidad obligatoria para todos.
- Podios: «Premios entregados» en cada grupo; lo entregado baja plegado con hora y quién, y se deshace. Lo ven todos y funciona sin red. También en Directo («Medallas por entregar»). Un grupo entregado no deja cambiar su resultado hasta deshacerlo.
- Acceso por QR de ayudante: al crearlo se marcan sus permisos (p. ej. solo «Podios» para la mesa de medallas). En el Trofeo de Navidad, `ayudante2` solo ve los podios.
- Ajustes > «Podios y empates»: cuántos primeros, segundos y terceros, y qué hacer si empatan (compartir, criterios en orden, combate de desempate o lo decide el club). Cada categoría puede tener el suyo.
- Combates repartidos por categoría (se elige en cada prueba): cada grupo en su tapiz o al primer tapiz libre. Directo enseña cómo van los repartidos.
- Resultados > Por grupos: estado de cada grupo, «Provisional» mientras se juega y el empate pendiente para decidirlo o lanzar el desempate.
- Importar empieza por la plantilla, con un texto para pedir a una IA que la rellene y el aviso de datos personales.
- «Nuevo evento» es un asistente por pasos para liga o torneo: datos, fases (liga), categorías (nombre y edades), pruebas (de la plantilla del deporte, copiadas de otro evento o en blanco) con las categorías que las juegan y cómo compiten, equipo y revisar. «Guardar borrador y salir» en cualquier paso; los borradores salen en Mis eventos y se siguen en otro dispositivo.
- Cada prueba dice cómo se compite (solo o por equipos, grupos, ida y vuelta, tapices) y una categoría puede tener su variante (equipos, tiempo, límite o acciones propias). Ya no hay «Opciones avanzadas»: lo que usan las pruebas se activa solo.
- Liga por fases: número de fases y lo que se sepa de cada una (fecha, lugar, deporte), editable en la pantalla de la liga. Entre fases, Mis eventos enseña la siguiente y «Preparar la Fase N»; sin número de fases pregunta «¿Sigue la liga?». «Cerrar la liga» la pasa a Finalizados y se puede volver a abrir.
- Preparar la fase siguiente con el mismo asistente: qué se trae de la anterior (equipo, tapices, categorías, clubes, medidas, pruebas) y a quién se inscribe.
- Equipo sin «Papel»: cada persona con sus permisos y, en liga, «Todas las fases» o «Solo esta fase» (también editable después).
- Lugar del evento, en el asistente y en Ajustes › Evento y reglas.
- Con pruebas, Ajustes › Evento y reglas ya no enseña la duración, los puntos ni la diferencia del evento: son de cada prueba.
- Un evento nuevo trae la categoría «Todas las edades»: la primera categoría que crees la sustituye.
- Franja de comenzar con la lista de lo que falta: solo el día del evento y solo para quien puede comenzarlo. Lo correcto en tres líneas, todos los avisos y el bloqueo si el servidor no tiene contacto de privacidad.
- Ayudantes y árbitros no entran al evento hasta que el club lo comienza; quien inscribe, mide o hace equipos sí, solo a eso.
- Escenarios `trofeo-navidad` (a media mañana) y `trofeo-navidad-grupos`.
- «Comodines» en Ajustes › Pruebas (y en el asistente), apagada en los eventos nuevos: sin ella el ayudante no ve la opción de comodín.
- Marcador del árbitro rehecho para escritorio, tablet y móvil: textos y botones más grandes, «Sin tiempo» en vez de una raya, Deshacer con su palabra. Cada punto guarda por qué fue: con varias acciones, +N pregunta cuál («+4 Espalda») y se ve en el pie, Últimas acciones y Deshacer. Grappling ya separa cada acción (Montada, Espalda…), también en los eventos creados.

### Cambiado
- Direcciones más cortas: los ids pasan de 36 a 22 caracteres y la pantalla del encargado es `/events/…/mat/…`. Los enlaces viejos siguen funcionando.
- Escenario Trofeo de Navidad: cada prueba advierte por sus actos prohibidos del reglamento y, detrás, los del punto 4.
- Admin › Escenarios: plegados por categoría (Competición abierta; Cuentas y acceso y Otros, cerradas).
- Combate en pantalla completa: las dos esquinas a color con club, marcador grande y advertencias; el reloj debajo y «Lo último» al lado en escritorio. Si empieza otro combate en el mismo tapiz, una banda ofrece ir a él.
- Mi tapiz › Clasificación: primero los empates por decidir (en ámbar), luego los grupos en juego y al final «Acabados», plegado, con el podio de cada grupo en una línea.
- Panel del club › tapiz: sin «Combate recomendado». Si no hay combate en marcha, «Esperando combate»; cuando el encargado lo empieza, se ve en directo con el marcador. «Por disputar» y «Disputados» salen plegados.
- Al crear un grupo sale una ventana grande con su número, el tapiz al que va y sus integrantes con su club; sigue pudiendo deshacerse.
- Marcador: tras confirmar «Finalizar» vuelve directamente al tapiz; fuera la nota «Puede empezar» de cada esquina (sigue «Descansando hasta las…»).
- Importar alumnos solo con la plantilla CSV, leída en el móvil u ordenador: los errores salen con su línea antes de enviar nada. Ya no hay fotos ni texto pegado, y el botón sale siempre.
- Subir el archivo de un dispositivo sin conexión admite su reloj hasta 10 minutos desfasado (antes, 1 minuto por delante y nada por detrás).
- «Árbitro» pasa a «Encargado» en toda la app (en inglés, «Mat manager»), también «Decisión del encargado». Las apps instaladas deben actualizarse.
- Tapices: añadir tapiz y elegir encargado en un solo diálogo, con acceso QR para quien no tiene cuenta; guarda al momento. En móvil, cada tapiz de Directo lleva su previsión.
- Crear grupos (ayudante): la tarjeta dice «Entrar al evento»; sin la franja «Evento en curso»; pestañas «Sin grupo» y «Grupos hechos» (en escritorio, al lado); tabla con Estatura y Peso que ordena tocando el título; «Por edad» arriba; el grupo nuevo se pliega y sus opciones muestran los tapices con los combates por disputar.
- Directo ya no tiene «Pendiente de ti»: la revisión y el tapiz sin árbitro van en la tarjeta de su tapiz, y «Sin grupo» es un número del resumen.
- Pantalla del árbitro rediseñada: «Tapiz N» grande con el reglamento en la cabecera; en el móvil, pestañas Combates y Clasificación; en escritorio, la clasificación en un panel lateral. La cola, por prueba con su hora aproximada; lo que frena un combate, en una etiqueta que explica el porqué al pulsarla; la hora prevista de un combate, manteniendo pulsada su fila o pasando el ratón. Clasificación en tabla, con el desempate dentro.
- Crear grupos abre con 4 huecos (el grupo habitual); 3 o 5, en «Opciones».
- Directo: cada tapiz dice de qué habla cada dato («Ahora», «Después» con su grupo y «Todo el tapiz»); en revisión, el aviso y «Revisar resultado» arriba; en móvil, el avance de cada grupo.

### Arreglado
- Reglamento subido, cambiado o quitado: el encargado lo ve sin recargar. También se actualizan solos los inscritos, la fase y los desempates decididos en otro dispositivo.
- Encargado: si el organizador le cambia o le quita el tapiz, su pantalla y «Mis eventos» lo siguen sin recargar.
- Asistente de eventos en móvil: el botón «Siguiente» de la barra inferior se ve entero en vez de «Siguie…».
- Podios: «Premios entregados» ya no parpadea entre puesto y quitado al marcarlo; la marca se queda hasta que llega la lista nueva del servidor.
- Tapiz con dos categorías de pruebas distintas: cada una pasa a su siguiente prueba sin esperar a la otra; el tapiz ya no se queda sin combate recomendado.
- Podios, Clasificación del grupo, Novedades y Conexión: al recargar la página sale la flecha de volver.
- PC: la rueda del ratón también desplaza la página sobre los márgenes vacíos, no solo sobre el contenido.
- Previsión del día en PC: los grupos que coinciden en un tapiz (o van muy seguidos) se apilan en carriles en vez de taparse.
- Web y admin: «Actualizar» ya no puede abrir la versión vieja guardada en el navegador; pide la nueva al servidor.
- Entrar con el QR de un encargado ya carga sus eventos (se quedaba en «No se pudieron cargar los datos» también al reintentar).
- Marcador: dos luchadores con el mismo nombre ya no salen como «Gana Noa»; se añade el apellido hasta distinguirlos.

## 0.10.0 (2026-12-03)

### Nuevo
- Mesa de medallas: permiso «Ver los podios de los grupos acabados» en Personal. Quien lo tiene abre «Podios»: cada grupo acabado, el último arriba, con su 1.º, 2.º y terceros, el club o el equipo, y un aviso si falta el desempate del árbitro.
- Panel del club rediseñado (TN-2, opción B): pestañas con icono Directo, Inscripciones, Resultados y Ajustes. Directo abre primero con el avance del día (jugados, fin previsto, tapices en uso), «Pendiente de ti» (combates en revisión, tapices sin árbitro, alumnos sin grupo), la previsión del día por tapiz y una tarjeta por tapiz con el combate y el marcador, la prueba, el grupo, el siguiente, la hora de fin, el árbitro y el avance. Las descargas pasan a Resultados. Ajustes es un índice de secciones, cada una en su página, con «Te falta para el día» arriba.
- Cada descarga (Puntuaciones, Inscritos, Combates, Línea de tiempo y las de la Liga) abre «Exportar a medida» ya preparada: se descarga tal cual o tras ajustarla, y lo ajustado se recuerda en ese evento («Restablecer» vuelve al de serie). Vista previa como el archivo: página PDF o hoja de cálculo, con su nombre y una pestaña por categoría al separar.

### Cambiado
- Competiciones sin nada de liga (TN-1): sin «fase» en Mis eventos, Personal, QR ni descargas; sin puntos por asistir ni clasificación de liga. Una liga con solo su primera fase ya se ve como liga, con «Ver la liga».
- Invitaciones: abrir el enlace con la cuenta invitada ya entra en el evento, sin pantalla de aceptar.

- Directo: cada tapiz dice de qué habla cada dato («Ahora», «Después» con su grupo y «Todo el tapiz»); en revisión, el aviso y «Revisar resultado» arriba; en móvil, el avance de cada grupo.

### Arreglado
- Resultados: el desplegable de categoría ya no se sale con el texto al 200 % (GR-11).
- Ensayo del Trofeo: Ajustes de una competición dice «Reglamento del evento»; Deshacer del marcador se anuncia como «Deshacer…» al lector de pantalla; en el móvil, los huecos de Crear grupos van en dos filas con el nombre entero (completo si dos se llaman igual) y los botones de tamaño y de Personal son de 48; «Tapices en uso» cuenta solo los que tienen combates; «Pendiente de ti» sin hueco a la izquierda; Categorías vuelve al panel del club; las filas de combates del árbitro dan más ancho a los nombres; quien no tiene nada en el panel lo lee así, no lo de importar.
- Tapiz del árbitro: «Le quedan N combates» sin repetir el tapiz que se está viendo. Crear grupos: un grupo hecho con dos del mismo nombre los dice completos («Alba Martín Díaz, Alba Martín Gómez»).

## 0.9.0 (2026-12-02)

### Nuevo
- Crear grupos (TN-7): por estatura de entrada; los grupos ya hechos plegados arriba con «Deshacer» y en la lista solo quien no tiene grupo; el grupo nuevo abajo (tamaño, huecos, comodín, tapiz y «Crear grupo»); al crearlo, un aviso con «Deshacer» en vez del diálogo.
- Árbitro, pestaña Combates (TN-4): arriba el combate recomendado (o el que está en curso) con su prueba; debajo la cola en el orden en que se jugará, cada combate con su prueba y una línea al cambiar de prueba; «Jugados» con el resultado, el último primero; «Nada por jugar» al acabar el tapiz.
- Árbitro (TN-3): en Mis eventos, «Abrir el evento» en vez de «Abrir mi tapiz»; dentro, pestañas Mi tapiz, Combates, Clasificación (los grupos del tapiz) y Reglamento, o «Más» si el club te da otros permisos. En tableta, a la izquierda.
- Marcador (TN-6): Empezar/Parar/Seguir/Finalizar abajo a la izquierda y Deshacer siempre abajo a la derecha; el reloj parado se toca para ajustarlo (−10/−1/+1/+10 y «Hecho»); Finalizar pide confirmar quién gana; «Cancelar combate» en el «…» de arriba.
- Pruebas del Trofeo de Navidad (#220): Ajustes > Pruebas para crearlas (tiempo, límite, acciones, bloqueos, desempates) y elegir las de cada categoría en orden; el tapiz pasa de prueba al acabar sus grupos; marcador rediseñado como el boceto (tema del dispositivo; prueba y combate en la banda; club y descanso de cada luchador; reloj en medio con su nota; «¿qué ha hecho?» y el porqué de cada punto; candado con lo que falta; «Reiniciar»; avisos a un toque; pie con lo último y Deshacer/Corregir; «Siguiente combate» al acabar); «Clasificación» en cada grupo con el desempate del árbitro. Las categorías nuevas admiten grupos de 3 a 5.
- Mi cuenta y Ajustes de la app por páginas: un índice con lo que guarda cada fila y su página aparte (en el ordenador, el índice a la izquierda). Idioma, apariencia y tamaño del texto rediseñados.
- Ajustes de la app: tamaño del texto y «Más contraste», cuántos finalizados ver en Mis eventos, y en marcador y tapiz campana, vibrar al acabar y pantalla encendida. Se guardan en cada dispositivo.
- El menú de la cuenta dice quién está dentro y separa «Mi cuenta» (email, acceso, perfiles, tus datos, textos legales) de «Ajustes de la app» (idioma, apariencia, licencias y versión). «Automático» pasa a llamarse «Sistema».
- Mis eventos rediseñado: «En curso», «Próximos» y «Finalizados»; fases de la liga en una fila deslizable que abre cada una; un botón según lo que haces en el evento (o «Entrar al evento» si haces varias cosas); «Nuevo evento» solo para clubes y entidades.
- Los rechazos del servidor (fecha bloqueada, categoría en uso, reglamento que no es PDF…) dicen el motivo concreto en tu idioma, en vez de «No se pudo guardar» (#207).
- La pestaña del panel del club va en la dirección (`…/club/mats`): recargar la web o volver de otra pantalla abre la misma pestaña (#207).
- Registro, «Revisa tu email», contraseña olvidada, nueva contraseña, enlace caducado y entrar con QR rediseñados: tipo de cuenta en desplegable, requisitos de contraseña que se marcan al escribir, aviso de cuántas cosas faltan y textos más claros.
- Textos legales rediseñados: resumen al principio, índice «En esta página», letra más grande, tablas legibles en el móvil y la versión como fecha. «Han cambiado los textos» marca lo que ya has leído y nombra los textos que aceptas.
- Pantalla de entrada (y las demás sin sesión) rediseñada: sin barra, título y textos más claros, pie legal ordenado y la versión aparte; mejoras de accesibilidad (#204).
- Cuentas de soporte: el superadmin las activa en la ficha del usuario; solo ellas (y debug) ven Conexión, ahora al final de Ajustes (#203).
- Debug: pantalla «Cambios» con esta lista y un buscador por palabras (app: menú de la cuenta; admin: pestaña) (#201).
- Si cambian los términos o la privacidad, quien los aceptó debe aceptarlos de nuevo al entrar (#199).
- Al salir una versión nueva, la web y el admin avisan y obligan a actualizar (esperan si hay acciones sin enviar) (#200).
- Exportar a medida: elegir datos, columnas, orden, filtros, «Separar por», CSV, Excel o PDF, con vista previa (#186, #188, #191).
- Exportar: permiso «Descargar datos personales» y opción «Para publicar» (nombre e inicial del apellido) (#195).
- Exportar: auditoría de cada descarga con datos personales, en Configuración → Personal (#196).
- Acceso por QR con usuario y contraseña; pasa a la fase siguiente con su tapiz; aviso al sustituir a otro árbitro (#172).
- Árbitro por QR que pierde la sesión: vuelve a entrar solo con la contraseña (#173, #193).
- Grupos de cualquier tamaño dentro del rango de la categoría y vuelta opcional (#174, #175).
- Grupos por tapiz: tablero y mover grupos arrastrando; permiso «Mover grupos entre tapices» (#176).
- Marcador del árbitro: cada +N con su −N y la sumisión como botón propio (#177).
- Ajustes: diferencia de superioridad y sin límite de puntos (#165).
- Deportes como plantillas en la base de datos (#178).
- El permiso «Participantes» también importa listas y ve las categorías (#192).
- Repaso de diseño de grupos por tapiz, tamaños de grupo y entrada por QR (#193).

### Arreglos
- Pantallas sin sesión: «Crear una cuenta», «Entrar» y los demás botones secundarios vuelven a ser compactos junto a su pregunta, como en el diseño; bajan debajo solo si no caben.
- Entrar: el formulario queda centrado en vertical, el pie legal cabe en una fila en el móvil y los errores salen como aviso bajo el título (también en el resto de formularios).
- Recargar la pantalla de entrada ya no repite «login?from=» en la dirección; recargar el registro se queda en el registro (#202).
- Puerta legal: sin `PRIVACY_CONTACT_EMAIL` el servidor no deja empezar ni crear una fase, y la app dice por qué (#198).
- Un tapiz sin árbitro admite grupos (#169).
- Ajustes se guardan con un botón y preguntan antes de salir (#170).
- Subir el PDF del reglamento en la web avisa de cómo fue (#171).
- La sesión no se cierra si se pierde la respuesta de una renovación (#179).
- Ningún combate empieza ni se reabre en una fase ya terminada (#183).
- Doble entrada por QR a la vez (#182).

### Interno
- Batería del servidor: matriz de permisos, día completo de torneo, concurrencia, ataques y migración (#180-#184, #187, #190).
- CI: en PR a `development`, solo los tests de los módulos tocados (#185).
- Limpieza L1: piezas y textos comunes en `brackety_core`, índices de claves foráneas (#194).
- Debug numera cada compilación y `deploy.sh` dice cuál ha desplegado; este archivo (#197).

## 0.8.2 y anteriores
En las etiquetas de GitHub (`v0.8.2`, `v0.8.1`, `v0.8.0`…) y en `docs/estado.md`.
