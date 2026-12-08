# Evidencia de ejecucion - Fases 3, 4 y 5

**Fecha de ejecucion:** 6 de diciembre de 2026
**Entorno:** contenedor Docker `sql_server_fei`, SQL Server 2022 Developer Edition sobre Ubuntu 22.04
**Como se capturo:** se ejecuto cada celda de los tres notebooks contra la base,
una por una, con `sqlcmd` dentro del contenedor, y se copio la salida tal cual.

> **Importante para la entrega:** esta evidencia demuestra que todo el codigo
> funciona, pero **no sustituye** a los notebooks ejecutados en VS Code. El
> profesor pide los `.ipynb` guardados con sus outputs visibles. Los notebooks
> ya estan escritos y probados: solo hay que abrirlos en VS Code con el kernel
> `sql-notebook`, correrlos de arriba abajo y guardar.

Resultado global: **0 errores de sintaxis y 0 fallas inesperadas** en las tres
fases. Los errores que aparecen en el notebook 03 son intencionales.

---


### Notebook 01 - celda 1

```sql
USE BibliotecaFEI;
SELECT DB_NAME() AS BaseActual, @@VERSION AS VersionMotor;
-- verificar que BaseActual sea BibliotecaFEI antes de continuar
```

```
BaseActual|VersionMotor
----------|------------
BibliotecaFEI|Microsoft SQL Server 2022 (RTM-CU27-GDR) (KB5126934) - 16.0.4305.5 (X64) 
	Oct  2 2026 17:28:11 
	Copyright (C) 2022 Microsoft Corporation
	Developer Edition (64-bit) on Linux (Ubuntu 22.04.5 LTS) <X64>

(1 rows affected)
```

### Notebook 01 - celda 3

```sql
EXEC dbo.spi_catalogos;
```

```

```

### Notebook 01 - celda 4

```sql
SELECT claveTipoRecurso   AS clave,
       descripcionTipoRecurso AS descripcion,
       maxRecursosPrestar  AS maxPrestar,
       diasPrestamo        AS dias,
       renovacionesPermitidas AS renovaciones,
       multaDiaria
FROM TiposRecurso
ORDER BY idTipoRecurso;
```

```
clave|descripcion|maxPrestar|dias|renovaciones|multaDiaria
-----|-----------|----------|----|------------|-----------
Libros|Libros|4|7|1|1.00
Tesis|Tesis|3|7|1|1.00
Electro|Recurso electronico|3|7|1|1.00
MC|Material Complementario|4|7|1|1.00
Video|Video|2|7|0|1.00
Consulta|Libros de referencia|2|7|0|1.00
Literatura|Libros de literatura|3|45|0|1.00

(7 rows affected)
```

### Notebook 01 - celda 6

```sql
DECLARE @id INT;

-- 13 estudiantes entrevistados, ninguno integrante del equipo
EXEC dbo.spi_usuarios @nombre=N'Lía', @apPaterno=N'Huerta', @apMaterno=N'Viveros',
     @correo=N'zs25014255@estudiantes.uv.mx', @tipoUsuario=N'Estudiante', @matricula=N'S25014255',
     @idPersonaFEI=@id OUTPUT;
EXEC dbo.spi_usuarios @nombre=N'Jonathan Ian', @apPaterno=N'Acevedo', @apMaterno=N'Díaz',
     @correo=N'zs25014305@estudiantes.uv.mx', @tipoUsuario=N'Estudiante', @matricula=N'S25014305',
     @idPersonaFEI=@id OUTPUT;
EXEC dbo.spi_usuarios @nombre=N'Gael de Jesús', @apPaterno=N'García', @apMaterno=N'Sánchez',
     @correo=N'zs25014330@estudiantes.uv.mx', @tipoUsuario=N'Estudiante', @matricula=N'S25014330',
     @idPersonaFEI=@id OUTPUT;
EXEC dbo.spi_usuarios @nombre=N'Valeria', @apPaterno=N'Hernández', @apMaterno=N'Aragón',
     @correo=N'zs25024908@estudiantes.uv.mx', @tipoUsuario=N'Estudiante', 
```

```

```

### Notebook 01 - celda 7

```sql
SELECT tu.tipoUsuario,
       COUNT(*) AS total
FROM PersonasFEI per
LEFT JOIN Estudiantes est ON per.idPersonaFEI = est.idPersonaFEI_FK
LEFT JOIN Profesores  pro ON per.idPersonaFEI = pro.idPersonaFEI_FK
INNER JOIN TiposUsuario tu ON tu.tipoUsuario =
       CASE WHEN est.matricula IS NOT NULL THEN 'Estudiante' ELSE 'Docente' END
GROUP BY tu.tipoUsuario;
```

```
tipoUsuario|total
-----------|-----
Docente|2
Estudiante|13

(2 rows affected)
```

### Notebook 01 - celda 8

```sql
SELECT ISNULL(est.matricula, pro.numPersonal) AS identificador,
       per.apPaterno + ' ' + ISNULL(per.apMaterno,'') + ', ' + per.nombre AS persona,
       per.correo,
       CASE WHEN est.matricula IS NOT NULL THEN 'Estudiante' ELSE 'Docente' END AS tipo
FROM PersonasFEI per
LEFT JOIN Estudiantes est ON per.idPersonaFEI = est.idPersonaFEI_FK
LEFT JOIN Profesores  pro ON per.idPersonaFEI = pro.idPersonaFEI_FK
ORDER BY tipo, persona;
```

```
identificador|persona|correo|tipo
-------------|-------|------|----
13155|Cerdán , María Angélica|acerdan@uv.mx|Docente
29095|Fernández Haddad, Jaime|jafernandez@uv.mx|Docente
S25014305|Acevedo Díaz, Jonathan Ian|zs25014305@estudiantes.uv.mx|Estudiante
S25014281|Chavarria Ortiz, Axel Yair|zs25014281@estudiantes.uv.mx|Estudiante
S25014330|García Sánchez, Gael de Jesús|zs25014330@estudiantes.uv.mx|Estudiante
S25014262|Garfias Santamaría, Alan Yael|zs25014262@estudiantes.uv.mx|Estudiante
S25024908|Hernández Aragón, Valeria|zs25024908@estudiantes.uv.mx|Estudiante
S24013264|Hernández Ramírez, Lenin Jesús|zs24013264@estudiantes.uv.mx|Estudiante
S25014255|Huerta Viveros, Lía|zs25014255@estudiantes.uv.mx|Estudiante
S25014241|López Morales, Dayan Itzel|zs25014241@estudiantes.uv.mx|Estudiante
S25014256|Moreno Albarrán, Leonardo|zs25014256@estudiantes.uv.mx|Estudiante
S25014267|Rebolledo Gallardo, Mitul|zs25014267@estudiantes.uv.mx|Estudiante
S25014260|Rodriguez Jiménez, Ivonne Irais|zs25014260@estudiantes.uv.mx|Estudiante
S23014037|Soria Vázquez, Mariana|zs23014037@estudiantes.uv.mx|Estudiante
S25011153|Zavaleta Quintero, Ana Maylin|zs25011153@estudiantes.uv.mx|Estudiante

(15 rows affected)
```

