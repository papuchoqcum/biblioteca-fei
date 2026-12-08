USE BibliotecaFEI;
GO
/* ============================================================
   Fase 5 (DCL) - Usuarios, roles y permisos
   Autor: Luis (Student CEO) | Requerimientos/RN: RF-09, RT-03
   Con apoyo de la Inteligencia Artificial "Claude", mediante su versión "Pro" con "ClaudeCode" 
   ------------------------------------------------------------
   Decision importante sobre credenciales:
   los tres usuarios se crean WITHOUT LOGIN, es decir, existen dentro de la
   base pero no tienen contrasena asociada. Se hace asi por dos razones:
     1. el README prohibe subir credenciales al repositorio, y un
        CREATE LOGIN ... WITH PASSWORD dejaria una contrasena en el historial
        de Git para siempre;
     2. para probar permisos no hace falta iniciar sesion: con
        EXECUTE AS USER = '...' el motor evalua los permisos exactamente
        igual que si la persona se hubiera conectado.
   Si mas adelante se necesita conexion real desde VS Code, cada quien crea
   su LOGIN en su servidor local y lo mapea a estos usuarios, sin subir la
   contrasena al repositorio.
   ------------------------------------------------------------
   Perfiles:
     usrBiblioteca -> personal de la biblioteca. Opera todo el sistema.
     usrAlumno     -> estudiante. Solo consulta su propio historial.
     usrDocente    -> docente. Consulta historial y circulacion, no adeudos.
   Principio aplicado: minimo privilegio. Nadie toca las tablas de forma
   directa; todo pasa por los procedimientos almacenados.
   ============================================================ */

-- celda 1: limpiar ejecuciones anteriores (hace el script re-ejecutable)
IF DATABASE_PRINCIPAL_ID('usrBiblioteca') IS NOT NULL DROP USER usrBiblioteca;
IF DATABASE_PRINCIPAL_ID('usrAlumno')     IS NOT NULL DROP USER usrAlumno;
IF DATABASE_PRINCIPAL_ID('usrDocente')    IS NOT NULL DROP USER usrDocente;
IF DATABASE_PRINCIPAL_ID('rolBiblioteca') IS NOT NULL DROP ROLE rolBiblioteca;
IF DATABASE_PRINCIPAL_ID('rolAlumno')     IS NOT NULL DROP ROLE rolAlumno;
IF DATABASE_PRINCIPAL_ID('rolDocente')    IS NOT NULL DROP ROLE rolDocente;
GO

-- celda 2: crear los tres usuarios de base de datos
CREATE USER usrBiblioteca WITHOUT LOGIN;
CREATE USER usrAlumno     WITHOUT LOGIN;
CREATE USER usrDocente    WITHOUT LOGIN;
GO

-- celda 3: crear los roles y asignar cada usuario al suyo
CREATE ROLE rolBiblioteca;
CREATE ROLE rolAlumno;
CREATE ROLE rolDocente;
GO

ALTER ROLE rolBiblioteca ADD MEMBER usrBiblioteca;
ALTER ROLE rolAlumno     ADD MEMBER usrAlumno;
ALTER ROLE rolDocente    ADD MEMBER usrDocente;
GO

-- celda 4: permisos del personal de biblioteca (operacion completa)
GRANT EXECUTE ON dbo.spi_catalogos              TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_obra_generica          TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_libros                 TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_recursos_electronicos  TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_material_complementario TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_videos                 TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_libros_referencia      TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_libros_literatura      TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_usuarios               TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_prestamos              TO rolBiblioteca;
GRANT EXECUTE ON dbo.spa_fecha_prestamo         TO rolBiblioteca;
GRANT EXECUTE ON dbo.spi_sanciones              TO rolBiblioteca;
GRANT EXECUTE ON dbo.sps_reporte_prestamos_usuario TO rolBiblioteca;
GRANT EXECUTE ON dbo.sps_reporte_circulacion       TO rolBiblioteca;
GRANT EXECUTE ON dbo.sps_reporte_adeudos_alumnos   TO rolBiblioteca;
-- lectura directa del acervo para tareas de inventario
GRANT SELECT ON dbo.Materiales   TO rolBiblioteca;
GRANT SELECT ON dbo.Ejemplares   TO rolBiblioteca;
GRANT SELECT ON dbo.TiposRecurso TO rolBiblioteca;
GO

