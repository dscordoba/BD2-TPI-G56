/* =============================================================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   sp_ReporteProfesores

   Problema: evaluar el desempeño y la carga laboral de los profesores en un período requiere cruzar sus datos 
   personales con las clases que tuvieron programadas, diferenciando las dictadas de las canceladas, y
   calcular su nivel de convocatoria según los cupos y reservas activas.

   Solución: el procedimiento valida primero la coherencia del rango de fechas ingresado y, si se indica un 
   profesor puntual, verifica que exista. Luego agrupa las clases del período por profesor evitando
   duplicar métricas al contar las reservas de cada clase.

   Recibe: @fecha_desde, @fecha_hasta e @id_profesor (opcional, si es NULL devuelve el reporte de todos los 
   profesores con actividad)
   
   Devuelve: una fila por profesor con días trabajados, clases dictadas, clases canceladas, horas totales, 
   cupo ofrecido, asistentes convocados y porcentaje de ocupacion.
   
   Los errores se muestran en la pestaña Mensajes (PRINT en el CATCH).
   ============================================================================================================= */

USE GIMNASIO_DB;
GO

CREATE PROCEDURE dbo.sp_ReporteProfesores
    @fecha_desde DATETIME2,
    @fecha_hasta DATETIME2,
    @id_profesor INT = NULL
AS
BEGIN
    BEGIN TRY
        -- Valida fechas
        IF @fecha_desde IS NULL 
            OR @fecha_hasta IS NULL 
            OR @fecha_desde = '1900-01-01' 
            OR @fecha_hasta = '1900-01-01'
        BEGIN
            RAISERROR('Las fechas desde y hasta son requeridas.', 16, 1);
        END

        IF @fecha_desde > @fecha_hasta
        BEGIN
            RAISERROR('La fecha desde no puede ser mayor que la fecha hasta.', 16, 1);
        END

        -- Valida que el profesor exista en la BD
        IF @id_profesor IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM dbo.PROFESORES WHERE id_profesor = @id_profesor
        )
        BEGIN
            RAISERROR('El profesor indicado no existe en la base de datos.', 16, 1);
        END

        -- Procedimiento
        SELECT 
            P.id_profesor,
            U.nombre + ' ' + U.apellido AS profesor,
            ISNULL(P.especialidad, 'Sin especialidad') AS especialidad,
            COUNT(DISTINCT CASE WHEN CP.fecha_baja IS NULL THEN CAST(CP.fecha_hora AS DATE) END) AS dias_trabajados,
            COUNT(DISTINCT CASE WHEN CP.fecha_baja IS NULL THEN CP.id_clase_prog END) AS clases_dictadas,
            COUNT(DISTINCT CASE WHEN CP.fecha_baja IS NOT NULL THEN CP.id_clase_prog END) AS clases_canceladas,
            CAST(
                ISNULL(SUM(CASE WHEN CP.fecha_baja IS NULL THEN A.duracion_minutos ELSE 0 END) / 60.0, 0) 
            AS DECIMAL(6,2)) AS horas_dictadas,
            ISNULL(SUM(CASE WHEN CP.fecha_baja IS NULL THEN A.cupo_maximo ELSE 0 END), 0) AS cupo_total_ofrecido,
            ISNULL(SUM(CASE WHEN CP.fecha_baja IS NULL THEN R_Activas.cant_reservas ELSE 0 END), 0) AS total_asistentes,
            dbo.fn_CalcularPorcentajeOcupacion(
                ISNULL(SUM(CASE WHEN CP.fecha_baja IS NULL THEN R_Activas.cant_reservas ELSE 0 END), 0),
                ISNULL(SUM(CASE WHEN CP.fecha_baja IS NULL THEN A.cupo_maximo ELSE 0 END), 0)
            ) AS porcentaje_ocupacion
        FROM dbo.PROFESORES P
        INNER JOIN dbo.USUARIOS U 
            ON P.id_usuario = U.id_usuario
        INNER JOIN dbo.CLASES_PROGRAMADAS CP 
            ON P.id_profesor = CP.id_profesor
        INNER JOIN dbo.ACTIVIDADES A 
            ON CP.id_actividad = A.id_actividad
        OUTER APPLY (
            SELECT COUNT(*) AS cant_reservas
            FROM dbo.RESERVAS R
            WHERE R.id_clase_prog = CP.id_clase_prog
                AND R.fecha_baja IS NULL
                AND R.estado_reserva IN ('Confirmada', 'Asistió')
        ) R_Activas
        WHERE CP.fecha_hora BETWEEN @fecha_desde AND @fecha_hasta
            AND (@id_profesor IS NULL OR P.id_profesor = @id_profesor)
        GROUP BY P.id_profesor, U.nombre, U.apellido, P.especialidad
        ORDER BY clases_dictadas DESC, profesor ASC;     
    END TRY
    BEGIN CATCH
        PRINT 'Error en sp_ReporteProfesores: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

/* DEMO */
-- Ver el rendimiento de todos los profesores en noviembre 2026
EXEC dbo.sp_ReporteProfesores @fecha_desde = '2026-11-01', @fecha_hasta = '2026-11-30';

-- Consultar un profesor en particular (id_profesor = 2 -> Diego Romero)
EXEC dbo.sp_ReporteProfesores @fecha_desde = '2026-11-01', @fecha_hasta = '2026-11-30', @id_profesor = 2;

-- Período sin datos 
EXEC dbo.sp_ReporteProfesores @fecha_desde = '2030-01-01', @fecha_hasta = '2030-01-31';

-- Error de validación: fechas invertidas 
EXEC dbo.sp_ReporteProfesores @fecha_desde = '2026-11-30', @fecha_hasta = '2026-11-01';

-- Error de validación: profesor inexistente
EXEC dbo.sp_ReporteProfesores @fecha_desde = '2026-11-01', @fecha_hasta = '2026-11-30', @id_profesor = 999;