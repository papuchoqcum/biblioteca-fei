-- ============================================================
-- Proyecto Integrador: Biblioteca FEI
-- Fase 2 (DDL) - Script 02: creacion de tablas
-- Equipo 4 | Grupo: Bases de Datos 3er semestre | Docente: Max William Millan Martinez
-- ============================================================
-- Convenciones obligatorias del proyecto:
--   tablas  -> Plural PascalCase   (Usuarios, Ejemplares, Prestamos)
--   campos  -> camelCase           (idUsuario, fechaPrestamo)
--   llaves foraneas -> sufijo _FK  (idUsuario_FK)
--   constraints nombradas -> PK_ / FK_ / UQ_ / CK_ / DF_
--
-- Orden de creacion: catalogos -> personas -> acervo -> circulacion.
-- Cada bloque separado por GO se puede ejecutar en su propia celda
-- del notebook de SQL en VS Code.
-- ============================================================

USE BibliotecaFEI;
GO

-- ============================================================
-- 1. CATALOGOS INDEPENDIENTES
-- ============================================================

-- celda: carreras de la FEI (para los estudiantes)
CREATE TABLE Carreras (
    idCarrera       INT IDENTITY(1,1) NOT NULL,
    nombreCarrera   NVARCHAR(100)     NOT NULL,
    CONSTRAINT PK_Carreras PRIMARY KEY (idCarrera),
    CONSTRAINT UQ_Carreras_nombreCarrera UNIQUE (nombreCarrera)
);
GO

-- celda: editoriales de libros y revistas
CREATE TABLE Editoriales (
    idEditorial      INT IDENTITY(1,1) NOT NULL,
    nombreEditorial  NVARCHAR(120)     NOT NULL,
    CONSTRAINT PK_Editoriales PRIMARY KEY (idEditorial),
    CONSTRAINT UQ_Editoriales_nombreEditorial UNIQUE (nombreEditorial)
);
GO

-- celda: autores del acervo
CREATE TABLE Autores (
    idAutor     INT IDENTITY(1,1) NOT NULL,
    nombre      NVARCHAR(60)      NOT NULL,
    apPaterno   NVARCHAR(60)      NOT NULL,
    apMaterno   NVARCHAR(60)      NULL,
    CONSTRAINT PK_Autores PRIMARY KEY (idAutor)
);
GO

-- celda: tipo de usuario que solicita el prestamo
CREATE TABLE TiposUsuario (
    idTipoUsuario   INT IDENTITY(1,1) NOT NULL,
    tipoUsuario     NVARCHAR(30)      NOT NULL,
    CONSTRAINT PK_TiposUsuario PRIMARY KEY (idTipoUsuario),
    CONSTRAINT UQ_TiposUsuario_tipoUsuario UNIQUE (tipoUsuario),
    CONSTRAINT CK_TiposUsuario_tipoUsuario
        CHECK (tipoUsuario IN ('Estudiante', 'Docente', 'Administrativo'))
);
GO

-- celda: tipos de recurso = politicas de circulacion de la biblioteca
-- los valores salen de Politicas_de_Circulacion.xlsx:
-- Libros(4/7d/1 ren), Tesis(3/7d/1), Electro(3/7d/1), MC(4/7d/1),
-- Video(2/7d/sin ren), Consulta(2/7d/sin ren), Literatura(3/45d/sin ren)
-- multa por retraso: $1.00 por dia en todos los tipos.
CREATE TABLE TiposRecurso (
    idTipoRecurso           INT IDENTITY(1,1) NOT NULL,
    claveTipoRecurso        NVARCHAR(15)      NOT NULL,  -- Libros, Tesis, Electro, MC, Video, Consulta, Literatura
    descripcionTipoRecurso  NVARCHAR(60)      NOT NULL,
    maxRecursosPrestar      TINYINT           NOT NULL,  -- recursos simultaneos permitidos
    diasPrestamo            SMALLINT          NOT NULL,  -- periodo de prestamo en dias
    renovacionesPermitidas  TINYINT           NOT NULL,  -- 0 = no aplica renovacion
    multaDiaria             DECIMAL(6,2)      NOT NULL,
    CONSTRAINT PK_TiposRecurso PRIMARY KEY (idTipoRecurso),
    CONSTRAINT UQ_TiposRecurso_claveTipoRecurso UNIQUE (claveTipoRecurso),
    CONSTRAINT CK_TiposRecurso_maxRecursosPrestar CHECK (maxRecursosPrestar > 0),
    CONSTRAINT CK_TiposRecurso_diasPrestamo       CHECK (diasPrestamo > 0),
    CONSTRAINT CK_TiposRecurso_multaDiaria        CHECK (multaDiaria >= 0)
);
GO