-- celda 5: permisos del alumno (solo su historial)
GRANT EXECUTE ON dbo.sps_reporte_prestamos_usuario TO rolAlumno;
GRANT SELECT   ON dbo.TiposRecurso                 TO rolAlumno;  -- consultar politicas
-- negaciones explicitas: un alumno no ve adeudos de nadie ni datos personales
DENY EXECUTE ON dbo.sps_reporte_adeudos_alumnos TO rolAlumno;
DENY SELECT  ON dbo.PersonasFEI                 TO rolAlumno;
DENY SELECT  ON dbo.Sanciones                   TO rolAlumno;
DENY EXECUTE ON dbo.spi_prestamos               TO rolAlumno;
GO

-- celda 6: permisos del docente (historial y circulacion, sin adeudos)
GRANT EXECUTE ON dbo.sps_reporte_prestamos_usuario TO rolDocente;
GRANT EXECUTE ON dbo.sps_reporte_circulacion       TO rolDocente;
GRANT SELECT   ON dbo.TiposRecurso                 TO rolDocente;
GRANT SELECT   ON dbo.Materiales                   TO rolDocente;
DENY  EXECUTE ON dbo.sps_reporte_adeudos_alumnos   TO rolDocente;
DENY  SELECT  ON dbo.Sanciones                     TO rolDocente;
GO

-- ============================================================
-- celda 7: PRUEBAS DE PERMISOS
-- Cada bloque muestra una operacion PERMITIDA y una NEGADA por perfil.
-- Los errores de permisos son errores esperados, no fallas del script.
-- ============================================================

PRINT '=== usrBiblioteca: debe PODER ejecutar el reporte de adeudos ===';
EXECUTE AS USER = 'usrBiblioteca';
BEGIN TRY
    EXEC dbo.sps_reporte_adeudos_alumnos @adeudoMinimo = 0.01;
    PRINT 'PERMITIDO (correcto): usrBiblioteca ejecuto el reporte de adeudos.';
END TRY
BEGIN CATCH
    PRINT 'INESPERADO -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
GO

PRINT '=== usrAlumno: debe PODER consultar su historial ===';
EXECUTE AS USER = 'usrAlumno';
BEGIN TRY
    EXEC dbo.sps_reporte_prestamos_usuario @minPrestamos = 1, @incluirDetalle = 0;
    PRINT 'PERMITIDO (correcto): usrAlumno consulto el historial de prestamos.';
END TRY
BEGIN CATCH
    PRINT 'INESPERADO -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
GO

PRINT '=== usrAlumno: NO debe poder ver los adeudos (error esperado) ===';
EXECUTE AS USER = 'usrAlumno';
BEGIN TRY
    EXEC dbo.sps_reporte_adeudos_alumnos;
    PRINT 'FALLA DE SEGURIDAD: usrAlumno pudo ver los adeudos.';
END TRY
BEGIN CATCH
    PRINT 'NEGADO (correcto) -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
GO

PRINT '=== usrAlumno: NO debe poder leer PersonasFEI (error esperado) ===';
EXECUTE AS USER = 'usrAlumno';
BEGIN TRY
    SELECT TOP 1 correo FROM dbo.PersonasFEI;
    PRINT 'FALLA DE SEGURIDAD: usrAlumno leyo datos personales.';
END TRY
BEGIN CATCH
    PRINT 'NEGADO (correcto) -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
GO

PRINT '=== usrDocente: debe PODER ver la circulacion ===';
EXECUTE AS USER = 'usrDocente';
BEGIN TRY
    EXEC dbo.sps_reporte_circulacion;
    PRINT 'PERMITIDO (correcto): usrDocente consulto la circulacion.';
END TRY
BEGIN CATCH
    PRINT 'INESPERADO -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
GO

PRINT '=== usrDocente: NO debe poder registrar prestamos (error esperado) ===';
EXECUTE AS USER = 'usrDocente';
BEGIN TRY
    DECLARE @folio INT;
    EXEC dbo.spi_prestamos @idPersonaFEI = 1, @idNumeroRecurso = 'X', 
         @fecSalida = '2026-11-20', @idFolioPrestamo = @folio OUTPUT;
    PRINT 'FALLA DE SEGURIDAD: usrDocente registro un prestamo.';
END TRY
BEGIN CATCH
    PRINT 'NEGADO (correcto) -> ' + ERROR_MESSAGE();
END CATCH
REVERT;
GO

-- celda 8: matriz de permisos resultante, como evidencia
SELECT
    dp.name            AS principal,
    dp.type_desc       AS tipo,
    perm.permission_name AS permiso,
    perm.state_desc    AS estado,
    ISNULL(OBJECT_NAME(perm.major_id), '(base de datos)') AS objeto
FROM sys.database_permissions perm
INNER JOIN sys.database_principals dp ON perm.grantee_principal_id = dp.principal_id
WHERE dp.name IN ('rolBiblioteca', 'rolAlumno', 'rolDocente')
ORDER BY dp.name, perm.state_desc, objeto;
GO
