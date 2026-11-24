/*
    vw_AgendaClases (uso interno: Profesores y Administración)
    Problema: Saber qué clases dicta un profesor y cuántos socios tiene anotados
    requería unir varias tablas y contar reservas en cada consulta.
    Solución: La vista muestra en una sola consulta el profesor, la actividad, la fecha,
    la hora, la duración, el cupo máximo y la cantidad de reservas vigentes.
*/

CREATE VIEW dbo.vw_AgendaClases AS
SELECT
    cp.id_clase_prog,
    p.id_profesor,
    a.nombre_actividad              AS actividad,
    CAST(cp.fecha_hora AS DATE)     AS fecha_clase,
    CAST(cp.fecha_hora AS TIME)     AS hora_clase,
    a.duracion_minutos,
    a.cupo_maximo,
    COUNT(r.id_reserva)             AS reservas_vigentes
FROM dbo.CLASES_PROGRAMADAS cp
INNER JOIN dbo.ACTIVIDADES a
    ON cp.id_actividad = a.id_actividad
INNER JOIN dbo.PROFESORES p
    ON cp.id_profesor = p.id_profesor
LEFT JOIN dbo.RESERVAS r
    ON r.id_clase_prog = cp.id_clase_prog
   AND r.estado_reserva IN ('Confirmada', 'Asistió')
GROUP BY
    p.id_profesor, a.nombre_actividad, cp.fecha_hora,
    a.duracion_minutos, a.cupo_maximo, cp.id_clase_prog;
GO


/* PRUEBAS */
-- Mostrar toda la agenda
SELECT *
FROM dbo.vw_AgendaClases;

-- Agenda de un profesor
SELECT actividad, fecha_clase, hora_clase, duracion_minutos, reservas_vigentes, cupo_maximo
FROM dbo.vw_AgendaClases
WHERE id_profesor = 1
ORDER BY fecha_clase, hora_clase;

-- Cantidad de clases por profesor
SELECT id_profesor, COUNT(*) AS total_clases
FROM dbo.vw_AgendaClases
GROUP BY id_profesor
ORDER BY total_clases DESC;