USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_sanciones
Objetivo: Generar la sancion de un folio de prestamo. Para el motivo
          'Retraso' calcula el monto solo: toma el ejemplar mas atrasado del
          folio, cuenta los dias de atraso contra GETDATE() (o contra la
          fecha de devolucion si ya se devolvio) y los multiplica por la
          multa diaria del tipo de recurso ($1.00 por dia en todo el acervo).
Autor: Luis (Student CEO) | Requerimientos/RN: RF-05, RN-10 (sanciones)
Regla 1:1: el equipo definio que un prestamo genera como maximo una sancion;
          la restriccion UQ_Sanciones_idFolioPrestamo_FK lo garantiza y este
          procedimiento lo valida antes de insertar.
Parametros:
  @idFolioPrestamo   INT, obligatorio
  @motivo            'Retraso' | 'Dano' | 'Perdida' (por omision 'Retraso')
  @montoMulta        DECIMAL(8,2) = NULL; obligatorio en Dano y Perdida,
                     calculado automaticamente en Retraso
  @bloquearUsuario   BIT = 0; si va en 1 marca bloqSistema del usuario
  @idNumSancion      INT OUTPUT
Errores: 50050 folio inexistente | 50051 el folio ya tiene sancion |
         50052 el folio no presenta atraso | 50053 falta el monto.
Pruebas: valida (folio vencido), frontera (atraso de 1 dia = $1.00),
         invalida (sancionar dos veces el mismo folio).
*/
CREATE OR ALTER PROCEDURE dbo.spi_sanciones
    @idFolioPrestamo  INT,
    @motivo           NVARCHAR(30)  = 'Retraso',
    @montoMulta       DECIMAL(8,2)  = NULL,
    @bloquearUsuario  BIT           = 0,
    @idNumSancion     INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM Prestamos WHERE idFolioPrestamo = @idFolioPrestamo)
        THROW 50050, 'El folio de prestamo indicado no existe.', 1;

    IF EXISTS (SELECT 1 FROM Sanciones WHERE idFolioPrestamo_FK = @idFolioPrestamo)
        THROW 50051, 'Ese folio ya tiene una sancion registrada (regla Prestamo 1:1 Sancion).', 1;

    DECLARE @hoy DATE = CAST(GETDATE() AS DATE);
    DECLARE @diasAtraso INT = 0, @multaDiaria DECIMAL(6,2) = 0, @fechaInicio DATE = @hoy;

    IF @motivo = 'Retraso'
    BEGIN
        SELECT TOP 1
               @diasAtraso  = DATEDIFF(DAY, dp.fechaLimite, ISNULL(dp.fechaDevolucion, @hoy)),
               @multaDiaria = tr.multaDiaria,
               @fechaInicio = DATEADD(DAY, 1, dp.fechaLimite)
          FROM DetallesPrestamos dp
          INNER JOIN Ejemplares   e  ON dp.idNumeroRecurso_FK = e.idNumeroRecurso
          INNER JOIN Materiales   m  ON e.idMaterial_FK = m.idMaterial
          INNER JOIN TiposRecurso tr ON m.idTipoRecurso_FK = tr.idTipoRecurso
         WHERE dp.idFolioPrestamo_FK = @idFolioPrestamo
         ORDER BY DATEDIFF(DAY, dp.fechaLimite, ISNULL(dp.fechaDevolucion, @hoy)) DESC;

        IF @diasAtraso IS NULL OR @diasAtraso <= 0
            THROW 50052, 'Ese folio no presenta atraso, no corresponde sancion por retraso.', 1;

        SET @montoMulta = @diasAtraso * @multaDiaria;
    END
    ELSE IF @montoMulta IS NULL
        THROW 50053, 'Para sanciones por dano o perdida hay que indicar el monto.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO Sanciones (motivo, fechaInicio, fechaFin, montoMulta, idFolioPrestamo_FK)
        VALUES (@motivo, @fechaInicio, NULL, @montoMulta, @idFolioPrestamo);
        SET @idNumSancion = SCOPE_IDENTITY();

        IF @bloquearUsuario = 1
            UPDATE PersonasFEI
               SET bloqSistema = 1
             WHERE idPersonaFEI = (SELECT idPersonaFEI_FK FROM Prestamos
                                    WHERE idFolioPrestamo = @idFolioPrestamo);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
