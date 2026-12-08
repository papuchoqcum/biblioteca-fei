USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_videos
Objetivo: Alta de videos (tipo "Video"). Politica mas restrictiva del acervo:
          2 recursos, 7 dias y sin derecho a renovacion.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-02, RN-05
Parametros: @titulo, @anioPublicacion, @formatoDisco (por omision 'DVD'),
            datos del autor, @idNumeroRecurso, @clasificacion, @idMaterial OUTPUT.
Resultado: @idMaterial por OUTPUT.
Errores: 50002 ejemplar duplicado | 50003 titulo vacio.
Pruebas: valida (DVD nuevo), frontera (sin anio), invalida (titulo vacio).
*/
CREATE OR ALTER PROCEDURE dbo.spi_videos
    @titulo           NVARCHAR(250),
    @anioPublicacion  SMALLINT     = NULL,
    @formatoDisco     NVARCHAR(20) = 'DVD',
    @autorNombre      NVARCHAR(60) = NULL,
    @autorPaterno     NVARCHAR(60) = NULL,
    @autorMaterno     NVARCHAR(60) = NULL,
    @idNumeroRecurso  NVARCHAR(20),
    @clasificacion    NVARCHAR(40),
    @idMaterial       INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.spi_obra_generica
        @claveTipoRecurso = 'Video', @titulo = @titulo,
        @anioPublicacion = @anioPublicacion, @formatoDisco = @formatoDisco,
        @autorNombre = @autorNombre, @autorPaterno = @autorPaterno,
        @autorMaterno = @autorMaterno, @idNumeroRecurso = @idNumeroRecurso,
        @clasificacion = @clasificacion, @idMaterial = @idMaterial OUTPUT;
END;
GO
