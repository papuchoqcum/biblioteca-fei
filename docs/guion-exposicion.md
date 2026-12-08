# Guion de exposición — Biblioteca FEI

**Para:** Luis Antonio Cárdenas Martínez · **Duración objetivo:** ~7 min de los 15 del equipo
**Fecha:** 8 de diciembre de 2026

> Léelo una vez entero. Después memoriza sólo la **sección 2** (los números) y la
> **sección 6** (las preguntas). Lo demás ya lo sabes, sólo necesitas el orden.

---

## 1. El proyecto en 30 segundos

> "Hicimos la base de datos del sistema de préstamos de la Biblioteca de la FEI.
> El problema real es que la biblioteca presta siete tipos de recurso con
> políticas distintas —un libro de literatura 45 días, un recurso electrónico 7—
> y todo eso se controla a mano. Nosotros lo modelamos, lo normalizamos hasta
> 4FN y lo implementamos en SQL Server dentro de Docker, de manera que la fecha
> límite de un préstamo y el monto de una multa **no se capturan: se calculan**
> a partir de la política registrada. Toda la operación pasa por procedimientos
> almacenados, y encima de eso montamos el control de accesos por roles."

Esa es la tesis. **Si sólo te acuerdas de una frase, que sea "no se capturan: se
calculan".** Todo lo demás cuelga de ahí.

---

## 2. Números que te tienes que saber de memoria

| Cosa | Número |
| --- | ---: |
| Tablas | **19** |
| Atributos | **76** |
| Restricciones con nombre | **73** (19 PK, 20 FK, 18 CHECK, 13 UNIQUE, 3 DEFAULT) |
| Procedimientos almacenados | **15** (los 13 del profe + 2 nuestros) |
| Roles / usuarios de BD | **3 / 3** |
| Personas cargadas | **18** (13 estudiantes + 5 docentes) |
| Obras / ejemplares | **5 / 5** |
| Folios de préstamo | **9** |
| Renglones de detalle | **10** (uno más que folios: el folio 6 lleva 2 ejemplares) |
| Ejemplares alcanzados por el `GETDATE()` masivo | **5** |
| Sanciones | **5**, suman **$22.00** |
| Celdas de notebook ejecutadas | **79** (23 + 17 + 39), **0 fallos** |
| Páginas del reporte final | **22** |
| Renglones del reporte 1 | **18** (9 con préstamo, 9 sin ninguno) |

**Las 5 multas, por si pregunta el desglose:** $7 (Gael, folio 6), $6 (Ivonne,
folio 7), $4 (Jonathan, folio 2 — congelada porque ya devolvió), $3 (profa.
Cerdán, folio 8), $2 (Ana Maylin, folio 9).

---

## 3. Lo que hicimos nosotros (tú y la parte de IA que dirigiste)

Esto es el detalle. En la exposición no lo dices todo; lo necesitas para las
preguntas.

### 3.1 Fase 1 — Modelado (5 pts)

| Qué | Cómo se hizo |
| --- | --- |
| **Diagrama de Chen** (`diagrama-chen.png`) | Notación completa: rectángulos, rombos, elipses, dos triángulos `d` de especialización disjunta y **un recuadro de agregación**. Dibujado en draw.io y exportado a PNG con el CLI. |
| **Modelo relacional 4FN** (`modelo-relacional-normalizado.png`) | **No se dibujó a mano.** Se escribió un script que lee el catálogo del sistema (`sys.tables`, `sys.columns`, `sys.foreign_keys`, `sys.key_constraints`, `sys.check_constraints`) de la base ya construida, vuelca el esquema a JSON y genera el `.drawio`. **Por eso el diagrama no puede contradecir al DDL.** |
| **Modelo relacional inicial** | El `.drawio` del equipo, exportado a PNG, para poder mostrar el antes y el después. |
| **Diccionario de datos** (`.xlsx`, 5 hojas) | Generado del mismo JSON del catálogo: portada, 76 columnas, tablas, 20 relaciones FK y restricciones. |
| **Matriz de requerimientos** (`.pdf`, 3 pág.) | Se tomó la matriz del equipo (REQ-01…REQ-12) y se le añadieron dos columnas: *dónde quedó implementado* y *cómo se verifica*. Más RF-01…RF-10 derivados. |
| **Reglas de negocio** (`.pdf`, 2 pág.) | RN-01…RN-17, cada una con **quién la hace cumplir**: una restricción, un procedimiento o un proceso manual. |