-- ============================================================
-- 2. PERSONAS DE LA FEI
-- ============================================================

-- celda: datos generales comunes a estudiantes y profesores
CREATE TABLE PersonasFEI (
    idPersonaFEI    INT IDENTITY(1,1) NOT NULL,
    nombre          NVARCHAR(60)      NOT NULL,
    apPaterno       NVARCHAR(60)      NOT NULL,
    apMaterno       NVARCHAR(60)      NULL,
    correo          NVARCHAR(120)     NOT NULL,
    bloqSistema     BIT               NOT NULL
        CONSTRAINT DF_PersonasFEI_bloqSistema DEFAULT (0),
    CONSTRAINT PK_PersonasFEI PRIMARY KEY (idPersonaFEI),
    CONSTRAINT UQ_PersonasFEI_correo UNIQUE (correo),
    CONSTRAINT CK_PersonasFEI_correo CHECK (correo LIKE '%_@_%._%')
);
GO

-- celda: estudiantes (1:1 con PersonasFEI, por eso el UNIQUE en la FK)
-- semestre e idCarrera_FK admiten NULL porque el formulario de entrevistas
-- no preguntó esos dos datos. NULL = "pendiente de confirmar con el
-- entrevistado", no es un dato opcional del negocio.
CREATE TABLE Estudiantes (
    matricula        NVARCHAR(10) NOT NULL,
    semestre         TINYINT      NULL,
    idPersonaFEI_FK  INT          NOT NULL,
    idCarrera_FK     INT          NULL,
    CONSTRAINT PK_Estudiantes PRIMARY KEY (matricula),
    CONSTRAINT UQ_Estudiantes_idPersonaFEI_FK UNIQUE (idPersonaFEI_FK),
    CONSTRAINT FK_Estudiantes_PersonasFEI
        FOREIGN KEY (idPersonaFEI_FK) REFERENCES PersonasFEI(idPersonaFEI),
    CONSTRAINT FK_Estudiantes_Carreras
        FOREIGN KEY (idCarrera_FK) REFERENCES Carreras(idCarrera),
    CONSTRAINT CK_Estudiantes_semestre CHECK (semestre BETWEEN 1 AND 15)
);
GO

-- celda: profesores (1:1 con PersonasFEI)
CREATE TABLE Profesores (
    numPersonal      NVARCHAR(10) NOT NULL,
    idPersonaFEI_FK  INT          NOT NULL,
    CONSTRAINT PK_Profesores PRIMARY KEY (numPersonal),
    CONSTRAINT UQ_Profesores_idPersonaFEI_FK UNIQUE (idPersonaFEI_FK),
    CONSTRAINT FK_Profesores_PersonasFEI
        FOREIGN KEY (idPersonaFEI_FK) REFERENCES PersonasFEI(idPersonaFEI)
);
GO

-- ============================================================
-- 3. ACERVO
-- ============================================================