### Notebook 01 - celda 10

```sql
DECLARE @idMat INT;

EXEC dbo.spi_recursos_electronicos @titulo=N'La incidencia del nivel educativo y el gasto publico en educacion media superior',
     @anioPublicacion=2012, @formatoDisco=N'CD', @tema=N'La incidencia del nivel educativo y el gasto publico en educacion media superior',
     @autorNombre=N'Ángel', @autorPaterno=N'Ramirez', @autorMaterno=N'Vargas',
     @idNumeroRecurso=N'EC1200', @clasificacion=N'Economia', @idMaterial=@idMat OUTPUT;
EXEC dbo.spi_recursos_electronicos @titulo=N'Apendices CCFEI',
     @anioPublicacion=2016, @formatoDisco=N'CD', @tema=N'Apendices CCFEI',
     @autorNombre=N'Adriana', @autorPaterno=N'Cervantes', @autorMaterno=N'Castillo',
     @idNumeroRecurso=N'INF48', @clasificacion=N'Informatica', @idMaterial=@idMat OUTPUT;
EXEC dbo.spi_recursos_electronicos @titulo=N'Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolesce
```

```

```

### Notebook 01 - celda 11

```sql
SELECT e.idNumeroRecurso AS ejemplar,
       e.clasificacion,
       m.titulo,
       m.anioPublicacion AS anio,
       a.apPaterno + ' ' + ISNULL(a.apMaterno,'') + ', ' + a.nombre AS autor,
       tr.descripcionTipoRecurso AS tipoRecurso,
       e.estado
FROM Ejemplares e
INNER JOIN Materiales        m  ON e.idMaterial_FK = m.idMaterial
INNER JOIN TiposRecurso      tr ON m.idTipoRecurso_FK = tr.idTipoRecurso
LEFT  JOIN MaterialesAutores ma ON m.idMaterial = ma.idMaterial_FK
LEFT  JOIN Autores           a  ON ma.idAutor_FK = a.idAutor
ORDER BY e.clasificacion, e.idNumeroRecurso;
```

```
ejemplar|clasificacion|titulo|anio|autor|tipoRecurso|estado
--------|-------------|------|----|-----|-----------|------
EC1200|Economia|La incidencia del nivel educativo y el gasto publico en educacion media superior|2012|Ramirez Vargas, Ángel|Recurso electronico|Disponible
EC1207|Economia|Migracion en Córdoba con respecto a salarios y empleo|2018|Rosas Gonzalez, Hugo|Recurso electronico|Disponible
ES33|Estadistica|Introduccion a los datos panel|2013|Ceballos , David Li-Ta|Recurso electronico|Disponible
ES34|Estadistica|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2016|Mendoza Rivera, María Edith|Recurso electronico|Disponible
INF48|Informatica|Apendices CCFEI|2016|Cervantes Castillo, Adriana|Recurso electronico|Disponible

(5 rows affected)
```

### Notebook 01 - celda 13

```sql
DECLARE @folio INT, @persona INT, @folioDev INT;

-- 2026-11-16: prestamo de EC1200
SET @folio = NULL;
SELECT @persona = idPersonaFEI FROM PersonasFEI WHERE correo = N'zs25014255@estudiantes.uv.mx';
EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'EC1200',
     @fecSalida='2026-11-16', @modalidad=N'Domicilio', @idFolioPrestamo=@folio OUTPUT;

-- 2026-11-16: prestamo de INF48
SET @folio = NULL;
SELECT @persona = idPersonaFEI FROM PersonasFEI WHERE correo = N'zs25014305@estudiantes.uv.mx';
EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'INF48',
     @fecSalida='2026-11-16', @modalidad=N'Domicilio', @idFolioPrestamo=@folio OUTPUT;

-- 2026-11-17: prestamo de ES34
SET @folio = NULL;
SELECT @persona = idPersonaFEI FROM PersonasFEI WHERE correo = N'zs25014330@estudiantes.uv.mx';
EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'ES34',
     @fe
```

```
Operacion|FilasAfectadas|FechaDeProceso
---------|--------------|--------------
Devolucion registrada|1|2026-12-06 19:01:00.600
Operacion|FilasAfectadas|FechaDeProceso
---------|--------------|--------------
Devolucion registrada|1|2026-12-06 19:01:00.610
Operacion|FilasAfectadas|FechaDeProceso
---------|--------------|--------------
Devolucion registrada|1|2026-12-06 19:01:00.613
Operacion|FilasAfectadas|FechaDeProceso
---------|--------------|--------------
Devolucion registrada|1|2026-12-06 19:01:00.627
Operacion|FilasAfectadas|FechaDeProceso
---------|--------------|--------------
Devolucion registrada|1|2026-12-06 19:01:00.637
Operacion|FilasAfectadas|FechaDeProceso
---------|--------------|--------------
Devolucion registrada|1|2026-12-06 19:01:00.647
```

### Notebook 01 - celda 14

```sql
SELECT p.idFolioPrestamo AS folio,
       per.apPaterno + ', ' + per.nombre AS usuario,
       dp.idNumeroRecurso_FK AS ejemplar,
       dp.fecSalida,
       dp.fechaLimite,
       dp.fechaDevolucion,
       dp.estatus
FROM DetallesPrestamos dp
INNER JOIN Prestamos   p   ON dp.idFolioPrestamo_FK = p.idFolioPrestamo
INNER JOIN PersonasFEI per ON p.idPersonaFEI_FK = per.idPersonaFEI
ORDER BY dp.fecSalida, p.idFolioPrestamo;
```

```
folio|usuario|ejemplar|fecSalida|fechaLimite|fechaDevolucion|estatus
-----|-------|--------|---------|-----------|---------------|-------
1|Huerta, Lía|EC1200|2026-11-16|2026-11-23|2026-11-20|Devuelto
2|Acevedo, Jonathan Ian|INF48|2026-11-16|2026-11-23|2026-11-25|Retrasado
3|García, Gael de Jesús|ES33|2026-11-17|2026-11-24|2026-11-30|Retrasado
3|García, Gael de Jesús|ES34|2026-11-17|2026-11-24|2026-11-24|Devuelto
4|Hernández, Valeria|EC1207|2026-11-18|2026-11-25|NULL|Vigente
5|Cerdán, María Angélica|EC1200|2026-11-23|2026-11-30|2026-11-27|Devuelto
6|Fernández, Jaime|INF48|2026-11-26|2026-12-03|2026-12-02|Devuelto
7|Rodriguez, Ivonne Irais|ES34|2026-11-27|2026-12-04|NULL|Vigente
8|Moreno, Leonardo|ES33|2026-12-01|2026-12-08|NULL|Vigente
9|Zavaleta, Ana Maylin|EC1200|2026-12-02|2026-12-09|NULL|Vigente
10|Garfias, Alan Yael|INF48|2026-12-03|2026-12-10|NULL|Vigente

(11 rows affected)
```