**La decisión que hay que saber defender:** el diagrama del equipo usaba nombres
en singular (`Autor`, `CD`, `DetallePrestamo`) y eso viola la nomenclatura
obligatoria del README (Plural PascalCase), y además no tenía `TiposUsuario`.
En lugar de corregir el dibujo a mano y arriesgarnos a que no cuadrara,
generamos el diagrama normalizado desde la base real.

### 3.2 Fase 2 — DDL (2 pts)

19 tablas, 73 restricciones, **todas con nombre explícito** y con prefijo
(`PK_`, `FK_`, `UQ_`, `CK_`, `DF_`). Nomenclatura institucional sin excepciones:
tablas Plural PascalCase, atributos camelCase, foráneas con sufijo `_FK`.

Corre en SQL Server 2022 Developer Edition dentro de un contenedor Docker
llamado `sql_server_fei`.

### 3.3 Fase 3 — DML vía procedimientos (12 pts)

**No hay un solo `INSERT` suelto en toda la entrega.** 15 procedimientos:

- `spi_catalogos` (**nuestro**) — siembra los 7 tipos de recurso con su política.
- `spi_obra_generica` (**nuestro**) — la lógica compartida por las 6 altas de
  acervo, para no escribirla seis veces.
- `spi_libros`, `spi_recursos_electronicos`, `spi_material_complementario`,
  `spi_videos`, `spi_libros_referencia`, `spi_libros_literatura` — altas de acervo.
- `spi_usuarios` — alta de estudiantes y docentes.
- `spi_prestamos` — registra el folio y **calcula la fecha límite**.
- `spa_fecha_prestamo` — devoluciones y **actualización masiva con `GETDATE()`**.
- `spi_sanciones` — **calcula** el monto de la multa y la registra.

**Patrón común en los 15:** `SET NOCOUNT ON`, `SET XACT_ABORT ON`, validación de
parámetros *antes* de abrir la transacción, `THROW` con códigos propios
(50001–50053), `TRY/CATCH` con `ROLLBACK`, `MERGE` donde debe ser idempotente, y
`CREATE OR ALTER` en todos para poder reejecutar el script sin romper nada.

**Los datos son reales y así se declara:**

| Bloque | Fuente | Naturaleza |
| --- | --- | --- |
| 7 políticas de circulación | `Politicas_de_Circulacion.xlsx` de la biblioteca | Real |
| 13 estudiantes + 5 docentes | Formulario de entrevistas del equipo | Real, con consentimiento |
| 5 obras / 5 ejemplares | Inventario de tesis digitalizadas en CD | Real |
| 9 folios y 5 sanciones | Construidos por nosotros | **Simulados** sobre personas y ejemplares reales |

**Por qué los préstamos son simulados:** los préstamos reales que conseguimos son
de agosto y septiembre, fuera de la ventana 15-nov a 15-dic que pide el
enunciado. En vez de inventar acervo o forzar fechas, construimos la circulación
sobre personas y ejemplares verdaderos **y lo decimos**. Eso es lo defendible.

**La limpieza de datos también cuenta:** las matrículas venían con una `z`
inicial que en realidad es prefijo del correo, un correo traía coma en lugar de
punto (`uv,mx`) y otro venía sin dominio. Los teléfonos **no se cargaron**: el
modelo no los necesita y el repositorio es público.

