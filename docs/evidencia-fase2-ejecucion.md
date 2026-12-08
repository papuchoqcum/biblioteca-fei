# Evidencia de ejecución — Fase 2 (DDL)

**Fecha de ejecución:** 30 de noviembre de 2026
**Entorno:** contenedor Docker `sql_server_fei`, puerto 1433
**Motor:** Microsoft SQL Server 2022 (RTM-CU27-GDR) 16.0.4305.5, Developer Edition (64-bit) on Linux (Ubuntu 22.04.5 LTS)

Los dos scripts de `02_programmability/01_ddl/` se ejecutaron completos **sin un solo error**.

---

## 1. `01_create_database.sql`

```
VersionMotor                                   BaseActual
---------------------------------------------  ----------
Microsoft SQL Server 2022 (RTM-CU27-GDR) ...   master

Changed database context to 'BibliotecaFEI'.

BaseActual
-------------
BibliotecaFEI
```

## 2. `02_create_tables.sql` — tablas creadas (19)

```
Tabla
-----
Autores
Carreras
DetallesPrestamos
Discos
Editoriales
Ejemplares
Estudiantes
Libros
Mapas
Materiales
MaterialesAutores
PersonasFEI
Prestamos
Profesores
Revistas
Sanciones
Tesis
TiposRecurso
TiposUsuario

(19 rows affected)
```

## 3. Constraints nombradas creadas (70 en total)

```
Tipo                    |Total
------------------------|-----
CHECK_CONSTRAINT        |17
DEFAULT_CONSTRAINT      |3
FOREIGN_KEY_CONSTRAINT  |19
PRIMARY_KEY_CONSTRAINT  |19
UNIQUE_CONSTRAINT       |12
```

## 4. Pruebas de integridad (errores esperados)

Se ejecutaron dentro de una transacción con `ROLLBACK`, así que la base quedó limpia.
Estos son los **errores esperados** que pide el notebook `03_pruebas_integridad.ipynb`:

**Prueba 1 — `diasPrestamo = 0` en `TiposRecurso`:** rechazado correctamente.
```
The INSERT statement conflicted with the CHECK constraint "CK_TiposRecurso_diasPrestamo".
The conflict occurred in database "BibliotecaFEI", table "dbo.TiposRecurso", column 'diasPrestamo'.
```

**Prueba 2 — correo sin formato válido en `PersonasFEI`:** rechazado correctamente.
```
The INSERT statement conflicted with the CHECK constraint "CK_PersonasFEI_correo".
The conflict occurred in database "BibliotecaFEI", table "dbo.PersonasFEI", column 'correo'.
```

**Prueba 3 — estudiante con `idCarrera_FK` inexistente:** rechazado correctamente.
```
The INSERT statement conflicted with the FOREIGN KEY constraint "FK_Estudiantes_Carreras".
The conflict occurred in database "BibliotecaFEI", table "dbo.Carreras", column 'idCarrera'.
```

---

**Nota:** esta evidencia se generó desde la línea de comandos con `sqlcmd` dentro del
contenedor. Para la entrega final hay que volver a ejecutar lo mismo **desde el notebook de
SQL en VS Code** (kernel `sql-notebook`) y guardar el `.ipynb` con los outputs visibles, más
las capturas del contenedor de Docker corriendo, porque eso es lo que el profe evalúa.
