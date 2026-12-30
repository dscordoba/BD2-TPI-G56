/* =============================================================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   vw_ReservasSocios (uso interno: Socios, Profesores y Administración)

   Problema: Los datos de las clases que toma cada socio estaban repartidos en múltiples tablas 
   (SOCIOS, RESERVAS, CLASES_PROGRAMADAS y ACTIVIDADES), por lo que conocer el historial de asistencia de un cliente, 
   qué disciplinas practica y en qué horarios, requería realizar consultas complejas con múltiples uniones.

   Solución: La vista unifica el flujo en una sola consulta y muestra el identificador del socio, nombre, 
   apellido, nombre de la actividad, fecha de la clase, hora de la clase y el estado actual de la reserva (Confirmada o Cancelada).
   Funciona como el historial deportivo del socio, permitiendo consultar la actividad individual por cliente, 
   calcular el porcentaje de ausentismo o cancelaciones, y conocer cuáles son las actividades más reservadas en el mes.

   # Ajustes tras la devolucion del profesor (reentrega)
   - Columnas: se agregan id_reserva y el nombre completo del profesor asignado a la clase.
   - Consultas de ejemplo: se incorpora el calculo de porcentaje de ausentismo sobre la vista.
   ============================================================================================================= */

USE GIMNASIO_DB;
GO

CREATE OR ALTER VIEW dbo.vw_ReservasSocios AS
SELECT
    r.id_reserva,
    s.id_socio,
    u.nombre + ' ' + u.apellido     AS socio,
    a.nombre_actividad              AS actividad,
    up.nombre + ' ' + up.apellido   AS profesor,
    CAST(cp.fecha_hora AS DATE)     AS fecha_clase,
    CAST(cp.fecha_hora AS TIME)     AS hora_clase,
    r.estado_reserva                AS estado
FROM dbo.RESERVAS r
INNER JOIN dbo.SOCIOS s
    ON r.id_socio = s.id_socio
INNER JOIN dbo.USUARIOS u
    ON s.id_usuario = u.id_usuario
INNER JOIN dbo.CLASES_PROGRAMADAS cp
    ON r.id_clase_prog = cp.id_clase_prog
INNER JOIN dbo.ACTIVIDADES a
    ON cp.id_actividad = a.id_actividad
INNER JOIN dbo.PROFESORES p
    ON cp.id_profesor = p.id_profesor
INNER JOIN dbo.USUARIOS up
    ON p.id_usuario = up.id_usuario;
GO

/* DEMO */
-- Mostrar todas las reservas detalladas
SELECT * 
FROM dbo.vw_ReservasSocios;

-- Mostrar historial por socio (incluyendo el profesor asignado)
SELECT id_reserva, actividad, profesor, fecha_clase, hora_clase, estado
FROM dbo.vw_ReservasSocios
WHERE id_socio = 1
ORDER BY fecha_clase DESC, hora_clase DESC;

-- Contar y agrupar reservas por estado de la reserva ('Confirmada', 'Cancelada', 'Asistió', 'Ausente')
SELECT estado, COUNT(*) AS total_reservas
FROM dbo.vw_ReservasSocios
GROUP BY estado;

-- Actividades ordenadas por mayor cantidad de reservas vigentes
SELECT actividad, COUNT(*) AS total_reservas
FROM dbo.vw_ReservasSocios
WHERE estado IN ('Confirmada', 'Asistió')
GROUP BY actividad
ORDER BY total_reservas DESC;

-- Cálculo de porcentaje de ausentismo y cancelaciones por actividad
SELECT
    actividad,
    COUNT(*)                                                              AS total_reservas,
    SUM(CASE WHEN estado = 'Asistió' THEN 1 ELSE 0 END)                   AS asistencias,
    SUM(CASE WHEN estado = 'Ausente' THEN 1 ELSE 0 END)                   AS ausencias,
    SUM(CASE WHEN estado = 'Cancelada' THEN 1 ELSE 0 END)                 AS cancelaciones,
    dbo.fn_CalcularPorcentajeOcupacion(
        SUM(CASE WHEN estado = 'Ausente' THEN 1 ELSE 0 END),
        COUNT(*)
    )                                                                     AS porcentaje_ausentismo
FROM dbo.vw_ReservasSocios
GROUP BY actividad
ORDER BY porcentaje_ausentismo DESC;