**Cómo se llegó a exactamente 5 actualizaciones y 5 sanciones:** no inventando
acervo, sino **diseñando dos rondas de circulación sobre los mismos 5 ejemplares
reales**. Primera ronda del 16 al 21 de noviembre, segunda del 24 al 29. Así hay
devoluciones a tiempo, una devolución tardía, y cinco ejemplares que siguen
fuera al día de hoy.

### 3.4 Fase 4 — DQL: los 3 reportes (8 pts)

Los tres son procedimientos parametrizados y cada uno devuelve **varios
conjuntos de resultados** (resumen, detalle, totales). Se probó cada uno sin
filtros y en su caso frontera.

1. **`sps_reporte_prestamos_usuario`** — quién pidió qué, cuánto y qué trae
   pendiente. Usa `LEFT JOIN` para que **también salgan los usuarios sin
   préstamos**, y `HAVING` para el parámetro `@minPrestamos`.
2. **`sps_reporte_circulacion`** — qué se mueve y qué no, por tipo de recurso y
   por clasificación. Aquí se paga la normalización: la disponibilidad **se
   cuenta**, no está guardada.
3. **`sps_reporte_adeudos_alumnos`** — quién debe cuánto y por qué.

### 3.5 Fase 5 — Seguridad DCL (2 pts)

Tres roles y tres usuarios con privilegio mínimo. **Ningún permiso sobre tablas:
sólo `EXECUTE` sobre los procedimientos que a cada perfil le tocan.** Eso es
consecuencia directa de haber canalizado todo por procedimientos.

Los usuarios se crearon `WITHOUT LOGIN` **a propósito**: el README prohíbe subir
credenciales y un `CREATE LOGIN ... WITH PASSWORD` dejaría la contraseña en el
historial de Git para siempre. `EXECUTE AS USER` evalúa los permisos igual que
una sesión real.

Seis pruebas (lo permitido y lo denegado para cada perfil), seis resultados
esperados.

### 3.6 Fase 6 — Reporte final (6 pts)

22 páginas, los 7 apartados del README, con los dos diagramas incrustados y las
salidas reales de los tres reportes tabuladas.

### 3.7 Los dos errores que encontramos (esto vale oro)

Si el profe pregunta "¿qué les costó?", **cuenta esto**, porque demuestra que
leyeron los resultados en vez de confiar en que el código compila:

**Error 1 — el usuario fantasma.** El reporte 1 mostraba usuarios con cero
préstamos pero con *un ejemplar sin devolver*. Causa: el `LEFT JOIN` produce una
fila fantasma donde `fechaDevolucion` es `NULL`, igual que en un préstamo
vigente, así que el `SUM(CASE WHEN fechaDevolucion IS NULL...)` la contaba.
Arreglo: añadir la guarda `dp.idNumeroRecurso_FK IS NOT NULL` dentro del `SUM`.

**Error 2 — el filtro a medias.** En el reporte 3, el parámetro `@adeudoMinimo`
sólo se estaba aplicando al primer conjunto de resultados. Con `@adeudoMinimo =
5.00` el resumen decía 2 estudiantes, pero el detalle seguía listando las 5
sanciones y los totales decían $19. Arreglo: resolver el filtro **una sola vez**
en una tabla temporal `#Alcanzados` y hacer `INNER JOIN` con ella en los tres
conjuntos. Ahora: 2 / 2 / $13.00 / promedio $6.50.

Los dos **sólo aparecieron leyendo la salida y preguntándonos si tenía sentido.**
Ninguna revisión del código los habría encontrado.

---

## 4. Lo que hizo el equipo

Dilo con generosidad y con precisión; no te cuelgues medallas ajenas ni te
quedes corto con las tuyas.

