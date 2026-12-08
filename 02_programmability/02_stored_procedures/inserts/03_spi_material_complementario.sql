USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_material_complementario
Objetivo: Alta de material complementario (tipo "MC"): anexos que acompanan a
          una obra principal (libro o CD), segun la regla del equipo
          "Libros / CDs 1:N Material Complementario".
Autor: Luis (Student CEO) | Requerimientos/RN: RF-02, RN-04 (4 recursos, 7 dias, 1 renovacion)
Parametros: @titulo, @anioPublicacion, @idMaterialPrincipal (obligatorio),
            @idNumeroRecurso, @clasificacion, @idMaterial OUTPUT.
Resultado: @idMaterial por OUTPUT.
Errores: 50005 si no se indica la obra principal | 50002 ejemplar duplicado.
Pruebas: valida (anexo de un libro existente), invalida (sin obra principal).
*/
CREATE OR ALTER PROCEDURE dbo.spi_material_complementario
    @titulo               NVARCHAR(250),
    @anioPublicacion      SMALLINT     = NULL,
    @idMaterialPrincipal  INT,
    @idNumeroRecurso      NVARCHAR(20),
    @clasificacion        NVARCHAR(40),
    @idMaterial           INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Materiales WHERE idMaterial = @idMaterialPrincipal)
        THROW 50005, 'La obra principal indicada no existe.', 1;
    EXEC dbo.spi_obra_generica
        @claveTipoRecurso = 'MC', @titulo = @titulo,
        @anioPublicacion = @anioPublicacion,
        @idMaterialPrincipal = @idMaterialPrincipal,
        @idNumeroRecurso = @idNumeroRecurso, @clasificacion = @clasificacion,
        @idMaterial = @idMaterial OUTPUT;
END;
GO