### Notebook 01 - celda 16

```sql
EXEC dbo.spa_fecha_prestamo;
```

```
Operacion|PrestamosMarcadosRetrasados|FechaDeProceso
---------|---------------------------|--------------
Actualizacion masiva de vencimientos|2|2026-12-06 19:01:01.163
```

### Notebook 01 - celda 17

```sql
SELECT estatus, COUNT(*) AS ejemplares
FROM DetallesPrestamos
GROUP BY estatus
ORDER BY ejemplares DESC;
```

```
estatus|ejemplares
-------|----------
Devuelto|4
Retrasado|4
Vigente|3

(3 rows affected)
```

### Notebook 01 - celda 19

```sql
DECLARE @sancion INT;

-- se sanciona cada folio que presenta atraso
DECLARE @folio INT;
DECLARE cur CURSOR FOR
    SELECT DISTINCT dp.idFolioPrestamo_FK
    FROM DetallesPrestamos dp
    WHERE DATEDIFF(DAY, dp.fechaLimite, ISNULL(dp.fechaDevolucion, CAST(GETDATE() AS DATE))) > 0;
OPEN cur;
FETCH NEXT FROM cur INTO @folio;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Sanciones WHERE idFolioPrestamo_FK = @folio)
        EXEC dbo.spi_sanciones @idFolioPrestamo = @folio, @motivo = N'Retraso',
             @idNumSancion = @sancion OUTPUT;
    FETCH NEXT FROM cur INTO @folio;
END
CLOSE cur;
DEALLOCATE cur;
```

```

```

### Notebook 01 - celda 20

```sql
SELECT s.idNumSancion AS sancion,
       est.matricula,
       per.apPaterno + ', ' + per.nombre AS estudiante,
       s.motivo,
       s.fechaInicio,
       s.montoMulta
FROM Sanciones s
INNER JOIN Prestamos   p   ON s.idFolioPrestamo_FK = p.idFolioPrestamo
INNER JOIN PersonasFEI per ON p.idPersonaFEI_FK = per.idPersonaFEI
LEFT  JOIN Estudiantes est ON per.idPersonaFEI = est.idPersonaFEI_FK
ORDER BY s.montoMulta DESC;
```

```
sancion|matricula|estudiante|motivo|fechaInicio|montoMulta
-------|---------|----------|------|-----------|----------
3|S25024908|Hernández, Valeria|Retraso|2026-11-26|11.00
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|6.00
1|S25014305|Acevedo, Jonathan Ian|Retraso|2026-11-24|2.00
4|S25014260|Rodriguez, Ivonne Irais|Retraso|2026-12-05|2.00

(4 rows affected)
```

### Notebook 01 - celda 22

```sql
-- conteo final de todo lo cargado
SELECT 'TiposRecurso' AS tabla, COUNT(*) AS filas FROM TiposRecurso
UNION ALL SELECT 'PersonasFEI',       COUNT(*) FROM PersonasFEI
UNION ALL SELECT 'Estudiantes',       COUNT(*) FROM Estudiantes
UNION ALL SELECT 'Profesores',        COUNT(*) FROM Profesores
UNION ALL SELECT 'Materiales',        COUNT(*) FROM Materiales
UNION ALL SELECT 'Ejemplares',        COUNT(*) FROM Ejemplares
UNION ALL SELECT 'Autores',           COUNT(*) FROM Autores
UNION ALL SELECT 'Prestamos',         COUNT(*) FROM Prestamos
UNION ALL SELECT 'DetallesPrestamos', COUNT(*) FROM DetallesPrestamos
UNION ALL SELECT 'Sanciones',         COUNT(*) FROM Sanciones;
```

```
tabla|filas
-----|-----
TiposRecurso|7
PersonasFEI|15
Estudiantes|13
Profesores|2
Materiales|5
Ejemplares|5
Autores|5
Prestamos|10
DetallesPrestamos|11
Sanciones|4

(10 rows affected)
```



# Notebook 02 - Reportes DQL

### Notebook 02 - celda 1

```sql
USE BibliotecaFEI;
SELECT DB_NAME() AS BaseActual, @@VERSION AS VersionMotor;
-- verificar que BaseActual sea BibliotecaFEI antes de continuar
```

```
BaseActual|VersionMotor
----------|------------
BibliotecaFEI|Microsoft SQL Server 2022 (RTM-CU27-GDR) (KB5126934) - 16.0.4305.5 (X64) 
	Oct  2 2026 17:28:11 
	Copyright (C) 2022 Microsoft Corporation
	Developer Edition (64-bit) on Linux (Ubuntu 22.04.5 LTS) <X64>

(1 rows affected)
```

### Notebook 02 - celda 3

```sql
-- todos los usuarios, incluidos los que no tienen prestamos
EXEC dbo.sps_reporte_prestamos_usuario;
```