-- celda: obra o titulo del acervo (el "que", no la copia fisica)
-- nota de normalizacion: copiasExistentes / copiasDisponibles /
-- copiasPrestadas se quitaron del modelo original porque son datos
-- derivables de Ejemplares; mantenerlos duplicaria informacion y
-- provocaria anomalias de actualizacion. Se calculan en los reportes.
-- idMaterialPrincipal_FK implementa la regla del equipo
-- "Libros / CDs 1:N Material Complementario": un anexo apunta a su obra
-- principal; en una obra normal el campo va en NULL.
CREATE TABLE Materiales (
    idMaterial            INT IDENTITY(1,1) NOT NULL,
    titulo                NVARCHAR(250)     NOT NULL,
    anioPublicacion       SMALLINT          NULL,
    idTipoRecurso_FK      INT               NOT NULL,
    idMaterialPrincipal_FK INT              NULL,
    CONSTRAINT PK_Materiales PRIMARY KEY (idMaterial),
    CONSTRAINT FK_Materiales_TiposRecurso
        FOREIGN KEY (idTipoRecurso_FK) REFERENCES TiposRecurso(idTipoRecurso),
    CONSTRAINT FK_Materiales_MaterialPrincipal
        FOREIGN KEY (idMaterialPrincipal_FK) REFERENCES Materiales(idMaterial),
    CONSTRAINT CK_Materiales_anioPublicacion
        CHECK (anioPublicacion BETWEEN 1450 AND 2100),
    CONSTRAINT CK_Materiales_noAutoReferencia
        CHECK (idMaterialPrincipal_FK <> idMaterial)
);
GO

-- celda: tabla puente de la relacion N:M entre Materiales y Autores
CREATE TABLE MaterialesAutores (
    idMaterial_FK  INT NOT NULL,
    idAutor_FK     INT NOT NULL,
    CONSTRAINT PK_MaterialesAutores PRIMARY KEY (idMaterial_FK, idAutor_FK),
    CONSTRAINT FK_MaterialesAutores_Materiales
        FOREIGN KEY (idMaterial_FK) REFERENCES Materiales(idMaterial),
    CONSTRAINT FK_MaterialesAutores_Autores
        FOREIGN KEY (idAutor_FK) REFERENCES Autores(idAutor)
);
GO

-- celda: subtipo Libros (1:1 con Materiales)
CREATE TABLE Libros (
    isbn            NVARCHAR(17) NOT NULL,
    edicion         NVARCHAR(40) NULL,
    idEditorial_FK  INT          NULL,
    idMaterial_FK   INT          NOT NULL,
    CONSTRAINT PK_Libros PRIMARY KEY (isbn),
    CONSTRAINT UQ_Libros_idMaterial_FK UNIQUE (idMaterial_FK),
    CONSTRAINT FK_Libros_Materiales
        FOREIGN KEY (idMaterial_FK) REFERENCES Materiales(idMaterial),
    CONSTRAINT FK_Libros_Editoriales
        FOREIGN KEY (idEditorial_FK) REFERENCES Editoriales(idEditorial)
);
GO

-- celda: subtipo Revistas (1:1 con Materiales)
CREATE TABLE Revistas (
    idRevista       INT IDENTITY(1,1) NOT NULL,
    edicion         NVARCHAR(40)      NULL,
    idEditorial_FK  INT               NULL,
    idMaterial_FK   INT               NOT NULL,
    CONSTRAINT PK_Revistas PRIMARY KEY (idRevista),
    CONSTRAINT UQ_Revistas_idMaterial_FK UNIQUE (idMaterial_FK),
    CONSTRAINT FK_Revistas_Materiales
        FOREIGN KEY (idMaterial_FK) REFERENCES Materiales(idMaterial),
    CONSTRAINT FK_Revistas_Editoriales
        FOREIGN KEY (idEditorial_FK) REFERENCES Editoriales(idEditorial)
);
GO

