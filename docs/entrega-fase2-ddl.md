# Entrega — Fase 1 (corrección del modelo) y Fase 2 (DDL)

**Autor de esta entrega:** Luis (Student CEO / modelado y DDL)
**Fecha:** 29 de noviembre de 2026
**Archivos que incluye:**

- `02_programmability/01_ddl/01_create_database.sql`
- `02_programmability/01_ddl/02_create_tables.sql`

---

## 1. Qué se hizo

Se tomó el modelo relacional normalizado del equipo (`BibliotecaFEIRelacion_FN.drawio`) y se
convirtió en el DDL de SQL Server, corrigiendo lo que no cumplía las reglas del profesor.

### Correcciones de nomenclatura (obligatorias según el README)

| Antes (drawio) | Ahora | Motivo |
| --- | --- | --- |
| `Estudiante`, `Prestamo`, `Ejemplar`, `Material`, `Sancion`, `CD`… | `Estudiantes`, `Prestamos`, `Ejemplares`, `Materiales`, `Sanciones`, `Discos`… | tablas en **Plural PascalCase** |
| `idPersonaFEI`, `idCarrera`, `idMaterial` (como FK) | `idPersonaFEI_FK`, `idCarrera_FK`, `idMaterial_FK` | llaves foráneas con sufijo **`_FK`** |
| `nombreEdtorial` | `nombreEditorial` | error de dedo |
| `TipoRecurso` dibujada **dos veces** | una sola tabla `TiposRecurso` | duplicado del diagrama |

Todas las constraints van **nombradas** (`PK_`, `FK_`, `UQ_`, `CK_`, `DF_`) porque el README
pide "FK nombradas".

### Cambios de diseño (con justificación, para defenderlos en el reporte)

1. **`TiposRecurso` ahora carga las políticas de circulación.**
   Además de la clave y la descripción, guarda `maxRecursosPrestar`, `diasPrestamo`,
   `renovacionesPermitidas` y `multaDiaria`. Los valores salen del documento real de la
   biblioteca (`Politicas_de_Circulacion.xlsx`):

   | Clave | Descripción | Máx. a prestar | Periodo | Renovación | Multa |
   | --- | --- | ---: | --- | --- | --- |
   | Libros | Libros | 4 | 7 días | 1 | $1.00 por día |
   | Tesis | Tesis | 3 | 7 días | 1 | $1.00 por día |
   | Electro | Recurso electrónico | 3 | 7 días | 1 | $1.00 por día |
   | MC | Material Complementario | 4 | 7 días | 1 | $1.00 por día |
   | Video | Video | 2 | 7 días | No aplica | $1.00 por día |
   | Consulta | Libros de referencia | 2 | 7 días | No aplica | $1.00 por día |
   | Literatura | Libros de literatura | 3 | 45 días | No aplica | $1.00 por día |

   Esto importa porque esas 7 categorías **son casi exactamente los SPs de inserción que pide
   el repo** (`01_spi_libros`, `02_spi_recursos_electronicos`, `03_spi_material_complementario`,
   `04_spi_videos`, `05_spi_libros_referencia`, `06_spi_libros_literatura`). Con la política
   dentro de la tabla, la fecha límite y la multa se calculan solas en los SPs de la Fase 3.

2. **Se quitaron `copiasExistentes`, `copiasDisponibles` y `copiasPrestadas` de `Materiales`.**
   Son datos derivables contando `Ejemplares`; mantenerlos duplica información y provoca
   anomalías de actualización. Se calculan en el reporte de circulación (Fase 4) con
   `COUNT` + `GROUP BY`. Este es justamente el tipo de argumento que pide la justificación
   de normalización.

3. **Se quitó el atributo `prestamo` de `Ejemplares`.** Se traslapaba con `estado`
   (`Disponible` / `Prestado` / `En reparacion` / `Baja`).

4. **Se agregó `fechaRegistro DATETIME DEFAULT GETDATE()` en `Prestamos`**, para tener dónde
   aterrizar el requisito de "actualización masiva con `GETDATE()`" de la Fase 3.

5. **Se agregó un CHECK con la ventana del proyecto:**
   `fecSalida BETWEEN '2026-11-15' AND '2026-12-15'` en `DetallesPrestamos`. El motor mismo
   impide cargar préstamos fuera del rango que exige el enunciado.

### Estructura final (19 tablas)

- **Catálogos:** `Carreras`, `Editoriales`, `Autores`, `TiposUsuario`, `TiposRecurso`
- **Personas:** `PersonasFEI`, `Estudiantes`, `Profesores`
- **Acervo:** `Materiales`, `MaterialesAutores` (puente N:M), `Libros`, `Revistas`, `Discos`,
  `Tesis`, `Mapas`, `Ejemplares`
- **Circulación:** `Prestamos`, `DetallesPrestamos` (puente N:M), `Sanciones`

---

## 2. Cómo ejecutarlo

1. Levantar el contenedor con el `docker-compose.yml` de los laboratorios
   (`mcr.microsoft.com/mssql/server:2022-latest`, puerto 1433).
2. Abrir el notebook de SQL en VS Code con el kernel `sql-notebook`, igual que en los labs.
3. Correr `01_create_database.sql` y luego `02_create_tables.sql`.

Los scripts vienen partidos en bloques con `GO` y cada bloque marcado con `-- celda:`, para
ejecutarlos uno por uno en el notebook y que queden los outputs visibles (el profe los exige
así). Al final de `02_create_tables.sql` hay dos consultas de verificación: una lista las
tablas creadas y la otra todas las constraints, lo cual sirve como evidencia de la Fase 2.

**Verificado:** los dos scripts ya se ejecutaron contra SQL Server 2022 en el contenedor
`sql_server_fei` y corrieron completos sin errores — 19 tablas y 70 constraints creadas, y
las pruebas de CHECK y FK rechazan lo que deben rechazar. Los resultados están en
`docs/evidencia-fase2-ejecucion.md`.

Falta repetir la ejecución **desde el notebook de SQL en VS Code** y guardar el `.ipynb` con
los outputs visibles, más las capturas de Docker, que es el formato que evalúa el profe.

---

## 3. Lo que falta y hay que preguntarle al profe

1. ~~**¿El proyecto vale 35 o 40 puntos?**~~ **RESUELTO:** son **35 puntos**. El profesor lo
   corrigió el 20 de noviembre; `docs/checklist-entrega.md` ya quedó alineado al desglose del
   `README.md` (Fase 1: 5, Fase 2: 2, Fase 3: 12, Fase 4: 8, Fase 5: 2, Fase 6: 6).
2. **¿Cuántas actualizaciones con `GETDATE()` y cuántas sanciones se evalúan?** El README no lo
   fija; la plantilla sugiere 6 y 8.
3. **Las políticas reales traen 7 tipos de préstamo, pero el repo solo tiene 6 SPs de inserción
   de recursos** (no hay uno para Tesis). Hay que confirmar si Tesis entra dentro de otro SP o
   si se agrega un `spi_tesis`.

## 4. Lo que falta conseguir en el equipo

- Entrevistas: **10 estudiantes ajenos al equipo y 5 maestros** (en `Prestamos.xlsx` solo hay 5
  alumnos y ningún maestro).
- Catálogo de libros reales con sus ejemplares (ya hay 5 CDs/tesis verídicos).
- Préstamos nuevos dentro del rango 15-nov → 15-dic 2026 (los que existen son de agosto y
  septiembre).
- Integrantes, matrículas, roles, grupo, docente y fecha de entrega para la portada.
- Logos oficiales de la UV y de la FEI.