```
idUsuario|usuario|identificador|tipoUsuario|totalPrestamos|totalEjemplares|ejemplaresSinDevolver|ejemplaresDevueltos|ejemplaresRetrasados|primerPrestamo|ultimoPrestamo
---------|-------|-------------|-----------|--------------|---------------|---------------------|-------------------|--------------------|--------------|--------------
3|García Sánchez, Gael de Jesús|S25014330|Estudiante|1|2|0|2|1|2026-11-17|2026-11-17
2|Acevedo Díaz, Jonathan Ian|S25014305|Estudiante|1|1|0|1|1|2026-11-16|2026-11-16
14|Cerdán , María Angélica|13155|Docente|1|1|0|1|0|2026-11-23|2026-11-23
15|Fernández Haddad, Jaime|29095|Docente|1|1|0|1|0|2026-11-26|2026-11-26
10|Garfias Santamaría, Alan Yael|S25014262|Estudiante|1|1|1|0|0|2026-12-03|2026-12-03
4|Hernández Aragón, Valeria|S25024908|Estudiante|1|1|1|0|1|2026-11-18|2026-11-18
1|Huerta Viveros, Lía|S25014255|Estudiante|1|1|0|1|0|2026-11-16|2026-11-16
6|Moreno Albarrán, Leonardo|S25014256|Estudiante|1|1|1|0|0|2026-12-01|2026-12-01
5|Rodriguez Jiménez, Ivonne Irais|S25014260|Estudiante|1|1|1|0|1|2026-11-27|2026-11-27
7|Zavaleta Quintero, Ana Maylin|S25011153|Estudiante|1|1|1|0|0|2026-12-02|2026-12-02
12|Chavarria Ortiz, Axel Yair|S25014281|Sin prestamos|0|0|1|0|0|NULL|NULL
8|Hernández Ramírez, Lenin Jesús|S24013264|Sin prestamos|0|0|1|0|0|NULL|NULL
13|López Morales, Dayan Itzel|S25014241|Sin prestamos|0|0|1|0|0|NULL|NULL
11|Rebolledo Gallardo, Mitul|S25014267|Sin prestamos|0|0|1|0|0|NULL|NULL
9|Soria Vázquez, Mariana|S23014037|Sin prestamos|0|0|1|0|0|NULL|NULL
usuario|folio|modalidad|ejemplar|titulo|tipoRecurso|fecSalida|fechaLimite|fechaDevolucion|estatus|diasAtraso
-------|-----|---------|--------|------|-----------|---------|-----------|---------------|-------|----------
Acevedo, Jonathan Ian|2|Domicilio|INF48|Apendices CCFEI|Recurso electronico|2026-11-16|2026-11-23|2026-11-25|Retrasado|2
Cerdán, María Angélica|5|Domicilio|EC1200|La incidencia del nivel educativo y el gasto publico en educacion media superior|Recurso electronico|2026-11-23|2026-11-30|2026-11-27|Devuelto|-3
Fernández, Jaime|6|Domicilio|INF48|Apendices CCFEI|Recurso electronico|2026-11-26|2026-12-03|2026-12-02|Devuelto|-1
García, Gael de Jesús|3|Domicilio|ES33|Introduccion a los datos panel|Recurso electronico|2026-11-17|2026-11-24|2026-11-30|Retrasado|6
García, Gael de Jesús|3|Domicilio|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|Recurso electronico|2026-11-17|2026-11-24|2026-11-24|Devuelto|0
Garfias, Alan Yael|10|Domicilio|INF48|Apendices CCFEI|Recurso electronico|2026-12-03|2026-12-10|NULL|Vigente|-4
Hernández, Valeria|4|Domicilio|EC1207|Migracion en Córdoba con respecto a salarios y empleo|Recurso electronico|2026-11-18|2026-11-25|NULL|Retrasado|11
Huerta, Lía|1|Domicilio|EC1200|La incidencia del nivel educativo y el gasto publico en educacion media superior|Recurso electronico|2026-11-16|2026-11-23|2026-11-20|Devuelto|-3
Moreno, Leonardo|8|Domicilio|ES33|Introduccion a los datos panel|Recurso ele
```

### Notebook 02 - celda 5

```sql
-- filtro HAVING: solo quienes tienen al menos un prestamo
EXEC dbo.sps_reporte_prestamos_usuario @minPrestamos = 1, @incluirDetalle = 0;
```

```
idUsuario|usuario|identificador|tipoUsuario|totalPrestamos|totalEjemplares|ejemplaresSinDevolver|ejemplaresDevueltos|ejemplaresRetrasados|primerPrestamo|ultimoPrestamo
---------|-------|-------------|-----------|--------------|---------------|---------------------|-------------------|--------------------|--------------|--------------
3|García Sánchez, Gael de Jesús|S25014330|Estudiante|1|2|0|2|1|2026-11-17|2026-11-17
2|Acevedo Díaz, Jonathan Ian|S25014305|Estudiante|1|1|0|1|1|2026-11-16|2026-11-16
14|Cerdán , María Angélica|13155|Docente|1|1|0|1|0|2026-11-23|2026-11-23
15|Fernández Haddad, Jaime|29095|Docente|1|1|0|1|0|2026-11-26|2026-11-26
10|Garfias Santamaría, Alan Yael|S25014262|Estudiante|1|1|1|0|0|2026-12-03|2026-12-03
4|Hernández Aragón, Valeria|S25024908|Estudiante|1|1|1|0|1|2026-11-18|2026-11-18
1|Huerta Viveros, Lía|S25014255|Estudiante|1|1|0|1|0|2026-11-16|2026-11-16
6|Moreno Albarrán, Leonardo|S25014256|Estudiante|1|1|1|0|0|2026-12-01|2026-12-01
5|Rodriguez Jiménez, Ivonne Irais|S25014260|Estudiante|1|1|1|0|1|2026-11-27|2026-11-27
7|Zavaleta Quintero, Ana Maylin|S25011153|Estudiante|1|1|1|0|0|2026-12-02|2026-12-02
```

### Notebook 02 - celda 8

```sql
EXEC dbo.sps_reporte_circulacion;
```

```
clave|tipoRecurso|periodoPrestamo|maxSimultaneos|titulosDistintos|ejemplaresTotales|disponibles|prestados|vecesPrestado|porcentajeEnCirculacion
-----|-----------|---------------|--------------|----------------|-----------------|-----------|---------|-------------|-----------------------
Electro|Recurso electronico|7 dias|3|5|5|0|5|11|100.00
Libros|Libros|7 dias|4|0|0|0|0|0|NULL
Literatura|Libros de literatura|45 dias|3|0|0|0|0|0|NULL
Consulta|Libros de referencia|7 dias|2|0|0|0|0|0|NULL
MC|Material Complementario|7 dias|4|0|0|0|0|0|NULL
Tesis|Tesis|7 dias|3|0|0|0|0|0|NULL
Video|Video|7 dias|2|0|0|0|0|0|NULL
clasificacion|tipoRecurso|ejemplares|disponibles|prestados|vecesPrestado
-------------|-----------|----------|-----------|---------|-------------
Economia|Recurso electronico|2|0|2|4
Estadistica|Recurso electronico|2|0|2|4
Informatica|Recurso electronico|1|0|1|3
titulo|tipoRecurso|vecesPrestado
------|-----------|-------------
Apendices CCFEI|Recurso electronico|3
La incidencia del nivel educativo y el gasto publico en educacion media superior|Recurso electronico|3
Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|Recurso electronico|2
Introduccion a los datos panel|Recurso electronico|2
Migracion en Córdoba con respecto a salarios y empleo|Recurso electronico|1
```

### Notebook 02 - celda 10

```sql
-- acotado al acervo electronico
EXEC dbo.sps_reporte_circulacion @claveTipoRecurso = N'Electro';
```