-- celda: subtipo Discos (CD/DVD, 1:1 con Materiales)
CREATE TABLE Discos (
    idDisco        INT IDENTITY(1,1) NOT NULL,
    formatoDisco   NVARCHAR(20)      NOT NULL,
    idMaterial_FK  INT               NOT NULL,
    CONSTRAINT PK_Discos PRIMARY KEY (idDisco),
    CONSTRAINT UQ_Discos_idMaterial_FK UNIQUE (idMaterial_FK),
    CONSTRAINT FK_Discos_Materiales
        FOREIGN KEY (idMaterial_FK) REFERENCES Materiales(idMaterial),
    CONSTRAINT CK_Discos_formatoDisco
        CHECK (formatoDisco IN ('CD', 'DVD', 'Blu-ray'))
);
GO

-- celda: subtipo Tesis (1:1 con Materiales)
CREATE TABLE Tesis (
    idTesis        INT IDENTITY(1,1) NOT NULL,
    tema           NVARCHAR(150)     NULL,
    idMaterial_FK  INT               NOT NULL,
    CONSTRAINT PK_Tesis PRIMARY KEY (idTesis),
    CONSTRAINT UQ_Tesis_idMaterial_FK UNIQUE (idMaterial_FK),
    CONSTRAINT FK_Tesis_Materiales
        FOREIGN KEY (idMaterial_FK) REFERENCES Materiales(idMaterial)
);
GO

-- celda: subtipo Mapas (1:1 con Materiales)
CREATE TABLE Mapas (
    idMapa         INT IDENTITY(1,1) NOT NULL,
    region         NVARCHAR(100)     NULL,
    escala         NVARCHAR(30)      NULL,
    tema           NVARCHAR(150)     NULL,
    idMaterial_FK  INT               NOT NULL,
    CONSTRAINT PK_Mapas PRIMARY KEY (idMapa),
    CONSTRAINT UQ_Mapas_idMaterial_FK UNIQUE (idMaterial_FK),
    CONSTRAINT FK_Mapas_Materiales
        FOREIGN KEY (idMaterial_FK) REFERENCES Materiales(idMaterial)
);
GO

-- celda: copia fisica que se presta; clasificacion es la etiqueta del
-- lomo con la que la biblioteca identifica el ejemplar (ej. ECI200)
CREATE TABLE Ejemplares (
    idNumeroRecurso  NVARCHAR(20) NOT NULL,
    clasificacion    NVARCHAR(40) NOT NULL,
    estado           NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Ejemplares_estado DEFAULT ('Disponible'),
    idMaterial_FK    INT          NOT NULL,
    CONSTRAINT PK_Ejemplares PRIMARY KEY (idNumeroRecurso),
    CONSTRAINT FK_Ejemplares_Materiales
        FOREIGN KEY (idMaterial_FK) REFERENCES Materiales(idMaterial),
    CONSTRAINT CK_Ejemplares_estado
        CHECK (estado IN ('Disponible', 'Prestado', 'En reparacion', 'Baja'))
);
GO

-- ============================================================
-- 4. CIRCULACION
-- ============================================================

-- celda: cabecera del prestamo (quien pide y bajo que modalidad)
CREATE TABLE Prestamos (
    idFolioPrestamo   INT IDENTITY(1,1) NOT NULL,
    modalidad         NVARCHAR(20)      NOT NULL,
    fechaRegistro     DATETIME          NOT NULL
        CONSTRAINT DF_Prestamos_fechaRegistro DEFAULT (GETDATE()),
    idPersonaFEI_FK   INT               NOT NULL,
    idTipoUsuario_FK  INT               NOT NULL,
    CONSTRAINT PK_Prestamos PRIMARY KEY (idFolioPrestamo),
    CONSTRAINT FK_Prestamos_PersonasFEI
        FOREIGN KEY (idPersonaFEI_FK) REFERENCES PersonasFEI(idPersonaFEI),
    CONSTRAINT FK_Prestamos_TiposUsuario
        FOREIGN KEY (idTipoUsuario_FK) REFERENCES TiposUsuario(idTipoUsuario),
    CONSTRAINT CK_Prestamos_modalidad
        CHECK (modalidad IN ('Domicilio', 'Interna'))
);
GO

