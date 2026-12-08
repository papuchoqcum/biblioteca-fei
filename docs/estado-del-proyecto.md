# Estado del proyecto — Biblioteca FEI

**Actualizado:** 7 de diciembre de 2026

Este documento dice en qué va el proyecto, qué decisiones se tomaron y por qué,
y exactamente qué falta. Es el punto de partida para quien retome el trabajo.

---

## 1. Resumen: dónde vamos

| Fase | Puntos | Estado | Qué falta |
| --- | ---: | --- | --- |
| **1 — Análisis y modelado** | 5 | **Completo** | — |
| **2 — DDL** | 2 | **Completo y probado** | — |
| **3 — DML vía SP** | 12 | **Completo y probado** | Ampliar acervo a los 6 tipos restantes (opcional, ver §5) |
| **4 — DQL vía SP** | 8 | **Completo y probado** | — |
| **5 — Seguridad DCL** | 2 | **Completo y probado** | — |
| **6 — Reporte final** | 6 | **Redactado** | Integrantes, roles, grupo, docente, logos y 2 capturas |
| | **35** | | |

> **Son 35 puntos, no 40.** El profesor lo corrigió el 20 de noviembre en el
> commit *"Update total points from 40 to 35 in README"*. El archivo
> `docs/checklist-entrega.md` todavía dice 40; el bueno es el README.

**Lo único que el equipo tiene que poner a mano son datos administrativos**
(nombres, matrículas, roles, grupo, docente), los dos logos institucionales y
dos capturas de pantalla. Nada técnico está pendiente.

---

## 2. Lo que está hecho y verificado

Todo se ejecutó contra SQL Server 2022 en el contenedor `sql_server_fei`
**sin un solo error**. La evidencia está en `docs/evidencia-fases-3-4-5.md` y,
sobre todo, en los tres notebooks con sus salidas incrustadas.

### Fase 1 — `01_modelado/`
| Archivo | Qué es |
| --- | --- |
| `diagrama-chen.png` | Modelo conceptual en notación de Chen: rectángulos, rombos, elipses, dos triángulos `d` de especialización y el **recuadro de agregación** Préstamos–incluye–Ejemplares → `genera` → Sanciones. |
| `modelo-relacional-normalizado.png` | 19 tablas en 4FN con marcas `[PK]/[FK]/[U]` y pata de gallo. Generado leyendo el catálogo del sistema de la base ya construida, así que **no puede contradecir al DDL**. |
| `modelo-relacional-inicial.png` | El `BibliotecaFEIRelacion.drawio` original del equipo, exportado. Sirve para mostrar el antes y el después de normalizar. |
| `diccionario-datos.xlsx` | 5 hojas: portada, columnas (76), tablas, relaciones (20 FK) y restricciones. También generado del catálogo. |
| `matriz-requerimientos.pdf` | REQ-01 a REQ-12 de la matriz del equipo, más columnas "dónde quedó implementado" y "cómo se verifica"; RF-01 a RF-10 derivados; y qué cambió respecto de la matriz original y por qué. |
| `reglas-negocio.pdf` | RN-01 a RN-17, cada una con **quién la hace cumplir** (restricción, procedimiento o proceso manual), más las reglas que se dejaron fuera y por qué. |

### Fase 2 — base de datos
19 tablas y 73 restricciones nombradas (19 PK, 20 FK, 18 CHECK, 13 UNIQUE,
3 DEFAULT), con la nomenclatura obligatoria: tablas en **Plural PascalCase**,
atributos en **camelCase**, llaves foráneas con sufijo **`_FK`**.

### Fases 3 y 4 — los 15 procedimientos almacenados
Los 13 de la numeración del profesor, más 2 de apoyo:

