-- ============================================================
-- Proyecto Integrador: Biblioteca FEI
-- Fase 2 (DDL) - Script 01: creacion de la base de datos
-- Equipo 4 | Grupo: Bases de Datos 3er Semestre | Docente: Max William Millan Martinez
-- Motor: SQL Server 2022 (contenedor Docker sql_server_fei)
-- ============================================================
-- Obligatorio: atributos camelCase, iniciando con minuscula.
-- Nota: cada bloque separado por GO se puede pegar en una celda
-- del notebook de SQL en VS Code y ejecutar por separado.

-- celda 1: verificar en que servidor estamos parados
SELECT @@VERSION AS VersionMotor, DB_NAME() AS BaseActual;
GO

-- celda 2: crear la base solo si no existe (evita error al re-ejecutar)
IF DB_ID('BibliotecaFEI') IS NULL
    CREATE DATABASE BibliotecaFEI;
GO

-- celda 3: cambiar contexto a la base creada
USE BibliotecaFEI;
GO

-- celda 4: confirmar que el contexto quedo en BibliotecaFEI
SELECT DB_NAME() AS BaseActual;
GO