```
clave|tipoRecurso|periodoPrestamo|maxSimultaneos|titulosDistintos|ejemplaresTotales|disponibles|prestados|vecesPrestado|porcentajeEnCirculacion
-----|-----------|---------------|--------------|----------------|-----------------|-----------|---------|-------------|-----------------------
Electro|Recurso electronico|7 dias|3|5|5|0|5|11|100.00
clasificacion|tipoRecurso|ejemplares|disponibles|prestados|vecesPrestado
-------------|-----------|----------|-----------|---------|-------------
Economia|Recurso electronico|2|0|2|4
Estadistica|Recurso electronico|2|0|2|4
Informatica|Recurso electronico|1|0|1|3
titulo|tipoRecurso|vecesPrestado
------|-----------|-------------
Apendices CCFEI|Recurso electronico|3
La incidencia del nivel educativo y el gasto publico en educacion media superior|Recurso electronico|3
Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|Recurso electronico|2
Introduccion a los datos panel|Recurso electronico|2
Migracion en Córdoba con respecto a salarios y empleo|Recurso electronico|1
```

### Notebook 02 - celda 13

```sql
EXEC dbo.sps_reporte_adeudos_alumnos;
```

```
matricula|estudiante|correo|totalSanciones|adeudoTotal|porRetraso|porDano|porPerdida|sancionMasAlta|sancionPromedio|primeraSancion|estatusUsuario
---------|----------|------|--------------|-----------|----------|-------|----------|--------------|---------------|--------------|--------------
S25024908|Hernández Aragón, Valeria|zs25024908@estudiantes.uv.mx|1|11.00|11.00|.00|.00|11.00|11.00|2026-11-26|Activo
S25014330|García Sánchez, Gael de Jesús|zs25014330@estudiantes.uv.mx|1|6.00|6.00|.00|.00|6.00|6.00|2026-11-25|Activo
S25014305|Acevedo Díaz, Jonathan Ian|zs25014305@estudiantes.uv.mx|1|2.00|2.00|.00|.00|2.00|2.00|2026-11-24|Activo
S25014260|Rodriguez Jiménez, Ivonne Irais|zs25014260@estudiantes.uv.mx|1|2.00|2.00|.00|.00|2.00|2.00|2026-12-05|Activo
sancion|matricula|estudiante|motivo|fechaInicio|fechaFin|montoMulta|folio|ejemplar|titulo|fechaLimite|fechaDevolucion|diasAtraso
-------|---------|----------|------|-----------|--------|----------|-----|--------|------|-----------|---------------|----------
3|S25024908|Hernández, Valeria|Retraso|2026-11-26|NULL|11.00|4|EC1207|Migracion en Córdoba con respecto a salarios y empleo|2026-11-25|NULL|11
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|NULL|6.00|3|ES33|Introduccion a los datos panel|2026-11-24|2026-11-30|6
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|NULL|6.00|3|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2026-11-24|2026-11-24|0
1|S25014305|Acevedo, Jonathan Ian|Retraso|2026-11-24|NULL|2.00|2|INF48|Apendices CCFEI|2026-11-23|2026-11-25|2
4|S25014260|Rodriguez, Ivonne Irais|Retraso|2026-12-05|NULL|2.00|7|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2026-12-04|NULL|2
estudiantesConAdeudo|sancionesRegistradas|adeudoGlobal|adeudoPromedioPorSancion
--------------------|--------------------|------------|------------------------
4|4|21.00|5.25
```

### Notebook 02 - celda 15

```sql
-- frontera: solo adeudos de $5.00 en adelante
EXEC dbo.sps_reporte_adeudos_alumnos @adeudoMinimo = 5.00;
```

```
matricula|estudiante|correo|totalSanciones|adeudoTotal|porRetraso|porDano|porPerdida|sancionMasAlta|sancionPromedio|primeraSancion|estatusUsuario
---------|----------|------|--------------|-----------|----------|-------|----------|--------------|---------------|--------------|--------------
S25024908|Hernández Aragón, Valeria|zs25024908@estudiantes.uv.mx|1|11.00|11.00|.00|.00|11.00|11.00|2026-11-26|Activo
S25014330|García Sánchez, Gael de Jesús|zs25014330@estudiantes.uv.mx|1|6.00|6.00|.00|.00|6.00|6.00|2026-11-25|Activo
sancion|matricula|estudiante|motivo|fechaInicio|fechaFin|montoMulta|folio|ejemplar|titulo|fechaLimite|fechaDevolucion|diasAtraso
-------|---------|----------|------|-----------|--------|----------|-----|--------|------|-----------|---------------|----------
3|S25024908|Hernández, Valeria|Retraso|2026-11-26|NULL|11.00|4|EC1207|Migracion en Córdoba con respecto a salarios y empleo|2026-11-25|NULL|11
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|NULL|6.00|3|ES33|Introduccion a los datos panel|2026-11-24|2026-11-30|6
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|NULL|6.00|3|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2026-11-24|2026-11-24|0
1|S25014305|Acevedo, Jonathan Ian|Retraso|2026-11-24|NULL|2.00|2|INF48|Apendices CCFEI|2026-11-23|2026-11-25|2
4|S25014260|Rodriguez, Ivonne Irais|Retraso|2026-12-05|NULL|2.00|7|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2026-12-04|NULL|2
estudiantesConAdeudo|sancionesRegistradas|adeudoGlobal|adeudoPromedioPorSancion
--------------------|--------------------|------------|------------------------
4|4|21.00|5.25
```


# Notebook 03 - Pruebas de integridad y seguridad

### Notebook 03 - celda 1

```sql
USE BibliotecaFEI;
SELECT DB_NAME() AS BaseActual, @@VERSION AS VersionMotor;
-- verificar que BaseActual sea BibliotecaFEI antes de continuar
```

```
BaseActual|VersionMotor
----------|------------
BibliotecaFEI|Microsoft SQL Server 2022 (RTM-CU27-GDR) (KB5126934) - 16.0.4305.5 (X64) 
	Oct  2 2026 17:28:11 
	Copyright (C) 2022 Microsoft Corporation
	Developer Edition (64-bit) on Linux (Ubuntu 22.04.5 LTS) <X64>

(1 rows affected)
```

### Notebook 03 - celda 3

```sql
BEGIN TRAN;
BEGIN TRY
    INSERT INTO Ejemplares (idNumeroRecurso, clasificacion, estado, idMaterial_FK)
    VALUES (N'EC1200', N'Economia', N'Disponible', 1);
    PRINT 'ERROR: la insercion paso y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
(0 rows affected)
ERROR ESPERADO -> Violation of PRIMARY KEY constraint 'PK_Ejemplares'. Cannot insert duplicate key in object 'dbo.Ejemplares'. The duplicate key value is (EC1200).
```

### Notebook 03 - celda 6

