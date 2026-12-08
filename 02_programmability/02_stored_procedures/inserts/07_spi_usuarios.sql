USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_usuarios
Objetivo: Alta de usuarios de la biblioteca. Registra la ficha comun en
          PersonasFEI y, segun el tipo, la especializacion en Estudiantes o
          en Profesores.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-01, RN-08 (elegibilidad)
Fuente de los datos: formulario de consentimiento "Respuestas proyecto BD 1.1",
          respondido por estudiantes y docentes de la FEI que autorizaron de
          forma expresa el uso de sus datos para este proyecto.
Parametros:
  @nombre, @apPaterno, @apMaterno, @correo  ficha de la persona
  @tipoUsuario   'Estudiante' | 'Docente' | 'Administrativo'
  @matricula     obligatorio si es Estudiante
  @semestre      opcional (el formulario no lo pregunto)
  @carrera       opcional; se liga por nombre si ya existe en Carreras
  @numPersonal   obligatorio si es Docente
  @idPersonaFEI  OUTPUT
Errores: 50010 correo duplicado | 50011 falta matricula | 50012 falta numero
         de personal | 50013 tipo de usuario invalido | 50014 matricula duplicada.
Pruebas: valida (estudiante nuevo), frontera (sin semestre ni carrera),
         invalida (correo repetido).
*/
CREATE OR ALTER PROCEDURE dbo.spi_usuarios
    @nombre        NVARCHAR(60),
    @apPaterno     NVARCHAR(60),
    @apMaterno     NVARCHAR(60)  = NULL,
    @correo        NVARCHAR(120),
    @tipoUsuario   NVARCHAR(30),
    @matricula     NVARCHAR(10)  = NULL,
    @semestre      TINYINT       = NULL,
    @carrera       NVARCHAR(100) = NULL,
    @numPersonal   NVARCHAR(10)  = NULL,
    @idPersonaFEI  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM TiposUsuario WHERE tipoUsuario = @tipoUsuario)
        THROW 50013, 'Tipo de usuario invalido. Use Estudiante, Docente o Administrativo.', 1;

    IF EXISTS (SELECT 1 FROM PersonasFEI WHERE correo = @correo)
        THROW 50010, 'Ya existe una persona registrada con ese correo.', 1;

    IF @tipoUsuario = 'Estudiante' AND (@matricula IS NULL OR LTRIM(RTRIM(@matricula)) = '')
        THROW 50011, 'Un estudiante debe tener matricula.', 1;

    IF @tipoUsuario = 'Docente' AND (@numPersonal IS NULL OR LTRIM(RTRIM(@numPersonal)) = '')
        THROW 50012, 'Un docente debe tener numero de personal.', 1;

    IF @matricula IS NOT NULL AND EXISTS (SELECT 1 FROM Estudiantes WHERE matricula = @matricula)
        THROW 50014, 'Ya existe un estudiante con esa matricula.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO PersonasFEI (nombre, apPaterno, apMaterno, correo, bloqSistema)
        VALUES (@nombre, @apPaterno, @apMaterno, @correo, 0);
        SET @idPersonaFEI = SCOPE_IDENTITY();

        IF @tipoUsuario = 'Estudiante'
        BEGIN
            DECLARE @idCarrera INT =
                (SELECT idCarrera FROM Carreras WHERE nombreCarrera = @carrera);
            INSERT INTO Estudiantes (matricula, semestre, idPersonaFEI_FK, idCarrera_FK)
            VALUES (UPPER(LTRIM(RTRIM(@matricula))), @semestre, @idPersonaFEI, @idCarrera);
        END

        IF @tipoUsuario = 'Docente'
            INSERT INTO Profesores (numPersonal, idPersonaFEI_FK)
            VALUES (LTRIM(RTRIM(@numPersonal)), @idPersonaFEI);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