| Aportación | Quién / dónde está |
| --- | --- |
| **El diagrama entidad-relación original** (`BibliotecaFEIRelacion.drawio`, con su versión normalizada `_FN`) | Trabajo del equipo. Es el punto de partida del modelo y el que usamos como "modelo inicial" para mostrar el antes y el después. |
| **El análisis crítico de normalización** | Documento del equipo. Argumenta la llave compuesta de `DetallePrestamo` por 2FN y la extracción de `Editorial` y `Carrera` por 3FN. **Coincide exactamente con lo implementado**, y eso es un punto fuerte: el análisis teórico y el código dicen lo mismo. |
| **La matriz de requerimientos** (REQ-01 a REQ-12) | Del equipo. Nosotros le añadimos las columnas de implementación y verificación. |
| **Las políticas de circulación reales** (`Politicas_de_Circulacion.xlsx`) | Las consiguió el equipo en la biblioteca. **Es la fuente de los 7 tipos de recurso y de todas las políticas que el sistema calcula.** Sin eso el proyecto no tendría datos verídicos. |
| **El inventario del acervo** (`Prestamos.xlsx`, las tesis en CD) | Del equipo. Es todo el acervo real cargado. |
| **Las entrevistas** (13 estudiantes y los docentes) | Las aplicó el equipo con el formulario "Respuestas proyecto BD 1.1". Son las 18 personas de la base. |
| **La hoja de cardinalidades** | Del equipo. De ahí salen las reglas 1:1, 1:N y M:N que implementamos. |
| **La organización del Drive y del repositorio** | Del equipo. |

**La frase para decirlo en voz alta:**

> "El modelo conceptual, la matriz de requerimientos, el análisis de
> normalización y —lo más importante— **todos los datos reales** vienen del
> trabajo de campo del equipo: ellos consiguieron las políticas de la
> biblioteca, el inventario y las entrevistas. Mi parte fue llevar eso a la base
> de datos: el DDL, los quince procedimientos, los tres reportes, la seguridad y
> la evidencia ejecutable."

---

## 5. Guion de 7 minutos

### 0:00 – 0:40 · El problema (no empieces por las tablas)
> "La biblioteca de la FEI presta siete tipos de recurso con políticas
> distintas: literatura 45 días, recurso electrónico 7 días, consulta 7 días
> pero con multa del doble. Hoy todo eso se lleva a mano, y por eso preguntas
> como *¿qué está fuera?* o *¿quién debe cuánto?* obligan a revisar registro por
> registro."

### 0:40 – 1:40 · La idea central
> "Nuestra decisión de diseño fue meter esas políticas en una tabla,
> `TiposRecurso`. A partir de ahí, la fecha límite de un préstamo y el monto de
> una multa dejaron de ser datos que alguien captura y pasaron a ser valores que
> el sistema calcula. Si mañana la biblioteca cambia el plazo de literatura de 45
> a 60 días, es un `UPDATE` de una fila, no tocar el código."

*(Si puedes, muestra la tabla de las 7 políticas. Es la diapositiva más útil.)*

### 1:40 – 3:00 · El modelo
> "El modelo conceptual está en notación de Chen y tiene una **agregación**, que
> es la parte que más nos costó entender: una sanción no nace del préstamo por sí
> solo ni del ejemplar por sí solo, sino del hecho completo de haber prestado
> esos ejemplares en ese folio. Por eso el recuadro punteado encierra a
> Préstamos, la relación *incluye* y Ejemplares, y de ahí sale *genera* hacia
> Sanciones."
>
> "El relacional quedó normalizado hasta 4FN: 19 tablas, 76 atributos, 73
> restricciones con nombre. La relación muchos-a-muchos entre préstamos y
> ejemplares se resolvió con la tabla puente `DetallesPrestamos`, con llave
> primaria compuesta, y en los datos hay un folio con dos ejemplares justo para
> demostrarlo."
>
> "Un detalle de normalización del que estamos orgullosos: quitamos de
> `Materiales` los campos de copias disponibles y prestadas. Son datos
> derivables contando ejemplares; guardarlos duplica información. El reporte de
> circulación los calcula."

