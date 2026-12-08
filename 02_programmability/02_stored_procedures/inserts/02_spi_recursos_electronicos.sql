USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_recursos_electronicos
Objetivo: Alta de recursos electronicos (tipo de prestamo "Electro") con su
          primer ejemplar. Incluye las tesis digitalizadas en CD, que son el
          grueso de este acervo en la biblioteca de la FEI: cuando se informa
          @tema, ademas del disco se registra la ficha en la tabla Tesis.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-02, RN-03 (3 recursos, 7 dias, 1 renovacion)
Parametros: @titulo, @anioPublicacion, @formatoDisco ('CD'|'DVD'|'Blu-ray'),
            @tema (si es tesis digitalizada), datos del autor,
            @idNumeroRecurso, @clasificacion, @idMaterial OUTPUT.
Resultado: @idMaterial por OUTPUT.
Errores: 50002 ejemplar duplicado | 50003 titulo vacio | 50004 tipo inexistente.
Pruebas: valida (CD nuevo), frontera (sin autor), invalida (numero de recurso repetido).
*/
CREATE OR ALTER PROCEDURE dbo.spi_recursos_electronicos
    @titulo           NVARCHAR(250),
    @anioPublicacion  SMALLINT      = NULL,
    @formatoDisco     NVARCHAR(20)  = 'CD',
    @tema             NVARCHAR(150) = NULL,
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
        @claveTipoRecurso = 'Electro', @titulo = @titulo,
        @anioPublicacion = @anioPublicacion, @formatoDisco = @formatoDisco,
        @tema = @tema, @autorNombre = @autorNombre, @autorPaterno = @autorPaterno,
        @autorMaterno = @autorMaterno, @idNumeroRecurso = @idNumeroRecurso,
        @clasificacion = @clasificacion, @idMaterial = @idMaterial OUTPUT;
END;
GO