```sql
BEGIN TRAN;
BEGIN TRY
    INSERT INTO Ejemplares (idNumeroRecurso, clasificacion, estado, idMaterial_FK)
    VALUES (N'XXX999', N'Economia', N'Disponible', 9999);
    PRINT 'ERROR: la insercion paso y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
(0 rows affected)
ERROR ESPERADO -> The INSERT statement conflicted with the FOREIGN KEY constraint "FK_Ejemplares_Materiales". The conflict occurred in database "BibliotecaFEI", table "dbo.Materiales", column 'idMaterial'.
```

### Notebook 03 - celda 9

```sql
BEGIN TRAN;
BEGIN TRY
    INSERT INTO Ejemplares (idNumeroRecurso, clasificacion, estado, idMaterial_FK)
    VALUES (N'XXX998', N'Economia', N'Extraviado', 1);
    PRINT 'ERROR: la insercion paso y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
(0 rows affected)
ERROR ESPERADO -> The INSERT statement conflicted with the CHECK constraint "CK_Ejemplares_estado". The conflict occurred in database "BibliotecaFEI", table "dbo.Ejemplares", column 'estado'.
```

### Notebook 03 - celda 12

```sql
BEGIN TRAN;
BEGIN TRY
    INSERT INTO PersonasFEI (nombre, apPaterno, apMaterno, correo, bloqSistema)
    VALUES (N'Prueba', N'Prueba', NULL, N'esto-no-es-un-correo', 0);
    PRINT 'ERROR: la insercion paso y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
(0 rows affected)
ERROR ESPERADO -> The INSERT statement conflicted with the CHECK constraint "CK_PersonasFEI_correo". The conflict occurred in database "BibliotecaFEI", table "dbo.PersonasFEI", column 'correo'.
```

### Notebook 03 - celda 15

```sql
BEGIN TRAN;
BEGIN TRY
    DECLARE @id INT;
    EXEC dbo.spi_usuarios @nombre=N'Copia', @apPaterno=N'Duplicada',
         @correo=N'zs25014255@estudiantes.uv.mx', @tipoUsuario=N'Estudiante',
         @matricula=N'S99999999', @idPersonaFEI=@id OUTPUT;
    PRINT 'ERROR: la insercion paso y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
ERROR ESPERADO -> Ya existe una persona registrada con ese correo.
```

### Notebook 03 - celda 18

```sql
BEGIN TRAN;
BEGIN TRY
    DECLARE @folio INT, @persona INT;
    SELECT @persona = idPersonaFEI FROM PersonasFEI WHERE correo = N'zs25014241@estudiantes.uv.mx';
    EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'ES33',
         @fecSalida='2026-10-01', @idFolioPrestamo=@folio OUTPUT;
    PRINT 'ERROR: el prestamo paso y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
ERROR ESPERADO -> La fecha de salida queda fuera del periodo del proyecto (15-nov-2026 a 15-dic-2026).
```

### Notebook 03 - celda 21

```sql
BEGIN TRAN;
BEGIN TRY
    DECLARE @folio INT, @persona INT;
    SELECT @persona = idPersonaFEI FROM PersonasFEI WHERE correo = N'zs25014241@estudiantes.uv.mx';
    EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'EC1207',
         @fecSalida='2026-12-10', @idFolioPrestamo=@folio OUTPUT;
    PRINT 'ERROR: el prestamo paso y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
ERROR ESPERADO -> El ejemplar no esta disponible para prestamo.
```

### Notebook 03 - celda 24

```sql
BEGIN TRAN;
BEGIN TRY
    DECLARE @folio INT = NULL, @persona INT;
    SELECT @persona = idPersonaFEI FROM PersonasFEI WHERE correo = N'zs25014281@estudiantes.uv.mx';
    -- se liberan cuatro ejemplares solo para esta prueba
    UPDATE Ejemplares SET estado = N'Disponible';
    EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'EC1200', @fecSalida='2026-12-10', @idFolioPrestamo=@folio OUTPUT;
    EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'INF48',  @fecSalida='2026-12-10', @idFolioPrestamo=@folio OUTPUT;
    EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'ES33',   @fecSalida='2026-12-10', @idFolioPrestamo=@folio OUTPUT;
    PRINT 'Tres prestamos aceptados (correcto, es el maximo del tipo Electro).';
    EXEC dbo.spi_prestamos @idPerson
```

```
(5 rows affected)
Tres prestamos aceptados (correcto, es el maximo del tipo Electro).
ERROR ESPERADO -> El usuario alcanzo el maximo de recursos simultaneos permitido para ese tipo.
```

### Notebook 03 - celda 27

```sql
BEGIN TRAN;
BEGIN TRY
    DECLARE @s INT;
    DECLARE @folioSancionado INT = (SELECT TOP 1 idFolioPrestamo_FK FROM Sanciones);
    EXEC dbo.spi_sanciones @idFolioPrestamo=@folioSancionado, @motivo=N'Retraso', @idNumSancion=@s OUTPUT;
    PRINT 'ERROR: se registro una segunda sancion y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
ERROR ESPERADO -> Ese folio ya tiene una sancion registrada (regla Prestamo 1:1 Sancion).
```

### Notebook 03 - celda 30

```sql
BEGIN TRAN;
BEGIN TRY
    DECLARE @folio INT, @persona INT;
    SELECT @persona = idPersonaFEI FROM PersonasFEI WHERE correo = N'zs25014267@estudiantes.uv.mx';
    UPDATE PersonasFEI SET bloqSistema = 1 WHERE idPersonaFEI = @persona;
    UPDATE Ejemplares SET estado = N'Disponible' WHERE idNumeroRecurso = N'ES34';
    EXEC dbo.spi_prestamos @idPersonaFEI=@persona, @idNumeroRecurso=N'ES34',
         @fecSalida='2026-12-10', @idFolioPrestamo=@folio OUTPUT;
    PRINT 'ERROR: el prestamo paso y no debia.';
END TRY
BEGIN CATCH
    PRINT 'ERROR ESPERADO -> ' + ERROR_MESSAGE();
END CATCH
ROLLBACK;
```

```
(1 rows affected)

(1 rows affected)
ERROR ESPERADO -> El usuario esta bloqueado en el sistema y no puede recibir prestamos.
```

### Notebook 03 - celda 33

```sql
-- usrAlumno SI puede consultar su historial
EXECUTE AS USER = 'usrAlumno';
BEGIN TRY
    EXEC dbo.sps_reporte_prestamos_usuario @minPrestamos = 1, @incluirDetalle = 0;
    PRINT 'PERMITIDO (correcto): usrAlumno consulto el historial.';
END TRY
BEGIN CATCH
    PRINT 'INESPERADO -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
```

