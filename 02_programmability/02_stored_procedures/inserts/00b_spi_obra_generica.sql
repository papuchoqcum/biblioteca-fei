USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_obra_generica
Objetivo: Procedimiento base que usan los seis procedimientos de alta de
          acervo (01 a 06). Registra en una sola transaccion la obra
          (Materiales), su tabla de subtipo, su autor y su primer ejemplar.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-02, RN-01 a RN-07
Nota: este archivo y 00a_spi_catalogos.sql son adiciones del equipo fuera de
      la numeracion 01-13 del docente. Se agregaron para no repetir la misma
      logica seis veces; cada SP oficial sigue existiendo y es el que se
      invoca desde el notebook.
Parametros: ver cada SP de alta. @claveTipoRecurso decide la tabla de subtipo.
Errores: 50001 ISBN duplicado | 50002 ejemplar duplicado | 50003 titulo vacio
         50004 tipo de recurso inexistente | 50005 falta obra principal del MC
         50006 falta ISBN para un libro
*/
CREATE OR ALTER PROCEDURE dbo.spi_obra_generica
    @claveTipoRecurso       NVARCHAR(15),
    @titulo                 NVARCHAR(250),
    @anioPublicacion        SMALLINT      = NULL,
    @isbn                   NVARCHAR(17)  = NULL,
    @edicion                NVARCHAR(40)  = NULL,
    @editorial              NVARCHAR(120) = NULL,
    @formatoDisco           NVARCHAR(20)  = NULL,
    @tema                   NVARCHAR(150) = NULL,
    @idMaterialPrincipal    INT           = NULL,
    @autorNombre            NVARCHAR(60)  = NULL,
    @autorPaterno           NVARCHAR(60)  = NULL,
    @autorMaterno           NVARCHAR(60)  = NULL,
    @idNumeroRecurso        NVARCHAR(20),
    @clasificacion          NVARCHAR(40),
    @idMaterial             INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- 1. validaciones de entrada
    IF @titulo IS NULL OR LTRIM(RTRIM(@titulo)) = ''
        THROW 50003, 'El titulo de la obra no puede ir vacio.', 1;

    DECLARE @idTipoRecurso INT =
        (SELECT idTipoRecurso FROM TiposRecurso WHERE claveTipoRecurso = @claveTipoRecurso);
    IF @idTipoRecurso IS NULL
        THROW 50004, 'El tipo de recurso indicado no existe en el catalogo. Ejecuta primero spi_catalogos.', 1;

    IF @isbn IS NOT NULL AND EXISTS (SELECT 1 FROM Libros WHERE isbn = @isbn)
        THROW 50001, 'Ya existe un libro registrado con ese ISBN.', 1;

    IF EXISTS (SELECT 1 FROM Ejemplares WHERE idNumeroRecurso = @idNumeroRecurso)
        THROW 50002, 'Ya existe un ejemplar con ese numero de recurso.', 1;

    IF @claveTipoRecurso = 'MC' AND @idMaterialPrincipal IS NULL
        THROW 50005, 'Un material complementario debe indicar la obra principal a la que pertenece.', 1;

    IF @claveTipoRecurso IN ('Libros', 'Consulta', 'Literatura') AND @isbn IS NULL
        THROW 50006, 'Los libros requieren ISBN.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 2. editorial (alta solo si es nueva)
        DECLARE @idEditorial INT = NULL;
        IF @editorial IS NOT NULL AND LTRIM(RTRIM(@editorial)) <> ''
        BEGIN
            SELECT @idEditorial = idEditorial FROM Editoriales WHERE nombreEditorial = @editorial;
            IF @idEditorial IS NULL
            BEGIN
                INSERT INTO Editoriales (nombreEditorial) VALUES (@editorial);
                SET @idEditorial = SCOPE_IDENTITY();
            END
        END

        -- 3. la obra
        INSERT INTO Materiales (titulo, anioPublicacion, idTipoRecurso_FK, idMaterialPrincipal_FK)
        VALUES (LTRIM(RTRIM(@titulo)), @anioPublicacion, @idTipoRecurso, @idMaterialPrincipal);
        SET @idMaterial = SCOPE_IDENTITY();

        -- 4. tabla de subtipo segun el tipo de recurso
        IF @claveTipoRecurso IN ('Libros', 'Consulta', 'Literatura')
            INSERT INTO Libros (isbn, edicion, idEditorial_FK, idMaterial_FK)
            VALUES (@isbn, @edicion, @idEditorial, @idMaterial);

        IF @claveTipoRecurso IN ('Electro', 'Video')
            INSERT INTO Discos (formatoDisco, idMaterial_FK)
            VALUES (ISNULL(@formatoDisco, CASE WHEN @claveTipoRecurso = 'Video' THEN 'DVD' ELSE 'CD' END),
                    @idMaterial);

        -- una tesis digitalizada se registra como recurso electronico y
        -- ademas deja su ficha en Tesis cuando se informa el tema
        IF @claveTipoRecurso = 'Tesis' OR (@claveTipoRecurso = 'Electro' AND @tema IS NOT NULL)
            INSERT INTO Tesis (tema, idMaterial_FK) VALUES (@tema, @idMaterial);

        -- 5. autor y su relacion N:M
        IF @autorPaterno IS NOT NULL AND LTRIM(RTRIM(@autorPaterno)) <> ''
        BEGIN
            DECLARE @idAutor INT =
                (SELECT TOP 1 idAutor FROM Autores
                  WHERE nombre = @autorNombre AND apPaterno = @autorPaterno
                    AND ISNULL(apMaterno, '') = ISNULL(@autorMaterno, ''));
            IF @idAutor IS NULL
            BEGIN
                INSERT INTO Autores (nombre, apPaterno, apMaterno)
                VALUES (ISNULL(@autorNombre, ''), @autorPaterno, @autorMaterno);
                SET @idAutor = SCOPE_IDENTITY();
            END
            INSERT INTO MaterialesAutores (idMaterial_FK, idAutor_FK) VALUES (@idMaterial, @idAutor);
        END

        -- 6. primer ejemplar fisico
        INSERT INTO Ejemplares (idNumeroRecurso, clasificacion, estado, idMaterial_FK)
        VALUES (@idNumeroRecurso, @clasificacion, 'Disponible', @idMaterial);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
