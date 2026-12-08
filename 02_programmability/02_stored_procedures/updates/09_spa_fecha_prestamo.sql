USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spa_fecha_prestamo
Objetivo: Mantener al dia la circulacion. Tiene dos modos:
  1) DEVOLUCION puntual: con @idFolioPrestamo y @idNumeroRecurso registra la
     devolucion del ejemplar, lo regresa a Disponible y marca el detalle como
     'Devuelto' o 'Retrasado' segun la fecha limite.
  2) ACTUALIZACION MASIVA (sin parametros): recorre todos los prestamos aun
     no devueltos y, comparando contra GETDATE(), marca como 'Retrasado' los
     que ya vencieron. Este es el requisito de actualizacion masiva con
     GETDATE() que pide la Fase 3.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-04, RN-09 (vencimientos)
Parametros:
  @idFolioPrestamo INT = NULL
  @idNumeroRecurso NVARCHAR(20) = NULL
  @fechaDevolucion DATE = NULL   (por omision la fecha real de ejecucion)
Resultado: devuelve un conjunto con las filas afectadas y la fecha de proceso.
Nota: GETDATE() se usa tal cual, sin alterar el reloj del servidor, como pide
      el README. Al ejecutarse en diciembre de 2026 los prestamos de noviembre
      con 7 dias de plazo ya aparecen vencidos, que es justo lo que se quiere
      demostrar.
Errores: 50040 el detalle indicado no existe | 50041 el ejemplar ya fue devuelto.
Pruebas: valida (devolucion a tiempo), frontera (devolucion el mismo dia de la
         fecha limite), invalida (devolver dos veces el mismo ejemplar).
*/
CREATE OR ALTER PROCEDURE dbo.spa_fecha_prestamo
    @idFolioPrestamo  INT          = NULL,
    @idNumeroRecurso  NVARCHAR(20) = NULL,
    @fechaDevolucion  DATE         = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @ahora DATETIME = GETDATE();
    DECLARE @hoy   DATE     = CAST(@ahora AS DATE);
    DECLARE @filas INT = 0;

    -- ---------- modo 1: devolucion puntual ----------
    IF @idFolioPrestamo IS NOT NULL AND @idNumeroRecurso IS NOT NULL
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM DetallesPrestamos
                        WHERE idFolioPrestamo_FK = @idFolioPrestamo
                          AND idNumeroRecurso_FK = @idNumeroRecurso)
            THROW 50040, 'No existe ese ejemplar dentro de ese folio de prestamo.', 1;

        IF EXISTS (SELECT 1 FROM DetallesPrestamos
                    WHERE idFolioPrestamo_FK = @idFolioPrestamo
                      AND idNumeroRecurso_FK = @idNumeroRecurso
                      AND fechaDevolucion IS NOT NULL)
            THROW 50041, 'Ese ejemplar ya habia sido devuelto.', 1;

        SET @fechaDevolucion = ISNULL(@fechaDevolucion, @hoy);

        BEGIN TRY
            BEGIN TRANSACTION;

            UPDATE DetallesPrestamos
               SET fechaDevolucion = @fechaDevolucion,
                   estatus = CASE WHEN @fechaDevolucion > fechaLimite
                                  THEN 'Retrasado' ELSE 'Devuelto' END
             WHERE idFolioPrestamo_FK = @idFolioPrestamo
               AND idNumeroRecurso_FK = @idNumeroRecurso;
            SET @filas = @@ROWCOUNT;

            UPDATE Ejemplares SET estado = 'Disponible'
             WHERE idNumeroRecurso = @idNumeroRecurso;

            COMMIT TRANSACTION;
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
            THROW;
        END CATCH

        SELECT 'Devolucion registrada' AS Operacion,
               @filas                  AS FilasAfectadas,
               @ahora                  AS FechaDeProceso;
        RETURN;
    END

    -- ---------- modo 2: actualizacion masiva con GETDATE() ----------
    UPDATE DetallesPrestamos
       SET estatus = 'Retrasado'
     WHERE fechaDevolucion IS NULL
       AND estatus = 'Vigente'
       AND fechaLimite < @hoy;
    SET @filas = @@ROWCOUNT;

    SELECT 'Actualizacion masiva de vencimientos' AS Operacion,
           @filas                                 AS PrestamosMarcadosRetrasados,
           @ahora                                 AS FechaDeProceso;
END;
GO
