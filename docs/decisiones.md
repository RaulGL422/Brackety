# Decisiones

Formato: fecha · decisión · motivo. Las nuevas se añaden al final de este archivo; cuando pase de 12.000 caracteres,
lo anterior pasa a un archivo con la fecha de su primera decisión.

Anteriores:
- `decisiones-2026-10.md` y `decisiones-2026-10-b.md`: octubre (stack, arquitectura, reglas base).
- `decisiones-2026-11-01.md`: del 1 al 10 de noviembre (auth, prototipo, Pi).
- `decisiones-2026-11-11.md`: del 11 al 16 de noviembre (F1 y lo que salió de ella).
- `decisiones-2026-11-17.md`: del 17 al 24 de noviembre (modelo de datos, grappling, GR-1 a GR-5, plantillas).
- `decisiones-2026-11-24.md`: del 24 al 30 de noviembre (ramas y CI, sesiones, panel del club, Pi y BD).
- `decisiones-2026-12-01.md`: del 1 al 14 de diciembre (Trofeo de Navidad, encargado, permisos, URLs cortas).

- 2026-12-14 · Plantillas de evento en producción: solo el superadmin importa un paquete (`.brackety` o `.zip`) en la cuenta de un club, con nombre y fecha nuevos y sin personas (inscritos, personal, clubes ni resultados); van ajustes, pruebas, categorías, tapices y reglamentos. Cuenta de soporte con perfil Club por script (`deploy/support-account.sh`) · Raul: reutilizar la configuración de debug; no desde una cuenta de la app porque daría a una sesión robada acceso a todos los clubes.
- 2026-12-15 · Fuera el traspaso de `club1` a la cuenta de la entidad (`f1-handover.sh`) · Raul: ya no hace falta.
- 2026-12-15 · Fuera la guía para pasar los datos de la F1 a producción (y su cesión al club) · Raul: ya no hace falta.
- 2026-12-15 · El superadmin puede finalizar a la fuerza un evento (fase), aunque haya combates en curso o en revisión o no haya empezado; esos combates quedan como están y el club puede reabrirlo · Raul: salida para eventos que se quedan abiertos.
- 2026-12-15 · Pantalla de la liga rehecha, «Ajustes de la liga» aparte, entrega de premios de la liga y ajuste «Premios» configurable (`producto/premios.md`) · Raul, sobre el canvas «Pantalla de la liga · rediseño».
- 2026-12-15 · Podios del ayudante: el orden lo elige el club en el ajuste «Premios», sin filtro por prueba (`producto/premios.md`) · Raul: el ayudante solo entrega.
- 2026-12-18 · En toda lista de combates, los puntos van junto al nombre de cada lado (rojo arriba, azul abajo) y el ganador lleva «Gana» con copa y negrita; el perdedor no se atenúa. El ganador lo da el servidor (empate decidido, descalificación) · Raul, sobre el canvas «Quién gana cada combate».
- 2026-12-18 · Clasificación del encargado: los grupos acabados siguen en «Acabados (n)» plegado, y cada uno se despliega en el sitio con su tabla; los desempates decididos se marcan · Raul, sobre el canvas «Clasificación del tapiz: grupos acabados».
- 2026-12-18 · Las advertencias y la descalificación se pueden poner con el tiempo acabado, mientras el combate no se cierra, en todas las pruebas · Raul: una conducta tras el final se sanciona siempre.
- 2026-12-18 · Premios de la liga: se mantiene «con empate sin decidir no se entrega» (hoy el empate comparte medalla) y el premio general queda para más adelante (`producto/premios.md`) · Raul.
- 2026-12-18 · Advertencias y notas fuera de combate desde «Clasificación»: la advertencia es del grupo y cuenta en el desempate, no da puntos ni descalifica; notas privadas del club y el staff del tapiz (`producto/competicion-2026-12-20.md`, paso 8) · Raul, sobre el canvas «Advertencias fuera de combate».
- 2026-12-18 · Ficha del grupo en «Resultados», Directo y encargado; «Resultados» para ayudantes con Ver/Control/Revisión/Podios en competiciones; el motivo de cada advertencia solo para el club y el encargado del tapiz; la mesa de medallas solo ve las medallas; las advertencias del combate en curso cuentan al acabarlo (`producto/competicion-2026-12-20.md`, paso 9) · Raul, sobre el canvas «Clasificaciones y advertencias en el panel».
- 2026-12-18 · Cambio de prueba: aviso a pantalla completa en el marcador una vez por grupo y prueba (obliga a «Empezar», vibra), banda del marcador sin cambios, Directo sin cambios; Mi tapiz con la prueba de cada categoría y cola en orden de juego con la prueba en cada fila si hay varias categorías · Raul, tras el simulacro (los encargados casi repiten la prueba anterior).
- 2026-12-19 · Rediseño de Ajustes y panel del club aprobado con sus dudas contestadas; va entero en `feat/ajustes-rediseno` en cuatro sesiones independientes salvo «Últimos resultados», que va directo a `development` (`producto/ajustes-rediseno.md`) · Raul.
- 2026-12-19 · Ajustes › Personas: pagado / no pagado solo con la última vez (quién y cuándo), sin historial; la cuenta del club inscrito y la foto del deportista quedan para más adelante (`pendientes-ajustes.md`) · Raul.
- 2026-12-20 · Un documento se comparte con los 7 tipos de ayudante: cada persona es del tipo que coincide con sus permisos (sin contar «Ver»); con permisos propios, de los tipos que cubre del todo; si ninguno y puede ver, «Solo mirar» · propuesto por Claude, Raul por confirmar.
- 2026-12-20 · Un grupo que entra en un tapiz no espera a que el ya empezado acabe (el recomendado pone primero a quien no ha combatido): no se cambia; se avisa en el evento y el encargado elige a mano. · Caso poco probable y cambiar el orden arriesga el algoritmo.
- 2026-12-28 · La API de debug queda fuera de Cloudflare Access; web y admin de debug, dentro · elegido por Raul (propuesta de Claude): los datos son ficticios y con Access la app Android de debug no conectaría.
- 2026-12-28 · nginx sigue en la rama 1.31 (*mainline*), no en la 1.30 (*stable*) · elegido por Raul (propuesta de Claude): funciona, usamos muy poco de nginx y ambas reciben los arreglos de seguridad.
- 2026-12-28 · La imagen de la API vuelve a Java 25 (LTS) y Dependabot no propone mayores de Java · elegido por Raul (propuesta de Claude): la 27 entró en una PR agrupada y los tests corren con la 25.
- 2026-12-29 · Reportes: primero error técnico y evento; los envía cualquiera con sesión, también por QR; correo a `SUPERADMIN_EMAIL` sin lo escrito; se borran un año después de cerrarse (o dos después de enviarse, si no se cierran) y, si el autor borra su cuenta, quedan anónimos · Raul (`modulos/superadmin-reportes.md`).
- 2026-12-29 · Reportes: en la app se llama «Avisar de un problema» y solo está en el menú de cuenta; el superadmin filtra por cada estado; la política de privacidad sube de versión y se acepta de nuevo · aprobado por Raul sobre el boceto.
- 2026-12-29 · Una prueba y las reglas del evento se editan siempre; cada combate guarda las reglas con las que empezó y los cambios valen para los siguientes (`producto/feedback-trofeo.md`) · elegido por Raul (propuesta de Claude): sin ello, un cambio alteraría resultados ya jugados.
- 2026-12-29 · Un grupo hecho espera en «Por enviar» sin tapiz ni combates hasta que se envía, uno a uno o todos, al tapiz elegido o en automático (`producto/feedback-trofeo.md`) · pedido por Raul.
- 2026-12-29 · Superadmin y eventos: bloquear deja solo mirar (tampoco el marcador), borrar quita solo esa fase y se recupera 30 días, corregir cambia nombre, fecha y dueño (de la liga entera); correo al dueño sin el motivo · elegido por Raul (`modulos/superadmin-eventos.md`).
- 2026-12-29 · Bloquear un evento para el reloj del combate en curso, y una liga con una fase bloqueada se puede cerrar y premiar desde otra · Raul (propuesta de Claude): no perder tiempo de combate ni parar la liga por una fase (`modulos/superadmin-eventos.md`).
