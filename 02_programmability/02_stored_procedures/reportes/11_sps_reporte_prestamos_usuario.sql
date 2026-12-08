USE BibliotecaFEI;
GO
/* Procedimiento: dbo.sps_reporte_prestamos_usuario
Objetivo: Reporte oficial 1. Historial y conteo de prestamos por usuario.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-06
Parametros:
  @idPersonaFEI  INT = NULL   NULL = todos los usuarios
  @minPrestamos  INT = 0      filtro HAVING sobre el conteo
  @incluirDetalle BIT = 1     agrega el historial linea por linea
Resultado:
  conjunto 1 (resumen): usuario, tipo, total de prestamos, ejemplares, cuantos
      sigue debiendo, cuantos devolvio, cuantos trae retrasados y las fechas
      del primero y del ultimo prestamo.
  conjunto 2 (detalle): una fila por ejemplar prestado.
Tecnicas usadas: INNER JOIN y LEFT JOIN entre seis tablas, funciones de
      agregacion COUNT / MIN / MAX / SUM con CASE, GROUP BY y HAVING.
Nota: se usa LEFT JOIN desde PersonasFEI para que los usuarios entrevistados
      que todavia no tienen prestamos tambien aparezcan con conteo 0; el
      filtro @minPrestamos permite excluirlos cuando solo interesan los activos.
Pruebas: valida (sin filtros), frontera (@minPrestamos = 0 muestra a todos),
      invalida (@idPersonaFEI inexistente devuelve conjunto vacio).
*/
CREATE OR ALTER PROCEDURE dbo.sps_reporte_prestamos_usuario
    @idPersonaFEI    INT = NULL,
    @minPrestamos    INT = 0,
    @incluirDetalle  BIT = 1
AS
BEGIN
    SET NOCOUNT ON;

    -- conjunto 1: resumen por usuario
    SELECT
        per.idPersonaFEI                                   AS idUsuario,
        per.apPaterno + ' ' + ISNULL(per.apMaterno,'') + ', ' + per.nombre AS usuario,
        ISNULL(est.matricula, pro.numPersonal)             AS identificador,
        -- el tipo se toma de la ficha de la persona, no del prestamo: un
        -- entrevistado sin prestamos sigue siendo estudiante o docente.
        ISNULL(tu.tipoUsuario,
               CASE WHEN est.matricula  IS NOT NULL THEN 'Estudiante'
                    WHEN pro.numPersonal IS NOT NULL THEN 'Docente'
                    ELSE 'Sin clasificar' END)                 AS tipoUsuario,
        COUNT(DISTINCT p.idFolioPrestamo)                  AS totalPrestamos,
        COUNT(dp.idNumeroRecurso_FK)                       AS totalEjemplares,
        -- los tres contadores piden que exista renglon en DetallesPrestamos:
        -- sin esa condicion, el renglon fantasma que deja el LEFT JOIN en los
        -- usuarios sin prestamos se contaria como un ejemplar sin devolver.
        SUM(CASE WHEN dp.idNumeroRecurso_FK IS NOT NULL
                  AND dp.fechaDevolucion IS NULL THEN 1 ELSE 0 END) AS ejemplaresSinDevolver,
        SUM(CASE WHEN dp.fechaDevolucion IS NOT NULL THEN 1 ELSE 0 END) AS ejemplaresDevueltos,
        -- (este ya era correcto: IS NOT NULL descarta el renglon fantasma)
        SUM(CASE WHEN dp.estatus = 'Retrasado' THEN 1 ELSE 0 END)   AS ejemplaresRetrasados,
        MIN(dp.fecSalida)                                  AS primerPrestamo,
        MAX(dp.fecSalida)                                  AS ultimoPrestamo
    FROM PersonasFEI per
    LEFT JOIN Estudiantes       est ON per.idPersonaFEI = est.idPersonaFEI_FK
    LEFT JOIN Profesores        pro ON per.idPersonaFEI = pro.idPersonaFEI_FK
    LEFT JOIN Prestamos         p   ON per.idPersonaFEI = p.idPersonaFEI_FK
    LEFT JOIN TiposUsuario      tu  ON p.idTipoUsuario_FK = tu.idTipoUsuario
    LEFT JOIN DetallesPrestamos dp  ON p.idFolioPrestamo = dp.idFolioPrestamo_FK
    WHERE (@idPersonaFEI IS NULL OR per.idPersonaFEI = @idPersonaFEI)
    GROUP BY per.idPersonaFEI, per.apPaterno, per.apMaterno, per.nombre,
             est.matricula, pro.numPersonal, tu.tipoUsuario
    HAVING COUNT(DISTINCT p.idFolioPrestamo) >= @minPrestamos
    ORDER BY totalEjemplares DESC, usuario;

    -- conjunto 2: historial detallado
    IF @incluirDetalle = 1
        SELECT
            per.apPaterno + ', ' + per.nombre AS usuario,
            p.idFolioPrestamo                 AS folio,
            p.modalidad,
            e.idNumeroRecurso                 AS ejemplar,
            m.titulo,
            tr.descripcionTipoRecurso         AS tipoRecurso,
            dp.fecSalida,
            dp.fechaLimite,
            dp.fechaDevolucion,
            dp.estatus,
            DATEDIFF(DAY, dp.fechaLimite, ISNULL(dp.fechaDevolucion, CAST(GETDATE() AS DATE))) AS diasAtraso
        FROM DetallesPrestamos dp
        INNER JOIN Prestamos    p   ON dp.idFolioPrestamo_FK = p.idFolioPrestamo
        INNER JOIN PersonasFEI  per ON p.idPersonaFEI_FK = per.idPersonaFEI
        INNER JOIN Ejemplares   e   ON dp.idNumeroRecurso_FK = e.idNumeroRecurso
        INNER JOIN Materiales   m   ON e.idMaterial_FK = m.idMaterial
        INNER JOIN TiposRecurso tr  ON m.idTipoRecurso_FK = tr.idTipoRecurso
        WHERE (@idPersonaFEI IS NULL OR per.idPersonaFEI = @idPersonaFEI)
        ORDER BY per.apPaterno, p.idFolioPrestamo, dp.fecSalida;
END;
GO