-- celda: detalle del prestamo; un folio puede llevar varios ejemplares
-- regla del proyecto: la fecha de salida cae entre 2026-11-15 y 2026-12-15
CREATE TABLE DetallesPrestamos (
    idFolioPrestamo_FK  INT          NOT NULL,
    idNumeroRecurso_FK  NVARCHAR(20) NOT NULL,
    fecSalida           DATE         NOT NULL,
    fechaLimite         DATE         NOT NULL,
    fechaDevolucion     DATE         NULL,
    estatus             NVARCHAR(20) NOT NULL,
    CONSTRAINT PK_DetallesPrestamos
        PRIMARY KEY (idFolioPrestamo_FK, idNumeroRecurso_FK),
    CONSTRAINT FK_DetallesPrestamos_Prestamos
        FOREIGN KEY (idFolioPrestamo_FK) REFERENCES Prestamos(idFolioPrestamo),
    CONSTRAINT FK_DetallesPrestamos_Ejemplares
        FOREIGN KEY (idNumeroRecurso_FK) REFERENCES Ejemplares(idNumeroRecurso),
    CONSTRAINT CK_DetallesPrestamos_estatus
        CHECK (estatus IN ('Vigente', 'Devuelto', 'Retrasado', 'Perdido')),
    CONSTRAINT CK_DetallesPrestamos_fechaLimite
        CHECK (fechaLimite > fecSalida),
    CONSTRAINT CK_DetallesPrestamos_fechaDevolucion
        CHECK (fechaDevolucion IS NULL OR fechaDevolucion >= fecSalida),
    CONSTRAINT CK_DetallesPrestamos_ventanaProyecto
        CHECK (fecSalida BETWEEN '2026-11-15' AND '2026-12-15')
);
GO

-- celda: sanciones derivadas de un prestamo (retraso, dano o perdida)
-- regla del equipo: Prestamo 1:1 Sancion -> un folio genera como maximo
-- una sancion, por eso el UNIQUE sobre idFolioPrestamo_FK.
CREATE TABLE Sanciones (
    idNumSancion        INT IDENTITY(1,1) NOT NULL,
    motivo              NVARCHAR(30)      NOT NULL,
    fechaInicio         DATE              NOT NULL,
    fechaFin            DATE              NULL,
    montoMulta          DECIMAL(8,2)      NOT NULL,
    idFolioPrestamo_FK  INT               NOT NULL,
    CONSTRAINT PK_Sanciones PRIMARY KEY (idNumSancion),
    CONSTRAINT UQ_Sanciones_idFolioPrestamo_FK UNIQUE (idFolioPrestamo_FK),
    CONSTRAINT FK_Sanciones_Prestamos
        FOREIGN KEY (idFolioPrestamo_FK) REFERENCES Prestamos(idFolioPrestamo),
    CONSTRAINT CK_Sanciones_motivo
        CHECK (motivo IN ('Retraso', 'Dano', 'Perdida')),
    CONSTRAINT CK_Sanciones_montoMulta CHECK (montoMulta >= 0),
    CONSTRAINT CK_Sanciones_fechaFin
        CHECK (fechaFin IS NULL OR fechaFin >= fechaInicio)
);
GO

-- ============================================================
-- 5. VERIFICACION DE LA ESTRUCTURA
-- ============================================================

-- celda: listar las tablas creadas
SELECT TABLE_NAME AS Tabla
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

-- celda: listar todas las constraints nombradas (PK, FK, UQ, CK, DF)
SELECT
    T.name  AS Tabla,
    C.name  AS Constraint_,
    C.type_desc AS Tipo
FROM sys.objects C
INNER JOIN sys.tables T ON C.parent_object_id = T.object_id
WHERE C.type IN ('PK', 'F', 'UQ', 'C', 'D')
ORDER BY T.name, C.type_desc, C.name;
GO
