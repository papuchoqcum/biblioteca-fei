USE BibliotecaFEI;
GO
/* ============================================================
   PLANTILLA DE CARGA DEL ACERVO  -  PASO FINAL DEL EQUIPO
   ------------------------------------------------------------
   Que ya esta hecho:
     - Los 7 tipos de recurso con su politica de circulacion real.
     - Las 5 tesis digitalizadas en CD documentadas en el inventario.
     - 13 estudiantes y 2 docentes entrevistados.
     - Prestamos, devoluciones, actualizacion masiva y sanciones.

   Que falta y por que no lo pudimos llenar:
     el enunciado exige acervo VERIDICO, y del resto de los tipos de recurso
     (libros, videos, libros de referencia, de literatura y material
     complementario) no tenemos datos reales. Inventarlos seria justo lo que
     el profesor prohibe. Hay que ir a la biblioteca, anotar los datos y
     vaciarlos aqui.

   Como usar esta plantilla:
     1. Copiar el bloque del tipo que corresponda.
     2. Sustituir los valores entre < >.
     3. Pegar el bloque en una celda nueva del notebook
        03_notebooks/01_poblado_y_actualizacion_dml.ipynb, en la seccion 3.
     4. Ejecutar y guardar el output.

   Dato minimo por obra: titulo, anio, autor, un numero de ejemplar unico
   (la etiqueta del lomo) y la clasificacion. El ISBN solo aplica a libros.
   ============================================================ */

DECLARE @idMat INT;

-- ------------------------------------------------------------
-- LIBROS de acervo general  (4 recursos, 7 dias, 1 renovacion)
-- ------------------------------------------------------------
EXEC dbo.spi_libros
     @titulo          = N'<titulo del libro>',
     @anioPublicacion = <anio>,
     @isbn            = N'<isbn>',
     @edicion         = N'<edicion>',
     @editorial       = N'<editorial>',
     @autorNombre     = N'<nombre del autor>',
     @autorPaterno    = N'<apellido paterno>',
     @autorMaterno    = N'<apellido materno>',
     @idNumeroRecurso = N'<etiqueta del ejemplar>',
     @clasificacion   = N'<Economia | Estadistica | Informatica | ...>',
     @idMaterial      = @idMat OUTPUT;

-- ------------------------------------------------------------
-- LIBROS DE REFERENCIA  (2 recursos, 7 dias, SIN renovacion)
-- solo consulta en sala
-- ------------------------------------------------------------
EXEC dbo.spi_libros_referencia
     @titulo          = N'<titulo>',
     @anioPublicacion = <anio>,
     @isbn            = N'<isbn>',
     @editorial       = N'<editorial>',
     @autorPaterno    = N'<apellido paterno>',
     @idNumeroRecurso = N'<etiqueta>',
     @clasificacion   = N'<clasificacion>',
     @idMaterial      = @idMat OUTPUT;

-- ------------------------------------------------------------
-- LIBROS DE LITERATURA  (3 recursos, 45 dias, SIN renovacion)
-- ------------------------------------------------------------
EXEC dbo.spi_libros_literatura
     @titulo          = N'<titulo>',
     @anioPublicacion = <anio>,
     @isbn            = N'<isbn>',
     @editorial       = N'<editorial>',
     @autorNombre     = N'<nombre>',
     @autorPaterno    = N'<apellido paterno>',
     @idNumeroRecurso = N'<etiqueta>',
     @clasificacion   = N'<clasificacion>',
     @idMaterial      = @idMat OUTPUT;

-- ------------------------------------------------------------
-- VIDEOS  (2 recursos, 7 dias, SIN renovacion)
-- ------------------------------------------------------------
EXEC dbo.spi_videos
     @titulo          = N'<titulo del video>',
     @anioPublicacion = <anio>,
     @formatoDisco    = N'DVD',
     @autorPaterno    = N'<director o responsable>',
     @idNumeroRecurso = N'<etiqueta>',
     @clasificacion   = N'<clasificacion>',
     @idMaterial      = @idMat OUTPUT;

-- ------------------------------------------------------------
-- RECURSOS ELECTRONICOS  (3 recursos, 7 dias, 1 renovacion)
-- si es una tesis digitalizada, llenar @tema y queda tambien en Tesis
-- ------------------------------------------------------------
EXEC dbo.spi_recursos_electronicos
     @titulo          = N'<titulo>',
     @anioPublicacion = <anio>,
     @formatoDisco    = N'CD',
     @tema            = N'<tema, solo si es tesis>',
     @autorNombre     = N'<nombre>',
     @autorPaterno    = N'<apellido paterno>',
     @idNumeroRecurso = N'<etiqueta>',
     @clasificacion   = N'<clasificacion>',
     @idMaterial      = @idMat OUTPUT;

-- ------------------------------------------------------------
-- MATERIAL COMPLEMENTARIO  (4 recursos, 7 dias, 1 renovacion)
-- es un anexo: SIEMPRE cuelga de una obra principal ya registrada
-- ------------------------------------------------------------
DECLARE @idObraPrincipal INT =
    (SELECT idMaterial FROM Materiales WHERE titulo = N'<titulo de la obra principal>');

EXEC dbo.spi_material_complementario
     @titulo              = N'<titulo del anexo>',
     @anioPublicacion     = <anio>,
     @idMaterialPrincipal = @idObraPrincipal,
     @idNumeroRecurso     = N'<etiqueta>',
     @clasificacion       = N'<clasificacion>',
     @idMaterial          = @idMat OUTPUT;

-- ------------------------------------------------------------
-- EJEMPLARES ADICIONALES de una obra que ya existe
-- (varias copias fisicas del mismo titulo)
-- ------------------------------------------------------------
INSERT INTO Ejemplares (idNumeroRecurso, clasificacion, estado, idMaterial_FK)
VALUES (N'<etiqueta de la copia>', N'<clasificacion>', N'Disponible',
        (SELECT idMaterial FROM Materiales WHERE titulo = N'<titulo de la obra>'));

-- ------------------------------------------------------------
-- CARRERAS y SEMESTRE de los entrevistados
-- el formulario no los pregunto, por eso estan en NULL
-- ------------------------------------------------------------
INSERT INTO Carreras (nombreCarrera)
SELECT v.c FROM (VALUES (N'<nombre de la carrera>')) AS v(c)
WHERE NOT EXISTS (SELECT 1 FROM Carreras ca WHERE ca.nombreCarrera = v.c);

UPDATE Estudiantes
   SET semestre     = <semestre>,
       idCarrera_FK = (SELECT idCarrera FROM Carreras WHERE nombreCarrera = N'<carrera>')
 WHERE matricula = N'<matricula>';

-- ------------------------------------------------------------
-- LOS 3 DOCENTES QUE FALTAN
-- ------------------------------------------------------------
DECLARE @idPersona INT;
EXEC dbo.spi_usuarios
     @nombre      = N'<nombre>',
     @apPaterno   = N'<apellido paterno>',
     @apMaterno   = N'<apellido materno>',
     @correo      = N'<correo@uv.mx>',
     @tipoUsuario = N'Docente',
     @numPersonal = N'<numero de personal>',
     @idPersonaFEI = @idPersona OUTPUT;
GO