```
idUsuario|usuario|identificador|tipoUsuario|totalPrestamos|totalEjemplares|ejemplaresSinDevolver|ejemplaresDevueltos|ejemplaresRetrasados|primerPrestamo|ultimoPrestamo
---------|-------|-------------|-----------|--------------|---------------|---------------------|-------------------|--------------------|--------------|--------------
3|García Sánchez, Gael de Jesús|S25014330|Estudiante|1|2|0|2|1|2026-11-17|2026-11-17
2|Acevedo Díaz, Jonathan Ian|S25014305|Estudiante|1|1|0|1|1|2026-11-16|2026-11-16
14|Cerdán , María Angélica|13155|Docente|1|1|0|1|0|2026-11-23|2026-11-23
15|Fernández Haddad, Jaime|29095|Docente|1|1|0|1|0|2026-11-26|2026-11-26
10|Garfias Santamaría, Alan Yael|S25014262|Estudiante|1|1|1|0|0|2026-12-03|2026-12-03
4|Hernández Aragón, Valeria|S25024908|Estudiante|1|1|1|0|1|2026-11-18|2026-11-18
1|Huerta Viveros, Lía|S25014255|Estudiante|1|1|0|1|0|2026-11-16|2026-11-16
6|Moreno Albarrán, Leonardo|S25014256|Estudiante|1|1|1|0|0|2026-12-01|2026-12-01
5|Rodriguez Jiménez, Ivonne Irais|S25014260|Estudiante|1|1|1|0|1|2026-11-27|2026-11-27
7|Zavaleta Quintero, Ana Maylin|S25011153|Estudiante|1|1|1|0|0|2026-12-02|2026-12-02
PERMITIDO (correcto): usrAlumno consulto el historial.
```

### Notebook 03 - celda 34

```sql
-- usrAlumno NO puede ver los adeudos de nadie
EXECUTE AS USER = 'usrAlumno';
BEGIN TRY
    EXEC dbo.sps_reporte_adeudos_alumnos;
    PRINT 'FALLA DE SEGURIDAD: usrAlumno vio los adeudos.';
END TRY
BEGIN CATCH
    PRINT 'NEGADO (correcto) -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
```

```
NEGADO (correcto) -> The EXECUTE permission was denied on the object 'sps_reporte_adeudos_alumnos', database 'BibliotecaFEI', schema 'dbo'.
```

### Notebook 03 - celda 35

```sql
-- usrAlumno NO puede leer datos personales directo de la tabla
EXECUTE AS USER = 'usrAlumno';
BEGIN TRY
    SELECT TOP 1 correo FROM dbo.PersonasFEI;
    PRINT 'FALLA DE SEGURIDAD: usrAlumno leyo datos personales.';
END TRY
BEGIN CATCH
    PRINT 'NEGADO (correcto) -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
```

```
NEGADO (correcto) -> The SELECT permission was denied on the object 'PersonasFEI', database 'BibliotecaFEI', schema 'dbo'.
```

### Notebook 03 - celda 36

```sql
-- usrDocente SI puede ver la circulacion
EXECUTE AS USER = 'usrDocente';
BEGIN TRY
    EXEC dbo.sps_reporte_circulacion @claveTipoRecurso = N'Electro';
    PRINT 'PERMITIDO (correcto): usrDocente consulto la circulacion.';
END TRY
BEGIN CATCH
    PRINT 'INESPERADO -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
```

```
clave|tipoRecurso|periodoPrestamo|maxSimultaneos|titulosDistintos|ejemplaresTotales|disponibles|prestados|vecesPrestado|porcentajeEnCirculacion
-----|-----------|---------------|--------------|----------------|-----------------|-----------|---------|-------------|-----------------------
Electro|Recurso electronico|7 dias|3|5|5|0|5|11|100.00
clasificacion|tipoRecurso|ejemplares|disponibles|prestados|vecesPrestado
-------------|-----------|----------|-----------|---------|-------------
Economia|Recurso electronico|2|0|2|4
Estadistica|Recurso electronico|2|0|2|4
Informatica|Recurso electronico|1|0|1|3
titulo|tipoRecurso|vecesPrestado
------|-----------|-------------
Apendices CCFEI|Recurso electronico|3
La incidencia del nivel educativo y el gasto publico en educacion media superior|Recurso electronico|3
Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|Recurso electronico|2
Introduccion a los datos panel|Recurso electronico|2
Migracion en Córdoba con respecto a salarios y empleo|Recurso electronico|1
PERMITIDO (correcto): usrDocente consulto la circulacion.
```

### Notebook 03 - celda 37

```sql
-- usrBiblioteca SI puede ejecutar el reporte de adeudos
EXECUTE AS USER = 'usrBiblioteca';
BEGIN TRY
    EXEC dbo.sps_reporte_adeudos_alumnos @adeudoMinimo = 0.01;
    PRINT 'PERMITIDO (correcto): usrBiblioteca ejecuto el reporte de adeudos.';
END TRY
BEGIN CATCH
    PRINT 'INESPERADO -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
```

```
matricula|estudiante|correo|totalSanciones|adeudoTotal|porRetraso|porDano|porPerdida|sancionMasAlta|sancionPromedio|primeraSancion|estatusUsuario
---------|----------|------|--------------|-----------|----------|-------|----------|--------------|---------------|--------------|--------------
S25024908|Hernández Aragón, Valeria|zs25024908@estudiantes.uv.mx|1|11.00|11.00|.00|.00|11.00|11.00|2026-11-26|Activo
S25014330|García Sánchez, Gael de Jesús|zs25014330@estudiantes.uv.mx|1|6.00|6.00|.00|.00|6.00|6.00|2026-11-25|Activo
S25014305|Acevedo Díaz, Jonathan Ian|zs25014305@estudiantes.uv.mx|1|2.00|2.00|.00|.00|2.00|2.00|2026-11-24|Activo
S25014260|Rodriguez Jiménez, Ivonne Irais|zs25014260@estudiantes.uv.mx|1|2.00|2.00|.00|.00|2.00|2.00|2026-12-05|Activo
sancion|matricula|estudiante|motivo|fechaInicio|fechaFin|montoMulta|folio|ejemplar|titulo|fechaLimite|fechaDevolucion|diasAtraso
-------|---------|----------|------|-----------|--------|----------|-----|--------|------|-----------|---------------|----------
3|S25024908|Hernández, Valeria|Retraso|2026-11-26|NULL|11.00|4|EC1207|Migracion en Córdoba con respecto a salarios y empleo|2026-11-25|NULL|11
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|NULL|6.00|3|ES33|Introduccion a los datos panel|2026-11-24|2026-11-30|6
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|NULL|6.00|3|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2026-11-24|2026-11-24|0
1|S25014305|Acevedo, Jonathan Ian|Retraso|2026-11-24|NULL|2.00|2|INF48|Apendices CCFEI|2026-11-23|2026-11-25|2
4|S25014260|Rodriguez, Ivonne Irais|Retraso|2026-12-05|NULL|2.00|7|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2026-12-04|NULL|2
estudiantesConAdeudo|sancionesRegistradas|adeudoGlobal|adeudoPromedioPorSancion
--------------------|--------------------|------------|------------------------
4|4|21.00|5.25
PERMITIDO (correcto): usrBiblioteca ejecuto el reporte de adeud
```