| Archivo | Procedimiento | Qué hace |
| --- | --- | --- |
| `00a` | `spi_catalogos` | Siembra los 7 tipos de recurso con su política *(adición nuestra)* |
| `00b` | `spi_obra_generica` | Lógica compartida por las 6 altas de acervo *(adición nuestra)* |
| `01` | `spi_libros` | Alta de libros |
| `02` | `spi_recursos_electronicos` | Alta de CD/DVD y tesis digitalizadas |
| `03` | `spi_material_complementario` | Alta de anexos |
| `04` | `spi_videos` | Alta de videos |
| `05` | `spi_libros_referencia` | Alta de libros de consulta |
| `06` | `spi_libros_literatura` | Alta de literatura |
| `07` | `spi_usuarios` | Alta de estudiantes y docentes |
| `08` | `spi_prestamos` | Registra el folio y **calcula la fecha límite** desde la política |
| `09` | `spa_fecha_prestamo` | Devoluciones y **actualización masiva con `GETDATE()`** |
| `10` | `spi_sanciones` | **Calcula** el monto de la multa y la registra |
| `11` | `sps_reporte_prestamos_usuario` | Reporte 1 |
| `12` | `sps_reporte_circulacion` | Reporte 2 |
| `13` | `sps_reporte_adeudos_alumnos` | Reporte 3 |

Patrón común: `SET NOCOUNT ON`, `SET XACT_ABORT ON`, validación antes de abrir
la transacción, `THROW` con códigos propios 50001–50053, `TRY/CATCH` con
`ROLLBACK`, `MERGE` donde debe ser idempotente y `CREATE OR ALTER` en todos.

### Datos cargados
| Tabla | Filas | | Tabla | Filas |
| --- | ---: | --- | --- | ---: |
| TiposRecurso | 7 | | Prestamos | 9 |
| PersonasFEI | 18 | | DetallesPrestamos | 10 |
| Estudiantes | 13 | | Sanciones | 5 |
| Profesores | 3 | | Autores | 5 |
| Materiales | 5 | | MaterialesAutores | 5 |
| Ejemplares | 5 | | Tesis | 5 |

La actualización masiva con `GETDATE()` alcanzó **5 ejemplares**. Las 5
sanciones suman **$22.00** y todos los montos los calculó el sistema:
$7 (folio 6), $6 (folio 7), $4 (folio 2, congelada porque ya se devolvió),
$3 (folio 8) y $2 (folio 9).

### Fase 5 — seguridad
Tres roles y tres usuarios (`usrBiblioteca`, `usrAlumno`, `usrDocente`) con
privilegio mínimo: **ningún permiso sobre tablas**, sólo `EXECUTE` sobre los
procedimientos que a cada perfil le tocan. Se probó lo permitido y lo denegado
para los tres: 6 pruebas, 6 resultados esperados.

Los usuarios se crearon **sin contraseña** (`WITHOUT LOGIN`) a propósito: el
README prohíbe subir credenciales y un `CREATE LOGIN ... WITH PASSWORD` dejaría
la contraseña en el historial de Git para siempre. `EXECUTE AS USER` evalúa los
permisos exactamente igual que una sesión real.

### Notebooks — `03_notebooks/`
| Notebook | Celdas | Qué demuestra | Fallos |
| --- | ---: | --- | ---: |
| `01_poblado_y_actualizacion_dml.ipynb` | 23 | Poblado completo vía SP, 9 folios, devoluciones, `GETDATE()` masivo y 5 sanciones | 0 |
| `02_reportes_dql.ipynb` | 17 | Los 3 reportes, cada uno sin filtros y en su caso frontera, con interpretación escrita | 0 |
| `03_pruebas_integridad.ipynb` | 39 | Que cada restricción **rechaza** lo que debe: PK duplicada, FK huérfana, CHECK, UNIQUE de sanción, y los `THROW` de los SP | 0 |

Los tres están guardados **con las salidas visibles**, que es como los califica
el profesor.

### Fase 6 — `04_entrega_final/reporte-final.pdf`
20 páginas, los 7 apartados que exige el README, con los dos diagramas
incrustados y las salidas reales de los tres reportes tabuladas. Los huecos
pendientes están resaltados en ámbar dentro del propio PDF.