*(Muestra el diagrama relacional. Señala la tabla puente con el dedo.)*

### 3:00 – 4:30 · La implementación
> "Toda la operación pasa por procedimientos almacenados: son quince, los trece
> de la estructura del profesor más dos nuestros, uno que siembra los catálogos
> y otro con la lógica compartida de las altas. No hay un solo `INSERT` suelto
> en la entrega."
>
> "Los tres que importan: `spi_prestamos`, que calcula la fecha límite leyendo
> la política del tipo de recurso; `spa_fecha_prestamo`, que hace la
> actualización masiva con `GETDATE()` y marcó cinco ejemplares vencidos de una
> sola pasada; y `spi_sanciones`, que calcula el monto de la multa. Las cinco
> sanciones suman veintidós pesos y ningún monto se escribió a mano."
>
> "Todos tienen el mismo patrón defensivo: validación antes de abrir la
> transacción, `THROW` con códigos de error propios, `TRY/CATCH` con `ROLLBACK`
> y `XACT_ABORT`."

### 4:30 – 5:40 · Los reportes y la seguridad
> "Los tres reportes son procedimientos parametrizados y cada uno devuelve
> varios conjuntos: resumen, detalle y totales. Los probamos sin filtros y en el
> caso frontera de cada parámetro."
>
> "En seguridad hicimos tres roles y tres usuarios, y aquí se nota el beneficio
> de haber canalizado todo por procedimientos: **ningún usuario tiene permisos
> sobre tablas**, sólo `EXECUTE` sobre los procedimientos que le tocan. Los
> creamos sin contraseña, con `WITHOUT LOGIN`, porque el enunciado prohíbe subir
> credenciales y un `CREATE LOGIN WITH PASSWORD` dejaría la contraseña en el
> historial de Git para siempre. `EXECUTE AS USER` evalúa los permisos
> exactamente igual."

### 5:40 – 6:40 · Lo que salió mal (tu mejor minuto)
> "Quiero contarles dos errores que encontramos, porque fue de lo que más
> aprendimos. El primero: el reporte de préstamos mostraba usuarios con cero
> préstamos pero con un ejemplar sin devolver. Era el `LEFT JOIN`: la fila
> fantasma tiene la fecha de devolución nula igual que un préstamo vigente, y el
> `SUM` la contaba."
>
> "El segundo: en el reporte de adeudos, el filtro de monto mínimo sólo se
> estaba aplicando al primer conjunto de resultados, así que el resumen decía
> dos estudiantes y el detalle seguía mostrando cinco sanciones. Lo resolvimos
> calculando el filtro una sola vez en una tabla temporal y uniéndola a los tres
> conjuntos."
>
> "Los dos aparecieron leyendo la salida, no revisando el código. Esa fue la
> lección."

### 6:40 – 7:00 · Cierre honesto
> "Una aclaración: las personas y el acervo son reales, con entrevistas y con el
> inventario de la biblioteca. Los préstamos del 15 de noviembre al 15 de
> diciembre los construimos nosotros, porque los préstamos reales que
> conseguimos son de agosto y septiembre, fuera de la ventana. Lo decimos
> abiertamente y está documentado en el reporte."

---

## 6. Banco de preguntas (lo que puede preguntar al azar)

**P: ¿Qué es una agregación y por qué la usaron?**
R: Es tratar una relación completa como si fuera una entidad, para poder
relacionarla con otra. Aquí la sanción no depende del préstamo solo ni del
ejemplar solo, sino del hecho de haberlos prestado juntos en ese folio. Por eso
`Sanciones.idFolioPrestamo_FK` apunta al folio.

