USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_libros_literatura
Objetivo: Alta de libros de literatura (tipo "Literatura"). Es el unico tipo
          con periodo largo: 3 recursos, 45 dias, sin renovacion.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-02, RN-07
Parametros: iguales a spi_libros.
Resultado: @idMaterial por OUTPUT.
Errores: 50001 ISBN duplicado | 50006 falta ISBN | 50002 ejemplar duplicado.
Pruebas: valida (novela), frontera (45 dias de plazo al prestarlo),
         invalida (ISBN repetido).
*/
CREATE OR ALTER PROCEDURE dbo.spi_libros_literatura
    @titulo           NVARCHAR(250),
    @anioPublicacion  SMALLINT      = NULL,
    @isbn             NVARCHAR(17),
    @edicion          NVARCHAR(40)  = NULL,
    @editorial        NVARCHAR(120) = NULL,
    @autorNombre      NVARCHAR(60)  = NULL,
    @autorPaterno     NVARCHAR(60)  = NULL,
    @autorMaterno     NVARCHAR(60)  = NULL,
    @idNumeroRecurso  NVARCHAR(20),
    @clasificacion    NVARCHAR(40),
    @idMaterial       INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.spi_obra_generica
        @claveTipoRecurso = 'Literatura', @titulo = @titulo,
        @anioPublicacion = @anioPublicacion, @isbn = @isbn, @edicion = @edicion,
        @editorial = @editorial, @autorNombre = @autorNombre,
        @autorPaterno = @autorPaterno, @autorMaterno = @autorMaterno,
        @idNumeroRecurso = @idNumeroRecurso, @clasificacion = @clasificacion,
        @idMaterial = @idMaterial OUTPUT;
END;
GO
