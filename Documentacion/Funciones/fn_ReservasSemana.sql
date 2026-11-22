/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   fn_ReservasSemana

   problema: cada plan limita las clases por semana (Pase 3x, Pase 2x...).
   para reservar hay que saber cuántas clases ya tiene el socio esa semana.

   solución: función que devuelve cuántas reservas vigentes (Confirmada o
   Asistió) tiene el socio en la semana de la fecha que le pasamos
   (la semana es la que usa el servidor). la usa sp_ReservarClase.
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE FUNCTION dbo.fn_ReservasSemana (
    @id_socio   INT,
    @fecha      DATETIME2
)
RETURNS INT
AS
BEGIN
    DECLARE @cant INT;

    -- cuento las reservas vigentes del socio en la misma semana (y año) de la fecha
    SELECT @cant = COUNT(*)
    FROM dbo.RESERVAS r
    INNER JOIN dbo.CLASES_PROGRAMADAS cp ON cp.id_clase_prog = r.id_clase_prog
    WHERE r.id_socio = @id_socio
      AND r.estado_reserva IN ('Confirmada', 'Asistió')
      AND DATEPART(YEAR, cp.fecha_hora) = DATEPART(YEAR, @fecha)
      AND DATEPART(WEEK, cp.fecha_hora) = DATEPART(WEEK, @fecha);

    RETURN @cant;
END;
GO

---------- SELECTS DE PRUEBA
-- reservas del socio 1 esta semana
SELECT dbo.fn_ReservasSemana(1, GETDATE()) AS reservas_semana;

-- reservas del socio 1 en la semana del 12/11
SELECT dbo.fn_ReservasSemana(1, '2026-11-12 19:30') AS reservas_semana;
GO