**P: ¿Hasta qué forma normal llegaron y cómo lo prueban?**
R: Hasta 4FN. 1FN: los autores no son una lista en `Materiales`, están en
`Autores` con la puente `MaterialesAutores`. 2FN: los atributos de la relación
préstamo-ejemplar dependen de la pareja completa, de ahí `DetallesPrestamos` con
llave compuesta. 3FN: sacamos `Editoriales`, `Carreras` y `TiposRecurso` porque
eran dependencias transitivas. 4FN: las dos dependencias multivaluadas
—material-autor y préstamo-ejemplar— viven cada una en su propia tabla puente.

**P: ¿Por qué quitaron los campos de copias disponibles?**
R: Porque son derivables contando `Ejemplares`. Guardarlos duplica información y
abre anomalías de actualización: si alguien agrega un ejemplar y se le olvida
subir el contador, el dato queda mintiendo. El reporte 2 los calcula.

**P: ¿Cómo resolvieron la relación muchos a muchos?**
R: Tabla puente `DetallesPrestamos`, con llave primaria compuesta
(`idFolioPrestamo_FK`, `idNumeroRecurso_FK`). El folio 6 del poblado lleva dos
ejemplares precisamente para demostrarlo.

**P: ¿Cómo garantizan que un préstamo no se sancione dos veces?**
R: Con la restricción `UQ_Sanciones_idFolioPrestamo_FK`. No es una validación de
la aplicación: es el motor el que lo impide, y está probado en el notebook 3.

**P: Muéstreme dónde está la actualización masiva con `GETDATE()`.**
R: En `spa_fecha_prestamo`. Un solo `UPDATE` que recorre todos los ejemplares no
devueltos, compara la fecha límite con `CAST(GETDATE() AS DATE)` y marca los
vencidos con los días de atraso ya calculados. Alcanzó 5 filas, que se verifican
con `@@ROWCOUNT`.

**P: ¿Por qué sólo 5 ejemplares y no todos?**
R: Porque los demás o se devolvieron a tiempo, o ya tenían su estatus
definitivo. Que no los tocara es exactamente lo que debe pasar.

**P: El reporte de adeudos dice 4 sanciones y $19, pero ustedes dijeron 5 y $22.**
R: Correcto, y es a propósito. La quinta sanción, de $3, es de una docente. El
reporte es de adeudos **de estudiantes**, por eso lleva un `INNER JOIN
Estudiantes`. Si quiere ver las cinco, están en la tabla `Sanciones` y en el
notebook 1.

**P: ¿Por qué el reporte de circulación muestra seis tipos en ceros?**
R: Porque el acervo cargado es el inventario real de tesis digitalizadas en CD,
y todas son de tipo "Electro". Los ceros son la foto fiel del inventario. El
reporte parte de `TiposRecurso` con `LEFT JOIN` justamente para poder decir "de
este tipo no hay nada", que es información útil en un inventario.

**P: ¿Por qué hay un `NULL` en el porcentaje de circulación?**
R: Por el `NULLIF` que evita la división entre cero cuando un tipo no tiene
ejemplares. Preferimos `NULL` a un cero falso.

**P: ¿Los usuarios de base de datos tienen contraseña?**
R: No, se crearon con `WITHOUT LOGIN`. Fue deliberado: el enunciado prohíbe
subir credenciales y un `CREATE LOGIN WITH PASSWORD` dejaría la contraseña en el
historial de Git para siempre. Con `EXECUTE AS USER` la evaluación de permisos
es idéntica a la de una sesión real, y no hay nada que filtrar.

**P: ¿Qué permisos tiene cada rol?**
R: Ninguno sobre tablas. Sólo `EXECUTE`: `usrBiblioteca` sobre las altas,
préstamos, devoluciones, sanciones y los tres reportes; `usrAlumno` y
`usrDocente` sólo sobre los reportes de préstamos y de circulación. Probamos lo
permitido y lo denegado para los tres.

**P: ¿Los datos son reales?**
R: Las personas y el acervo sí: 18 personas entrevistadas con su consentimiento
y el inventario de la biblioteca. Los préstamos del periodo los construimos
nosotros, porque los préstamos reales que conseguimos son de agosto y
septiembre, fuera de la ventana del enunciado. Está documentado en el reporte.

