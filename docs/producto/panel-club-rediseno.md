# Panel del club: rediseño tras el montaje del Trofeo

**Cerrado** (#250, #253, #261), usado en el Trofeo. El menú y Ajustes cambiaron después (`ajustes-rediseno.md`).

Pedido por Raul (2026-12-07) y aprobado en bloque («todo lo apruebo»). Rama `feat/trofeo-pantallas`. Sistema de diseño: `07-diseno.md` (neutro, tinta, acción violeta; color solo para estados). Referencias: guía de ajustes de Android (agrupar, subpantallas a partir de 15 ajustes, títulos concretos), patrones de importación de CSV (plantilla, validar al subir, error por fila con su arreglo, vista previa antes de guardar) y asistentes por pasos (paso actual visible, errores en su paso, no al final).

## 1. Pestañas
| Antes | Ahora | Para qué |
|---|---|---|
| Directo | **Directo** | Mirar: cómo va el día, qué pasa en cada tapiz, últimos resultados |
| — | **Tapices** | Configurar: encargado, inhabilitar, grupos por tapiz, recuperar un dispositivo |
| Inscripciones | **Inscripciones** | Lista, alta por pasos, importar CSV, exportar |
| Resultados | **Resultados** | Por grupos, por categoría o global; solo exportar a medida |
| Ajustes | **Ajustes** | Agrupado por temas; Descargas y copias pasa aquí |
- Tapices solo para quien tiene `CONTROL` o es el club. Sale de Ajustes «Tapices y encargados».
- Fuera el icono de la barra superior (importar acciones): va a Tapices.

## 2. Franja del evento
- Solo en Directo (en Inscripciones, Resultados y Ajustes no aporta). Antes de comenzar, la lista de comprobación igual que ahora, también solo en Directo.
- En curso: deja de ser una banda gris con un botón pegado a la derecha. Es la cabecera de la tarjeta del día: «En curso desde 20:55» con su icono, y «Finalizar evento» como botón de texto al final de la tarjeta, separado de lo frecuente (regla de lo irreversible).
- Finalizado: misma tarjeta, «Finalizado a las 23:10» y «Reabrir» (solo el club).

## 3. Directo
```
PC                                              Móvil
┌ Día ─────────────────────────────────────┐   ┌ Día ───────────────┐
│ ● En curso desde 20:55                   │   │ ● En curso · 20:55 │
│ 45 de 66 disputados  Fin 22:52  2 de 3   │   │ 45/66   Fin 22:52  │
│ ▓▓▓▓▓▓▓▓▓▓▓▓▓░░░░░            Finalizar  │   │ ▓▓▓▓▓▓░░  Finalizar│
├ Previsión ───────────────────────────────┤   ├ Previsión ─────────┤
│      21:00  21:15  21:30 ... │ahora      │   │ Tapiz 1  fin 22:52 │
│ T1  [G1 4-7 ✓][G2 4-7 ●▓▓▓░░]            │   │  ✓ G1 4-7  21:00–21:40│
│ T2  [G1 8-10 ✓][G2 8-10 ✓]               │   │  ● G2 4-7  21:40–22:52│
│ T3            [G1 11-13 ○ ]              │   │ Tapiz 2  acabado   │
├ Tapices (rejilla) ──────┬────────────────┤   ├ Tapiz 1 (tarjeta) ─┤
│ Tapiz 1  ● EN CURSO     │ Últimos        │   │ ...                │
│ Roja 2 · Azul 0         │ resultados     │   ├ Últimos resultados ┤
│ El duelo 2/3, G2 4-7    │ 22:31 T1 ...   │   └────────────────────┘
└─────────────────────────┴────────────────┘
```
- **Previsión en PC**: el paso de las horas sale del tramo más corto y del total: 5, 10, 15, 30 o 60 min, el menor que deje las etiquetas a ≥ 72 px. Los extremos se redondean a ese paso, no a la hora. Líneas verticales suaves en cada marca, «Ahora» rotulado sobre su línea, filas de 40 px, leyenda con muestras (disputado, en curso, por disputar) en lugar de la frase. Cada tramo: «G2 · 4-7 años» y, en curso, su avance relleno.
- **Previsión en móvil**: no hay eje (solapaba todo). Lista por tapiz: cabecera «Tapiz 1 · acaba 22:52» y una línea por grupo con estado (icono y palabra), grupo, categoría, horas y «12 de 18». Lo disputado se pliega en «3 grupos disputados».
- **Tarjeta del tapiz** (solo mirar): estado, combate en curso con marcador grande y desde qué hora, prueba y grupo, siguiente, encargado (solo su nombre), avance. Acciones: «Revisar» si hay revisión; nada más (inhabilitar y asignar van a Tapices; un tapiz sin encargado enlaza a Tapices).
- «Prueba» solo si el evento tiene varias pruebas (ya es así en el dato; se revisa que no salga vacía).
- **Últimos resultados**: los 8 últimos combates acabados de todos los tapices: hora, tapiz, ganador en negrita, marcador, duración. En PC, columna a la derecha de la rejilla; en móvil, debajo.
- Encargado: el nombre que puso el club; sin nombre, el usuario. Nunca el correo en Directo (lo ven ayudantes).
- Vocabulario: «disputados», no «jugados».

## 4. Tapices
- Arriba: «Mover grupos entre tapices» (pantalla de grupos por tapiz de GR-4).
- Una tarjeta por tapiz: número y estado (En uso, Inhabilitado desde 21:40, Sin encargado); encargado con «Cambiar» (diálogo con la lista, guarda al elegir) y acceso por QR; grupos asignados y avance; «Inhabilitar» o «Habilitar» al final, separado.
- «Añadir tapiz» y «Quitar el último» al pie de la lista.
- Tarjeta «Recuperar un dispositivo sin conexión»: qué es, «Subir archivo del dispositivo» y el resultado en la propia tarjeta (aplicadas, repetidas, a revisión, descartadas).

## 5. Importar acciones de un dispositivo: seguridad
Fallos del formato 3 (sin firma):
1. Quien tiene `DEVICE_IMPORT` puede escribir cualquier acción (puntos, descalificación, fin) en cualquier combate del evento.
2. La columna `actor` se cree si es del personal: se puede atribuir una acción a otro encargado.
3. Un archivo exportado por un encargado se puede editar (marcador) antes de subirlo; nada lo detecta.
4. `at` es libre: acciones fechadas antes de comenzar o en el futuro.
Arreglo (formato 4, firmado):
- Al abrir el tablero con red, el servidor da al dispositivo una clave propia: HMAC-SHA256 de un secreto del servidor con `evento|cuenta`. No se guarda en BD: se recalcula.
- El dispositivo exporta `brackety-offline-ops;4;<cuenta>;<firma>`: firma HMAC del resto del archivo con esa clave.
- El servidor recalcula la clave de esa cuenta, compara en tiempo constante y rechaza si no coincide. El autor de todas las filas es esa cuenta (se ignora `actor`); la cuenta debe poder puntuar en el evento y cada combate debe ser de su tapiz o tener ella `CONTROL`.
- `at` debe caer entre el comienzo del evento (−10 min) y ahora (+10 min): margen para relojes de dispositivo desfasados.
- Formatos 1-3: rechazados («Archivo sin firma: expórtalo otra vez con la app actualizada»).
- `DEVICE_IMPORT` sigue haciendo falta para subirlo.

## 6. Inscripciones
```
PC (lista + detalle)                              Móvil
┌ 60 inscritos  [Buscar...]  [+ Inscribir]  ⋮ ┐   ┌ 60 inscritos      ⋮ ┐
│ (Todos 60)(Sin grupo 16)(Faltan datos 5)    │   │ [Buscar...]         │
│ Categoría ▾  Club ▾                         │   │ (Todos)(Sin grupo)… │
├──────────────────────────┬──────────────────┤   │ AG Alba García      │
│ AG Alba García García    │ Alba García      │   │    10 a · 8-10 años │
│    10 años · 8-10 · Sur  │ 10 años, mujer   │   │    ⚠ sin estatura   │
│ AM Alba Martín Díaz      │ Club Budo Sur    │   │ ...                 │
│ ...                      │ Categoría, grupo │   │           [+ Inscribir]
│                          │ [Editar][Ficha]  │   └─────────────────────┘
│                          │ Borrar inscripción│
└──────────────────────────┴──────────────────┘
```
- Cabecera: número, buscador, acción principal «Inscribir». En «⋮»: Importar desde CSV, Reinscribir (liga) y «Exportar inscripciones» (a medida, `participants`).
- Filtros como chips con su número: Todos, Sin grupo, Faltan datos (medida obligatoria o consentimiento); y desplegables Categoría y Club.
- Fila: iniciales en un cuadrado de tinta, nombre, «10 años · 8-10 años · Club». Solo los avisos que piden actuar, como chip ámbar con icono. Fuera los dos iconos por fila.
- Detalle (panel a la derecha en PC, hoja a pantalla completa en móvil): datos en columnas con etiqueta, «Editar», «Ver combates» y al final, separado y en rojo, «Borrar inscripción» con confirmación con su nombre.
- **Alta por pasos** (diálogo en PC, pantalla completa en móvil): 1 Persona (nombre, apellidos, nacimiento, sexo); 2 Competición (club, estatura y peso si se piden, categoría por edad o a mano, con la categoría que le toca ya calculada); 3 Confirmar (resumen y la casilla obligatoria). Editar usa los mismos pasos, abriendo en el 1 con todo relleno.
- Casilla obligatoria para todos, no solo menores: «La persona inscrita (o su madre, padre o tutor si es menor) conoce la política de privacidad de Brackety y acepta que sus datos se guarden para gestionar el evento». Enlace a la política.

## 7. Importar alumnos desde CSV (sin IA)
- Pantalla propia, 3 pasos visibles: Plantilla → Subir → Revisar.
- Plantilla CSV con `nombre;apellidos;fecha_nacimiento;sexo;estatura_cm;peso_kg;categoria` y una fila de ejemplo. Se lee en el dispositivo: `;` o `,`, con o sin BOM, fechas `dd/mm/aaaa` o `aaaa-mm-dd`, sexo `Mujer/Hombre/M/H/F`, decimales con coma.
- Errores de lectura (cabecera distinta, fila con columnas de más) se dicen con la línea, antes de enviar nada.
- Revisar: las filas pasan por `/check` del servidor (las mismas reglas que hoy) y se ven con su estado; se arreglan, quitan o añaden; «Inscribir 24» solo sin errores.
- Sin IA: ni fotos ni texto pegado. El botón sale siempre. Fuera la lectura con IA del servidor (Raul, 2026-12-09).

## 8. Resultados
- Tres vistas, solo las que tienen sentido: **Por grupos** (finalizados, de los podios: oro, plata y bronces; «empate pendiente del encargado» si lo hay), **Por categoría** (una tarjeta por categoría con los 3 primeros y «Ver los 12»), **Global** (solo liga con clasificación global). Por defecto: competición con grupos → por grupos; liga → por categoría.
- Buscador por nombre en lugar de ordenar por nombre. Fuera el desplegable.
- Una sola acción: «Exportar clasificaciones» (a medida, `standings`).
- Fila: puesto, nombre y su cifra principal con la etiqueta que le toca («4 victorias», «12 puntos»).

## 9. Ajustes
- Índice por temas con título, icono en cuadrado y el valor actual: **Evento** (Datos y reglas, Reglamento), **Competición** (Categorías, Pruebas, Peso y estatura, Motivos de advertencia), **Personas** (Personal, Clubes participantes), **Datos** (Descargas y copias).
- PC: índice fijo de 320 px y la página con su título, una frase de qué es y el contenido a 720 px.
- «Descargas y copias»: exportar a medida, combates, horario, copia completa del evento y traer resultados del pabellón.

## 10. Hecho y pruebas
- Secciones 1-5 y 8-9: #250 y #252. Secciones 6 y 7: #253. «Sin grupo» sale de `GET /participants/groups`.
- Capturas en 360×800, 800×1280 y 1440×900, claro y oscuro, con el escenario `trofeo-navidad`.
- Pendiente de Raul: prueba a mano (`pendientes.md`).
