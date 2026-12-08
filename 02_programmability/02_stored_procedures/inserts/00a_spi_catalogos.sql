USE BibliotecaFEI;
GO
/* Procedimiento: dbo.spi_catalogos
Objetivo: Sembrar los catalogos base del sistema (tipos de recurso con sus
          politicas de circulacion, tipos de usuario y carreras).
Autor: Luis (Student CEO) | Requerimientos/RN: RN-01 a RN-07 (politicas de circulacion)
Parametros: ninguno.
Resultado: no devuelve conjunto; deja los catalogos listos. Es idempotente,
           se puede re-ejecutar sin duplicar filas.
Validaciones: usa NOT EXISTS por clave natural.
Fuente de los datos: Politicas_de_Circulacion.xlsx de la Biblioteca de la
           Unidad Academica de Economia, Estadistica e Informatica.
Prueba: ejecutar dos veces seguidas; la segunda no debe alterar los conteos.
*/
CREATE OR ALTER PROCEDURE dbo.spi_catalogos
AS
BEGIN
    SET NOCOUNT ON;

    -- tipos de recurso = las 7 politicas de circulacion reales
    MERGE TiposRecurso AS destino
    USING (VALUES
        ('Libros',     'Libros',                  4,  7, 1, 1.00),
        ('Tesis',      'Tesis',                   3,  7, 1, 1.00),
        ('Electro',    'Recurso electronico',     3,  7, 1, 1.00),
        ('MC',         'Material Complementario', 4,  7, 1, 1.00),
        ('Video',      'Video',                   2,  7, 0, 1.00),
        ('Consulta',   'Libros de referencia',    2,  7, 0, 1.00),
        ('Literatura', 'Libros de literatura',    3, 45, 0, 1.00)
    ) AS origen (clave, descripcion, maxRec, dias, renov, multa)
        ON destino.claveTipoRecurso = origen.clave
    WHEN NOT MATCHED THEN
        INSERT (claveTipoRecurso, descripcionTipoRecurso, maxRecursosPrestar,
                diasPrestamo, renovacionesPermitidas, multaDiaria)
        VALUES (origen.clave, origen.descripcion, origen.maxRec,
                origen.dias, origen.renov, origen.multa);

    -- tipos de usuario
    INSERT INTO TiposUsuario (tipoUsuario)
    SELECT v.t FROM (VALUES ('Estudiante'), ('Docente'), ('Administrativo')) AS v(t)
    WHERE NOT EXISTS (SELECT 1 FROM TiposUsuario tu WHERE tu.tipoUsuario = v.t);

    -- Carreras. Solo se registra la carrera confirmada con los entrevistados:
    -- el formulario aplicado no preguntaba la carrera, asi que no se dan de alta
    -- valores sin respaldo. El INSERT es idempotente, de modo que al confirmarse
    -- una carrera nueva basta agregarla a la lista VALUES y volver a ejecutar.
    INSERT INTO Carreras (nombreCarrera)
    SELECT v.c FROM (VALUES ('Lic. en Ingenieria de Software')) AS v(c)
    WHERE NOT EXISTS (SELECT 1 FROM Carreras ca WHERE ca.nombreCarrera = v.c);
END;
GO