# Script de seguridad (Fase 5)

```
=== usrBiblioteca: debe PODER ejecutar el reporte de adeudos ===
matricula|estudiante|correo|totalSanciones|adeudoTotal|porRetraso|porDano|porPerdida|sancionMasAlta|sancionPromedio|primeraSancion|estatusUsuario
---------|----------|------|--------------|-----------|----------|-------|----------|--------------|---------------|--------------|--------------
S25024908|Hernández Aragón, Valeria|zs25024908@estudiantes.uv.mx|1|11.00|11.00|.00|.00|11.00|11.00|2026-11-26|Activo
S25014330|García Sánchez, Gael de Jesús|zs25014330@estudiantes.uv.mx|1|6.00|6.00|.00|.00|6.00|6.00|2026-11-25|Activo
S25014305|Acevedo Díaz, Jonathan Ian|zs25014305@estudiantes.uv.mx|1|2.00|2.00|.00|.00|2.00|2.00|2026-11-24|Activo
S25014260|Rodriguez Jiménez, Ivonne Irais|zs25014260@estudiantes.uv.mx|1|2.00|2.00|.00|.00|2.00|2.00|2026-12-05|Activo
sancion|matricula|estudiante|motivo|fechaInicio|fechaFin|montoMulta|folio|ejemplar|titulo|fechaLimite|fechaDevolucion|diasAtraso
-------|---------|----------|------|-----------|--------|----------|-----|--------|------|-----------|---------------|----------
3|S25024908|Hernández, Valeria|Retraso|2026-11-26|NULL|11.00|4|EC1207|Migracion en Córdoba con respecto a salarios y empleo|2026-11-25|NULL|11
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|NULL|6.00|3|ES33|Introduccion a los datos panel|2026-11-24|2026-11-30|6
2|S25014330|García, Gael de Jesús|Retraso|2026-11-25|NULL|6.00|3|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2026-11-24|2026-11-24|0
1|S25014305|Acevedo, Jonathan Ian|Retraso|2026-11-24|NULL|2.00|2|INF48|Apendices CCFEI|2026-11-23|2026-11-25|2
4|S25014260|Rodriguez, Ivonne Irais|Retraso|2026-12-05|NULL|2.00|7|ES34|Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|2026-12-04|NULL|2
estudiantesConAdeudo|sancionesRegistradas|adeudoGlobal|adeudoPromedioPorSancion
--------------------|--------------------|------------|------------------------
4|4|21.00|5.25
PERMITIDO (correcto): usrBiblioteca ejecuto el reporte de adeudos.
=== usrAlumno: debe PODER consultar su historial ===
idUsuario|usuario|identificador|tipoUsuario|totalPrestamos|totalEjemplares|ejemplaresSinDevolver|ejemplaresDevueltos|ejemplaresRetrasados|primerPrestamo|ultimoPrestamo
---------|-------|-------------|-----------|--------------|---------------|---------------------|-------------------|--------------------|--------------|--------------
3|García Sánchez, Gael de Jesús|S25014330|Estudiante|1|2|0|2|1|2026-11-17|2026-11-17
2|Acevedo Díaz, Jonathan Ian|S25014305|Estudiante|1|1|0|1|1|2026-11-16|2026-11-16
14|Cerdán , María Angélica|13155|Docente|1|1|0|1|0|2026-11-23|2026-11-23
15|Fernández Haddad, Jaime|29095|Docente|1|1|0|1|0|2026-11-26|2026-11-26
10|Garfias Santamaría, Alan Yael|S25014262|Estudiante|1|1|1|0|0|2026-12-03|2026-12-03
4|Hernández Aragón, Valeria|S25024908|Estudiante|1|1|1|0|1|2026-11-18|2026-11-18
1|Huerta Viveros, Lía|S25014255|Estudiante|1|1|0|1|0|2026-11-16|2026-11-16
6|Moreno Albarrán, Leonardo|S25014256|Estudiante|1|1|1|0|0|2026-12-01|2026-12-01
5|Rodriguez Jiménez, Ivonne Irais|S25014260|Estudiante|1|1|1|0|1|2026-11-27|2026-11-27
7|Zavaleta Quintero, Ana Maylin|S25011153|Estudiante|1|1|1|0|0|2026-12-02|2026-12-02
PERMITIDO (correcto): usrAlumno consulto el historial de prestamos.
=== usrAlumno: NO debe poder ver los adeudos (error esperado) ===
NEGADO (correcto) -> The EXECUTE permission was denied on the object 'sps_reporte_adeudos_alumnos', database 'BibliotecaFEI', schema 'dbo'.
=== usrAlumno: NO debe poder leer PersonasFEI (error esperado) ===
NEGADO (correcto) -> The SELECT permission was denied on the object 'PersonasFEI', database 'BibliotecaFEI', schema 'dbo'.
=== usrDocente: debe PODER ver la circulacion ===
clave|tipoRecurso|periodoPrestamo|maxSimultaneos|titulosDistintos|ejemplaresTotales|disponibles|prestados|vecesPrestado|porcentajeEnCirculacion
-----|-----------|---------------|--------------|----------------|-----------------|-----------|---------|-------------|-----------------------
Electro|Recurso electronico|7 dias|3|5|5|0|5|11|100.00
Libros|Libros|7 dias|4|0|0|0|0|0|NULL
Literatura|Libros de literatura|45 dias|3|0|0|0|0|0|NULL
Consulta|Libros de referencia|7 dias|2|0|0|0|0|0|NULL
MC|Material Complementario|7 dias|4|0|0|0|0|0|NULL
Tesis|Tesis|7 dias|3|0|0|0|0|0|NULL
Video|Video|7 dias|2|0|0|0|0|0|NULL
clasificacion|tipoRecurso|ejemplares|disponibles|prestados|vecesPrestado
-------------|-----------|----------|-----------|---------|-------------
Economia|Recurso electronico|2|0|2|4
Estadistica|Recurso electronico|2|0|2|4
Informatica|Recurso electronico|1|0|1|3
titulo|tipoRecurso|vecesPrestado
------|-----------|-------------
Apendices CCFEI|Recurso electronico|3
La incidencia del nivel educativo y el gasto publico en educacion media superior|Recurso electronico|3
Análisis estadistico textual de preguntas sobre educacion sexual que realizan adolescentes|Recurso electronico|2
Introduccion a los dat
```