**P: Un docente aparece con `SIN-DATO` en el número de personal. ¿Por qué?**
R: Porque no lo conseguimos y es la llave primaria de `Profesores`, así que no
podía ir vacía. En vez de inventar un número lo marcamos con un valor que se
distingue a simple vista de un dato real. Preferimos un hueco visible a un dato
falso que parezca verdadero.

**P: ¿Por qué las matrículas no llevan la `z` inicial?**
R: Porque la `z` es prefijo del correo institucional
(`zs25014308@estudiantes.uv.mx`), no de la matrícula. En `Estudiantes.matricula`
va `S25014308`. Fue parte de la limpieza de datos: venían mezcladas.

**P: ¿Por qué hay procedimientos `00a` y `00b` que no están en la numeración?**
R: Son adiciones nuestras. `00a` siembra los catálogos y `00b` tiene la lógica
compartida de las seis altas de acervo, para no repetirla seis veces. Los trece
oficiales siguen existiendo y son los que se invocan desde los notebooks.

**P: ¿Qué pasa si corro el poblado dos veces?**
R: No duplica nada. Los procedimientos usan `MERGE` donde deben ser idempotentes
y todos están escritos con `CREATE OR ALTER`.

**P: ¿Cómo manejan los errores?**
R: `SET XACT_ABORT ON`, validación de parámetros antes de abrir la transacción,
`THROW` con códigos propios del rango 50001 a 50053 para poder distinguirlos, y
`TRY/CATCH` con `ROLLBACK`. El notebook 3 tiene 39 celdas que comprueban que
cada restricción **rechaza** lo que debe rechazar.

**P: ¿Por qué no hay un `spi_tesis`?**
R: Es una duda que queríamos plantearle. Las políticas de la biblioteca tienen 7
tipos de préstamo pero el repositorio base trae 6 procedimientos de alta. Las
tesis las registramos con `spi_recursos_electronicos`, que es como están en la
realidad —digitalizadas en CD— y además dejan su ficha en la tabla `Tesis`.

**P: ¿Cuál fue el mayor reto?**
R: Entender la agregación en el modelo conceptual, y descubrir que los dos
errores reales del proyecto no se veían en el código sino en los resultados.
*(Y aquí cuentas los dos errores de la sección 3.7.)*

---

## 7. Dos cosas que NO debes hacer

1. **No digas que los préstamos son reales.** Di que las personas y el acervo son
   reales y que la circulación se construyó sobre ellos. Si te agarra en una
   mentira pequeña, pone en duda todo lo demás.
2. **No leas la pantalla.** Los números de la sección 2 van de memoria; el resto
   lo vas señalando en los diagramas.

---

## 8. Requisitos cumplidos (contra el README)

