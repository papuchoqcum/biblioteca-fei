USE BibliotecaFEI;
GO
/* Procedimiento: dbo.sps_reporte_adeudos_alumnos
Objetivo: Reporte oficial 3. Auditoria y adeudos totales por multas en
          estudiantes.
Autor: Luis (Student CEO) | Requerimientos/RN: RF-08, RN-10
Parametros:
  @adeudoMinimo DECIMAL(8,2) = 0.01  filtro HAVING sobre el adeudo acumulado
  @soloVigentes BIT = 0              1 = solo sanciones aun sin cerrar
Nota de diseno: @adeudoMinimo se resuelve UNA vez en #Alcanzados y los tres
      conjuntos se filtran contra esa lista. Si el filtro se aplicara solo al
      primer SELECT, el detalle y los totales reportarian estudiantes que el
      resumen ya habia descartado, y el reporte se contradiria a si mismo.
Resultado:
  conjunto 1: un renglon por estudiante con su adeudo total, cuantas
      sanciones acumula, el desglose por motivo y su estado de bloqueo.
  conjunto 2: auditoria linea por linea de cada sancion, con el folio, el
      ejemplar y los dias de atraso que la originaron.
  conjunto 3: totales generales para el cierre del reporte.
Tecnicas usadas: INNER JOIN de seis tablas, SUM, COUNT, MAX, AVG, GROUP BY y
      HAVING sobre el agregado.
Alcance: el enunciado pide adeudos de ESTUDIANTES, por eso el INNER JOIN con
      Estudiantes deja fuera a los docentes a proposito.
Pruebas: valida (@adeudoMinimo = 0.01), frontera (adeudo exactamente igual al
      minimo), invalida (@adeudoMinimo muy alto devuelve vacio).
*/
CREATE OR ALTER PROCEDURE dbo.sps_reporte_adeudos_alumnos
    @adeudoMinimo DECIMAL(8,2) = 0.01,
    @soloVigentes BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    -- Quienes alcanzan el adeudo minimo. Se calcula una sola vez para que los
    -- tres conjuntos hablen del mismo grupo de estudiantes.
    IF OBJECT_ID('tempdb..#Alcanzados') IS NOT NULL DROP TABLE #Alcanzados;

    SELECT est.matricula
    INTO #Alcanzados
    FROM Sanciones s
    INNER JOIN Prestamos   p   ON s.idFolioPrestamo_FK = p.idFolioPrestamo
    INNER JOIN PersonasFEI per ON p.idPersonaFEI_FK = per.idPersonaFEI
    INNER JOIN Estudiantes est ON per.idPersonaFEI = est.idPersonaFEI_FK
    WHERE (@soloVigentes = 0 OR s.fechaFin IS NULL)
    GROUP BY est.matricula
    HAVING SUM(s.montoMulta) >= @adeudoMinimo;

    -- conjunto 1: adeudo acumulado por estudiante
    SELECT
        est.matricula,
        per.apPaterno + ' ' + ISNULL(per.apMaterno,'') + ', ' + per.nombre AS estudiante,
        per.correo,
        COUNT(s.idNumSancion)        AS totalSanciones,
        SUM(s.montoMulta)            AS adeudoTotal,
        SUM(CASE WHEN s.motivo = 'Retraso' THEN s.montoMulta ELSE 0 END) AS porRetraso,
        SUM(CASE WHEN s.motivo = 'Dano'    THEN s.montoMulta ELSE 0 END) AS porDano,
        SUM(CASE WHEN s.motivo = 'Perdida' THEN s.montoMulta ELSE 0 END) AS porPerdida,
        MAX(s.montoMulta)            AS sancionMasAlta,
        CAST(AVG(s.montoMulta) AS DECIMAL(8,2)) AS sancionPromedio,
        MIN(s.fechaInicio)           AS primeraSancion,
        CASE WHEN per.bloqSistema = 1 THEN 'Bloqueado' ELSE 'Activo' END AS estatusUsuario
    FROM Sanciones s
    INNER JOIN Prestamos   p   ON s.idFolioPrestamo_FK = p.idFolioPrestamo
    INNER JOIN PersonasFEI per ON p.idPersonaFEI_FK = per.idPersonaFEI
    INNER JOIN Estudiantes est ON per.idPersonaFEI = est.idPersonaFEI_FK
    INNER JOIN #Alcanzados   al ON est.matricula = al.matricula
    WHERE (@soloVigentes = 0 OR s.fechaFin IS NULL)
    GROUP BY est.matricula, per.apPaterno, per.apMaterno, per.nombre,
             per.correo, per.bloqSistema
    ORDER BY adeudoTotal DESC, estudiante;

    -- conjunto 2: auditoria de cada sancion
    SELECT
        s.idNumSancion               AS sancion,
        est.matricula,
        per.apPaterno + ', ' + per.nombre AS estudiante,
        s.motivo,
        s.fechaInicio,
        s.fechaFin,
        s.montoMulta,
        p.idFolioPrestamo            AS folio,
        e.idNumeroRecurso            AS ejemplar,
        m.titulo,
        dp.fechaLimite,
        dp.fechaDevolucion,
        DATEDIFF(DAY, dp.fechaLimite, ISNULL(dp.fechaDevolucion, CAST(GETDATE() AS DATE))) AS diasAtraso
    FROM Sanciones s
    INNER JOIN Prestamos         p   ON s.idFolioPrestamo_FK = p.idFolioPrestamo
    INNER JOIN PersonasFEI       per ON p.idPersonaFEI_FK = per.idPersonaFEI
    INNER JOIN Estudiantes       est ON per.idPersonaFEI = est.idPersonaFEI_FK
    INNER JOIN DetallesPrestamos dp  ON p.idFolioPrestamo = dp.idFolioPrestamo_FK
    INNER JOIN Ejemplares        e   ON dp.idNumeroRecurso_FK = e.idNumeroRecurso
    INNER JOIN Materiales        m   ON e.idMaterial_FK = m.idMaterial
    INNER JOIN #Alcanzados       al  ON est.matricula = al.matricula
    WHERE (@soloVigentes = 0 OR s.fechaFin IS NULL)
    ORDER BY s.montoMulta DESC, s.idNumSancion;

    -- conjunto 3: totales generales
    SELECT
        COUNT(DISTINCT est.matricula) AS estudiantesConAdeudo,
        COUNT(s.idNumSancion)         AS sancionesRegistradas,
        SUM(s.montoMulta)             AS adeudoGlobal,
        CAST(AVG(s.montoMulta) AS DECIMAL(8,2)) AS adeudoPromedioPorSancion
    FROM Sanciones s
    INNER JOIN Prestamos   p   ON s.idFolioPrestamo_FK = p.idFolioPrestamo
    INNER JOIN PersonasFEI per ON p.idPersonaFEI_FK = per.idPersonaFEI
    INNER JOIN Estudiantes est ON per.idPersonaFEI = est.idPersonaFEI_FK
    INNER JOIN #Alcanzados   al ON est.matricula = al.matricula
    WHERE (@soloVigentes = 0 OR s.fechaFin IS NULL);

    DROP TABLE #Alcanzados;
END;
GO
