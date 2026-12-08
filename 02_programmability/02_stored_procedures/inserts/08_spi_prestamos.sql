USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_prestamos
Objetivo: Registrar un prestamo. Crea el folio en Prestamos la primera vez y
          agrega el ejemplar en DetallesPrestamos. Para prestar varios
          ejemplares en el mismo folio se vuelve a llamar pasando
          @idFolioPrestamo, con lo que se materializa la relacion M:N que
          declaro el equipo entre Prestamo y Copia adicional.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-03, RN-01 a RN-07, RN-09
Reglas aplicadas automaticamente:
  - la fecha limite se calcula con los dias del tipo de recurso
    (7 dias en casi todo el acervo, 45 en Literatura);
  - no se presta un ejemplar que no este Disponible;
  - no se presta a un usuario bloqueado;
  - se respeta el maximo de recursos simultaneos por tipo
    (4 Libros, 3 Tesis, 3 Electro, 4 MC, 2 Video, 2 Consulta, 3 Literatura).
Parametros: @idPersonaFEI, @idNumeroRecurso, @fecSalida, @modalidad,
            @idFolioPrestamo INPUT/OUTPUT.
Errores: 50030 persona inexistente | 50031 usuario bloqueado |
         50032 ejemplar inexistente | 50033 ejemplar no disponible |
         50034 excede el maximo de recursos del tipo | 50035 fuera de la
         ventana del proyecto.
Pruebas: valida (prestamo normal), frontera (el 4o libro del mismo usuario),
         invalida (el 5o libro, o un ejemplar ya prestado).
*/
CREATE OR ALTER PROCEDURE dbo.spi_prestamos
    @idPersonaFEI     INT,
    @idNumeroRecurso  NVARCHAR(20),
    @fecSalida        DATE,
    @modalidad        NVARCHAR(20) = 'Domicilio',
    @idFolioPrestamo  INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM PersonasFEI WHERE idPersonaFEI = @idPersonaFEI)
        THROW 50030, 'La persona indicada no existe.', 1;

    IF EXISTS (SELECT 1 FROM PersonasFEI WHERE idPersonaFEI = @idPersonaFEI AND bloqSistema = 1)
        THROW 50031, 'El usuario esta bloqueado en el sistema y no puede recibir prestamos.', 1;

    IF @fecSalida < '2026-11-15' OR @fecSalida > '2026-12-15'
        THROW 50035, 'La fecha de salida queda fuera del periodo del proyecto (15-nov-2026 a 15-dic-2026).', 1;

    DECLARE @idMaterial INT, @estado NVARCHAR(20);
    SELECT @idMaterial = idMaterial_FK, @estado = estado
      FROM Ejemplares WHERE idNumeroRecurso = @idNumeroRecurso;

    IF @idMaterial IS NULL
        THROW 50032, 'El ejemplar indicado no existe.', 1;

    IF @estado <> 'Disponible'
        THROW 50033, 'El ejemplar no esta disponible para prestamo.', 1;

    -- politica del tipo de recurso al que pertenece el ejemplar
    DECLARE @idTipoRecurso INT, @dias SMALLINT, @maxRec TINYINT;
    SELECT @idTipoRecurso = tr.idTipoRecurso, @dias = tr.diasPrestamo, @maxRec = tr.maxRecursosPrestar
      FROM Materiales m
      INNER JOIN TiposRecurso tr ON m.idTipoRecurso_FK = tr.idTipoRecurso
     WHERE m.idMaterial = @idMaterial;

    -- cuantos ejemplares de ese mismo tipo tiene vigentes el usuario
    DECLARE @vigentes INT =
    (
        SELECT COUNT(*)
          FROM DetallesPrestamos dp
          INNER JOIN Prestamos   p  ON dp.idFolioPrestamo_FK = p.idFolioPrestamo
          INNER JOIN Ejemplares  e  ON dp.idNumeroRecurso_FK = e.idNumeroRecurso
          INNER JOIN Materiales  m  ON e.idMaterial_FK = m.idMaterial
         WHERE p.idPersonaFEI_FK = @idPersonaFEI
           AND m.idTipoRecurso_FK = @idTipoRecurso
           AND dp.fechaDevolucion IS NULL
    );

    IF @vigentes >= @maxRec
        THROW 50034, 'El usuario alcanzo el maximo de recursos simultaneos permitido para ese tipo.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @idFolioPrestamo IS NULL
        BEGIN
            DECLARE @idTipoUsuario INT =
            (
                SELECT CASE
                         WHEN EXISTS (SELECT 1 FROM Estudiantes WHERE idPersonaFEI_FK = @idPersonaFEI)
                              THEN (SELECT idTipoUsuario FROM TiposUsuario WHERE tipoUsuario = 'Estudiante')
                         WHEN EXISTS (SELECT 1 FROM Profesores  WHERE idPersonaFEI_FK = @idPersonaFEI)
                              THEN (SELECT idTipoUsuario FROM TiposUsuario WHERE tipoUsuario = 'Docente')
                         ELSE (SELECT idTipoUsuario FROM TiposUsuario WHERE tipoUsuario = 'Administrativo')
                       END
            );
            INSERT INTO Prestamos (modalidad, idPersonaFEI_FK, idTipoUsuario_FK)
            VALUES (@modalidad, @idPersonaFEI, @idTipoUsuario);
            SET @idFolioPrestamo = SCOPE_IDENTITY();
        END

        INSERT INTO DetallesPrestamos
            (idFolioPrestamo_FK, idNumeroRecurso_FK, fecSalida, fechaLimite, fechaDevolucion, estatus)
        VALUES
            (@idFolioPrestamo, @idNumeroRecurso, @fecSalida,
             DATEADD(DAY, @dias, @fecSalida), NULL, 'Vigente');

        UPDATE Ejemplares SET estado = 'Prestado' WHERE idNumeroRecurso = @idNumeroRecurso;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