| # | Requisito del enunciado | Estado | Dónde se comprueba |
| --- | --- | --- | --- |
| **F1** | Matriz de requerimientos | ✅ | `01_modelado/matriz-requerimientos.pdf` |
| **F1** | Reglas de negocio documentadas | ✅ | `01_modelado/reglas-negocio.pdf` (RN-01…RN-17) |
| **F1** | Diagrama de Chen | ✅ | `01_modelado/diagrama-chen.png`, con agregación |
| **F1** | Modelo relacional normalizado a 4FN | ✅ | `01_modelado/modelo-relacional-normalizado.png` |
| **F1** | Relaciones 1:N y N:M con tablas puente | ✅ | `DetallesPrestamos`, `MaterialesAutores` |
| **F1** | Diccionario de datos | ✅ | `01_modelado/diccionario-datos.xlsx`, 5 hojas |
| **F2** | Creación de base de datos y tablas | ✅ | `02_programmability/01_ddl/` — 19 tablas |
| **F2** | Nomenclatura Plural PascalCase | ✅ | las 19 tablas |
| **F2** | Atributos en camelCase | ✅ | los 76 atributos |
| **F2** | Llaves foráneas con sufijo `_FK` | ✅ | las 20 FK |
| **F2** | Restricciones con nombre | ✅ | 73 (19 PK, 20 FK, 18 CHECK, 13 UNIQUE, 3 DEFAULT) |
| **F3** | Recursos del acervo verídicos | ✅ parcial | 5 obras reales (tesis en CD). Los otros 6 tipos siguen vacíos: no se inventó nada |
| **F3** | Entrevistas a 10 estudiantes ajenos al equipo | ✅ | 13 estudiantes cargados |
| **F3** | Entrevistas a 5 maestros | ✅ | 5 docentes cargados |
| **F3** | Préstamos del 15-nov al 15-dic 2026 | ✅ | 9 folios del 16 al 29 de noviembre |
| **F3** | Inserciones mediante procedimientos | ✅ | 11 `spi_`, ningún `INSERT` suelto |
| **F3** | Actualización con `GETDATE()` vía SP | ✅ | `spa_fecha_prestamo`, 5 filas afectadas |
| **F3** | Sanciones mediante SP | ✅ | `spi_sanciones`, 5 sanciones, $22.00 calculados |
| **F4** | Reporte 1: historial y conteo por usuario | ✅ | `sps_reporte_prestamos_usuario` |
| **F4** | Reporte 2: circulación e inventario por clasificación | ✅ | `sps_reporte_circulacion` |
| **F4** | Reporte 3: auditoría y adeudos de estudiantes | ✅ | `sps_reporte_adeudos_alumnos` |
| **F4** | Reportes como procedimientos almacenados | ✅ | los tres, parametrizados |
| **F5** | Usuarios y roles de base de datos | ✅ | 3 roles, 3 usuarios |
| **F5** | Control de permisos | ✅ | sólo `EXECUTE`, ninguno sobre tablas |
| **F5** | Pruebas de lo permitido y lo denegado | ✅ | 6 pruebas, 6 resultados esperados |
| **F6** | Portada institucional | ✅ | logos oficiales de UV y FEI, los 5 integrantes, docente, grupo y fecha |
| **F6** | Introducción y justificación | ✅ | reporte §1 |
| **F6** | Ingeniería y modelado (resumen técnico) | ✅ | reporte §2 |
| **F6** | Implementación DDL/DML/SP | ✅ | reporte §3 |
| **F6** | Consultas analíticas con código y resultados | ✅ | reporte §4 |
| **F6** | Evidencias: notebooks con outputs | ✅ | los 3, 79 celdas, 0 fallos |
| **F6** | Evidencias: capturas de Docker y VS Code | ✅ | figuras 18 y 19 del reporte |
| **F6** | Conclusiones grupales | ✅ | reporte §7.1 y §7.2 |
| **F6** | Conclusiones individuales | ⚠️ 3 de 5 | faltan Sair y Santiago |
| **Gral.** | Control de versiones con Git | ✅ | repositorio con historial |
| **Gral.** | Sin contraseñas ni credenciales en el repo | ✅ | usuarios `WITHOUT LOGIN`; `.env` **nunca** se subió al repo |
| **Gral.** | Procedencia de los datos documentada | ✅ | reporte §3.2 y `docs/estado-del-proyecto.md` |
| **Gral.** | Datos identificables acordados | ✅ | sin teléfonos; nombres y correos con consentimiento |

**Cuenta final: 36 requisitos completos de 38.** Los dos que no están al 100 %:

- **El acervo** sigue en 5 obras reales (tesis en CD). Los otros 6 tipos están en
  cero porque no se inventó nada, y eso se defiende: el reporte 2 muestra los
  ceros como la foto fiel del inventario.
- **Las conclusiones individuales** van 3 de 5: faltan las de Sair y Santiago.
