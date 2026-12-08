USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_libros
Objetivo: Alta de libros de acervo general con su primer ejemplar fisico.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-02 (alta de acervo), RN-01 (politica Libros)
Parametros:
  @titulo          NVARCHAR(250) obligatorio
  @anioPublicacion SMALLINT      opcional, 1450-2100
  @isbn            NVARCHAR(17)  obligatorio, unico
  @edicion         NVARCHAR(40)  opcional
  @editorial       NVARCHAR(120) opcional; se da de alta si no existe
  @autorNombre / @autorPaterno / @autorMaterno  opcionales; se liga por MaterialesAutores
  @idNumeroRecurso NVARCHAR(20)  obligatorio, etiqueta del ejemplar (ej. INF48)
  @clasificacion   NVARCHAR(40)  obligatorio
  @idMaterial      INT OUTPUT    identificador generado
Resultado: devuelve @idMaterial por OUTPUT.
Validaciones: titulo e isbn no vacios; ISBN y numero de recurso no repetidos.
Errores: THROW 50001 ISBN duplicado, 50002 ejemplar duplicado, 50003 titulo vacio.
Pruebas: valida (libro nuevo), frontera (anio 1450), invalida (ISBN repetido).
*/
CREATE OR ALTER PROCEDURE dbo.spi_libros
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
        @claveTipoRecurso = 'Libros',
        @titulo           = @titulo,
        @anioPublicacion  = @anioPublicacion,
        @isbn             = @isbn,
        @edicion          = @edicion,
        @editorial        = @editorial,
        @autorNombre      = @autorNombre,
        @autorPaterno     = @autorPaterno,
        @autorMaterno     = @autorMaterno,
        @idNumeroRecurso  = @idNumeroRecurso,
        @clasificacion    = @clasificacion,
        @idMaterial       = @idMaterial OUTPUT;
END;
GO