---

## 3. Decisiones de diseño que hay que saber defender

**1. `TiposRecurso` carga las políticas de circulación.** Días de préstamo,
máximo simultáneo, renovaciones y multa diaria, tomados del documento real de
la biblioteca. Gracias a eso la fecha límite y el monto de las multas no se
escriben a mano: se calculan.

**2. Se quitaron `copiasExistentes`, `copiasDisponibles` y `copiasPrestadas`
de `Materiales`.** Son derivables contando `Ejemplares`; guardarlos duplica
información y provoca anomalías de actualización. El reporte 2 los calcula.

**3. La agregación.** Una sanción no nace del préstamo ni del ejemplar por
separado, sino del hecho completo de haberlos prestado juntos. Por eso el
recuadro punteado del diagrama de Chen encierra Préstamos–*incluye*–Ejemplares
con sus cuatro atributos, y `genera` sale de ahí hacia Sanciones. Es la
justificación conceptual de que `Sanciones.idFolioPrestamo_FK` apunte al folio.

**4. Las cardinalidades de la hoja del equipo quedaron implementadas:**
- *Préstamo 1:1 Sanción* → `UQ_Sanciones_idFolioPrestamo_FK`.
- *Préstamo M:N Ejemplar* → tabla puente `DetallesPrestamos` con PK compuesta.
  El **folio 6** lleva dos ejemplares justo para demostrarlo.
- *Material N:M Autor* → tabla puente `MaterialesAutores`.
- *Obra 1:N Material complementario* → `Materiales.idMaterialPrincipal_FK`.
- *Especialización persona y material* → disjuntas, con `UNIQUE` en el subtipo.

**5. Los 7 tipos de préstamo mandan sobre el modelo viejo.** El diagrama
original clasificaba por formato (Libro, Revista, CD, Tesis, Mapa); la
biblioteca clasifica por política de circulación. Las tablas de formato siguen
ahí para los datos específicos (ISBN, edición, escala del mapa), pero quien
manda es `TiposRecurso`.

**6. El reporte 3 muestra 4 sanciones y $19.00 aunque la base tenga 5 y $22.00.**
No es un error: la quinta es de la docente Cerdán y el reporte es de adeudos
**de estudiantes** (`INNER JOIN Estudiantes` deliberado). Conviene decirlo antes
de que alguien note la diferencia.

---

## 4. Procedencia de los datos

| Bloque | Fuente | Naturaleza |
| --- | --- | --- |
| 7 políticas de circulación | `Politicas_de_Circulacion.xlsx` | Real |
| 13 estudiantes y 5 docentes | Formulario "Respuestas proyecto BD 1.1" | Real, con consentimiento expreso |
| 5 obras con 5 ejemplares | Inventario `Prestamos.xlsx` (tesis en CD) | Real |
| 9 folios y 5 sanciones | Construidos por el equipo | **Simulados** sobre personas y ejemplares reales |

**Hay que decir esto tal cual.** Los préstamos reales que se consiguieron son de
agosto y septiembre de 2026, fuera de la ventana del enunciado, así que la
circulación del 15-nov al 15-dic se construyó sobre acervo y personas
verdaderas. Es honesto y es defendible; ocultarlo no.

### Limpieza aplicada a las respuestas del formulario
- Matrículas normalizadas a mayúsculas y sin la `z` inicial (esa `z` es prefijo
  del correo, no de la matrícula).
- `S25014267@estudiantes.uv,mx` traía coma en lugar de punto: corregido.
- `zS23014037` venía sin dominio: se completó.
- El tercer docente (José Guillermo Hernández Calderón) se registró con
  `numPersonal = 'SIN-DATO'` en lugar de inventarle un número.

### Privacidad
**Los teléfonos no se cargaron a la base y no deben subirse al repositorio.**
El modelo no los necesita y el repo es público. Nombres, matrículas y correos
sí entran, porque el proyecto los pide y las personas dieron su consentimiento.

