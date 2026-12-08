USE BibliotecaFEI;
GO
/* Procedimiento: dbo.sps_reporte_circulacion
Objetivo: Reporte oficial 2. Analisis de circulacion e inventario de
          ejemplares por clasificacion.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-07
Parametros:
  @claveTipoRecurso NVARCHAR(15) = NULL   NULL = todos los tipos
  @minEjemplares    INT = 0               filtro HAVING sobre el inventario
Resultado:
  conjunto 1: inventario y circulacion agrupados por tipo de recurso, con su
      politica de prestamo al lado para poder leer el dato en contexto.
  conjunto 2: el mismo analisis abierto por clasificacion (la etiqueta del
      lomo), que es la granularidad fina que pide el enunciado.
  conjunto 3: ranking de los titulos mas prestados.
Tecnicas usadas: INNER JOIN y LEFT JOIN, COUNT, SUM con CASE, AVG, GROUP BY,
      HAVING y ORDER BY.
Nota de diseno: el inventario NO se guarda en columnas de copias dentro de
      Materiales; se calcula aqui contando Ejemplares. Asi no hay dato
      duplicado que se pueda desincronizar.
Pruebas: valida (sin filtros), frontera (@minEjemplares = 1),
      invalida (@claveTipoRecurso = 'XX' devuelve vacio).
*/
CREATE OR ALTER PROCEDURE dbo.sps_reporte_circulacion
    @claveTipoRecurso NVARCHAR(15) = NULL,
    @minEjemplares    INT = 0
AS
BEGIN
    SET NOCOUNT ON;

    -- conjunto 1: por tipo de recurso, con su politica
    SELECT
        tr.claveTipoRecurso                AS clave,
        tr.descripcionTipoRecurso          AS tipoRecurso,
        CAST(tr.diasPrestamo AS NVARCHAR(5)) + ' dias' AS periodoPrestamo,
        tr.maxRecursosPrestar              AS maxSimultaneos,
        -- los conteos de inventario van con DISTINCT: el LEFT JOIN contra
        -- DetallesPrestamos repite el ejemplar una vez por cada prestamo que
        -- ha tenido, y sin DISTINCT el inventario saldria inflado.
        COUNT(DISTINCT m.idMaterial)       AS titulosDistintos,
        COUNT(DISTINCT e.idNumeroRecurso)  AS ejemplaresTotales,
        COUNT(DISTINCT CASE WHEN e.estado = 'Disponible' THEN e.idNumeroRecurso END) AS disponibles,
        COUNT(DISTINCT CASE WHEN e.estado = 'Prestado'   THEN e.idNumeroRecurso END) AS prestados,
        COUNT(dp.idNumeroRecurso_FK)       AS vecesPrestado,
        CAST(100.0 * COUNT(DISTINCT CASE WHEN e.estado = 'Prestado' THEN e.idNumeroRecurso END)
             / NULLIF(COUNT(DISTINCT e.idNumeroRecurso), 0) AS DECIMAL(5,2)) AS porcentajeEnCirculacion
    FROM TiposRecurso tr
    LEFT JOIN Materiales        m  ON tr.idTipoRecurso = m.idTipoRecurso_FK
    LEFT JOIN Ejemplares        e  ON m.idMaterial = e.idMaterial_FK
    LEFT JOIN DetallesPrestamos dp ON e.idNumeroRecurso = dp.idNumeroRecurso_FK
    WHERE (@claveTipoRecurso IS NULL OR tr.claveTipoRecurso = @claveTipoRecurso)
    GROUP BY tr.claveTipoRecurso, tr.descripcionTipoRecurso,
             tr.diasPrestamo, tr.maxRecursosPrestar
    HAVING COUNT(e.idNumeroRecurso) >= @minEjemplares
    ORDER BY vecesPrestado DESC, tipoRecurso;

    -- conjunto 2: por clasificacion
    SELECT
        e.clasificacion,
        tr.descripcionTipoRecurso    AS tipoRecurso,
        COUNT(DISTINCT e.idNumeroRecurso) AS ejemplares,
        COUNT(DISTINCT CASE WHEN e.estado = 'Disponible' THEN e.idNumeroRecurso END) AS disponibles,
        COUNT(DISTINCT CASE WHEN e.estado = 'Prestado'   THEN e.idNumeroRecurso END) AS prestados,
        COUNT(dp.idNumeroRecurso_FK) AS vecesPrestado
    FROM Ejemplares e
    INNER JOIN Materiales        m  ON e.idMaterial_FK = m.idMaterial
    INNER JOIN TiposRecurso      tr ON m.idTipoRecurso_FK = tr.idTipoRecurso
    LEFT  JOIN DetallesPrestamos dp ON e.idNumeroRecurso = dp.idNumeroRecurso_FK
    WHERE (@claveTipoRecurso IS NULL OR tr.claveTipoRecurso = @claveTipoRecurso)
    GROUP BY e.clasificacion, tr.descripcionTipoRecurso
    ORDER BY vecesPrestado DESC, e.clasificacion;

    -- conjunto 3: titulos mas prestados
    SELECT TOP 10
        m.titulo,
        tr.descripcionTipoRecurso AS tipoRecurso,
        COUNT(dp.idNumeroRecurso_FK) AS vecesPrestado
    FROM Materiales m
    INNER JOIN TiposRecurso      tr ON m.idTipoRecurso_FK = tr.idTipoRecurso
    INNER JOIN Ejemplares        e  ON m.idMaterial = e.idMaterial_FK
    INNER JOIN DetallesPrestamos dp ON e.idNumeroRecurso = dp.idNumeroRecurso_FK
    WHERE (@claveTipoRecurso IS NULL OR tr.claveTipoRecurso = @claveTipoRecurso)
    GROUP BY m.titulo, tr.descripcionTipoRecurso
    HAVING COUNT(dp.idNumeroRecurso_FK) >= 1
    ORDER BY vecesPrestado DESC, m.titulo;
END;
GO
