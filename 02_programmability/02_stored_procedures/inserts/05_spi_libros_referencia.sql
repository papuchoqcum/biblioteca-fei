USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_libros_referencia
Objetivo: Alta de libros de referencia (tipo "Consulta"). Implementa la
          especializacion declarada por el equipo: un libro es de referencia
          (solo consulta en sala) o de literatura, nunca ambos.
          Politica: 2 recursos, 7 dias, sin renovacion.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-02, RN-06
Parametros: iguales a spi_libros.
Resultado: @idMaterial por OUTPUT.
Errores: 50001 ISBN duplicado | 50006 falta ISBN | 50002 ejemplar duplicado.
Pruebas: valida (diccionario o enciclopedia), invalida (ISBN ya dado de alta
         en spi_libros, que confirma que la especializacion es excluyente).
*/
CREATE OR ALTER PROCEDURE dbo.spi_libros_referencia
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
        @claveTipoRecurso = 'Consulta', @titulo = @titulo,
        @anioPublicacion = @anioPublicacion, @isbn = @isbn, @edicion = @edicion,
        @editorial = @editorial, @autorNombre = @autorNombre,
        @autorPaterno = @autorPaterno, @autorMaterno = @autorMaterno,
        @idNumeroRecurso = @idNumeroRecurso, @clasificacion = @clasificacion,
        @idMaterial = @idMaterial OUTPUT;
END;
GO