> ⚠️ **Pendiente de seguridad:** en la carpeta compartida del Drive hay un
> archivo `.env` con la contraseña `sa` de SQL Server. Hay que borrarlo del
> Drive y nunca subirlo al repositorio público.

---

## 5. Lo que falta

### A. Datos administrativos

**Ya resuelto (7 de diciembre).** El equipo llenó el Doc compartido y esos datos
quedaron puestos en el `README.md`, en las cabeceras de los dos scripts DDL, en
los tres notebooks y en la portada del `reporte-final.pdf`:

| Dato | Valor |
| :--- | :--- |
| Equipo | Equipo 4 |
| Grupo | Bases de Datos, 3er semestre |
| Docente | Max William Millan Martinez |
| Fecha de entrega | 08/12/2026 |
| Integrantes | Luis Antonio Cardenas Martinez (S25024906), Carlos Alexander Castillo Sosa (S25014308), Pablo Uriel Melchor Carrera (S25014276), Sair Gamaliel Saucedo Luvian (S25014261), Santiago Yacid Castillo Gonzalez (S25014253) |

**Sigue pendiente**, y es lo único que queda resaltado en ámbar en el PDF:
- el **rol y la responsabilidad** de los integrantes 4 (Sair) y 5 (Santiago);
- la **reflexión individual** de esos mismos dos (apartado 7.3 del reporte).

Las de Luis, Carlos y Pablo ya están puestas.

> **Nota sobre las matrículas.** Van en el formato `S25014308`, sin la `z`
> inicial: así están en `Estudiantes.matricula`. La `z` pertenece al correo
> (`zs25014308@estudiantes.uv.mx`), no a la matrícula.

### B. Dos logos y dos capturas

**Ya resuelto (7 de diciembre).** El equipo los subió al Drive y quedaron
integrados en el reporte y versionados en `04_entrega_final/evidencias/`:

- Logotipos oficiales de la UV y de la FEI, en la portada del reporte.
- Figura 18: salida de `docker ps` con `sql_server_fei` en estado *Up*
  ejecutando `mcr.microsoft.com/mssql/server:2022-latest`.
- Figura 19: VS Code ejecutando `sps_reporte_prestamos_usuario` desde el
  notebook `02_reportes_dql.ipynb`, conectado a `BibliotecaFEI`.

### C. Opcional: ampliar el acervo
Hoy el acervo cargado es el inventario real de tesis digitalizadas en CD: 5
obras, 5 ejemplares, todas de tipo `Electro`. El reporte 2 muestra los otros
seis tipos en cero, y eso es una foto fiel del inventario, no un defecto.

Si se quiere llenar los seis tipos restantes hay que ir a la biblioteca y
vaciar los datos en `docs/plantilla-carga-acervo.sql`, que ya trae las llamadas
listas con sólo los huecos por llenar. **No se inventó nada a propósito**: el
enunciado exige acervo verídico.

Los **2 docentes** que faltaban ya se cargaron el 8 de diciembre, así que el
requisito de 5 maestros quedó cubierto. En la plantilla siguen los bloques para
la carrera y el semestre de quienes el formulario no lo preguntó.

---

## 6. Dos cosas que preguntarle al profesor

1. **¿Cuántas actualizaciones con `GETDATE()` y cuántas sanciones se evalúan?**
   El README no lo fija. Ahorita hay **5 ejemplares alcanzados** por la
   actualización masiva y **5 sanciones**, todas generadas por el sistema.

2. **Las políticas de la biblioteca tienen 7 tipos de préstamo, pero el repo
   sólo trae 6 SPs de alta de recursos: no hay uno para Tesis.** Por ahora las
   tesis se registran con `spi_recursos_electronicos` (que es como están en la
   realidad, digitalizadas en CD) y además dejan su ficha en la tabla `Tesis`.
   Hay que confirmar si así está bien o si quiere un `spi_tesis` aparte.
