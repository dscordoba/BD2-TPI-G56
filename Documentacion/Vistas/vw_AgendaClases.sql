/*
    vw_AgendaClases (uso interno: Profesores y Administracion)

   El objetivo de esta vista es brindarle la informacion sobre que clases dicta un profesor y cuantos socios tiene inscriptos a la misma. 
   para lograrlo requeria unir varias tablas y contar reservas en cada consulta. la Solucion en esta vista es poder mostrar en una sola consulta el profesor, la actividad, la fecha,
    la hora, la duracion, el cupo maximo y la cantidad de reservas vigentes.
*/




GO
ALTER VIEW dbo.vw_AgendaClases AS
SELECT
    clase.id_clase_prog,
    profesor.id_profesor,
    CONCAT(usuario.nombre, ' ', usuario.apellido)    AS nombre_profesor,
    act.nombre_actividad                AS actividad,
    CAST(clase.fecha_hora AS DATE)      AS fecha_clase,
    CAST(clase.fecha_hora AS TIME)      AS hora_clase,
    act.duracion_minutos,
    act.cupo_maximo,
    COUNT(reserva.id_reserva)           AS reservas_vigentes,
    CASE
        WHEN clase.fecha_baja IS NOT NULL THEN 0
        ELSE act.cupo_maximo - COUNT(reserva.id_reserva)
    END                                 AS lugares_disponibles,
    CASE
        WHEN clase.fecha_baja IS NOT NULL THEN 'Cancelada'
        ELSE 'Activa'
    END                                 AS estado_clase
FROM dbo.CLASES_PROGRAMADAS clase
INNER JOIN dbo.ACTIVIDADES act
    ON clase.id_actividad = act.id_actividad
INNER JOIN dbo.PROFESORES profesor
    ON clase.id_profesor = profesor.id_profesor
INNER JOIN dbo.USUARIOS usuario
    ON usuario.id_usuario = profesor.id_usuario
LEFT JOIN dbo.RESERVAS reserva
    ON reserva.id_clase_prog = clase.id_clase_prog
   AND reserva.estado_reserva IN ('Confirmada', 'Asistió')
GROUP BY
    profesor.id_profesor, usuario.nombre, usuario.apellido,
    act.nombre_actividad, clase.fecha_hora, clase.fecha_baja,
    act.duracion_minutos, act.cupo_maximo, clase.id_clase_prog;
GO

/*testing
**** Mostrar toda la agenda

SELECT *
FROM dbo.vw_AgendaClases;

**** Agenda de un profesor

SELECT actividad, fecha_clase, hora_clase, duracion_minutos, reservas_vigentes, cupo_maximo
FROM dbo.vw_AgendaClases
WHERE id_profesor = 1
ORDER BY fecha_clase, hora_clase;

**** Cantidad de clases por profesor

SELECT id_profesor, COUNT(*) AS total_clases
FROM dbo.vw_AgendaClases
GROUP BY id_profesor
ORDER BY total_clases DESC;

*/