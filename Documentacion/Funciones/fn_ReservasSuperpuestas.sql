/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   fn_ReservasSuperpuestas

   problema: un socio no puede estar anotado en dos clases a la misma hora.
   como cada actividad dura distinto, no alcanza con comparar la hora de
   inicio: hay que ver también cuándo termina cada clase.

   solución: función que devuelve cuántas reservas vigentes (Confirmada o
   Asistió) tiene el socio que se pisan con la clase indicada. cada clase
   ocupa desde su fecha_hora hasta fecha_hora + duracion_minutos. la usa
   sp_ReservarClase.

   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE FUNCTION dbo.fn_ReservasSuperpuestas (
    @id_socio       INT,
    @id_clase_prog  INT
)
RETURNS INT
AS
BEGIN
    DECLARE @inicio DATETIME2;
    DECLARE @fin    DATETIME2;
    DECLARE @cant   INT;

    -- cuándo empieza y cuándo termina la clase que quiere reservar
    SELECT @inicio = cp.fecha_hora,
           @fin    = DATEADD(MINUTE, a.duracion_minutos, cp.fecha_hora)
    FROM dbo.CLASES_PROGRAMADAS cp
    INNER JOIN dbo.ACTIVIDADES a ON a.id_actividad = cp.id_actividad
    WHERE cp.id_clase_prog = @id_clase_prog;

    -- reservas del socio que empiezan antes de que termine esta y terminan después de que empiece
    SELECT @cant = COUNT(*)
    FROM dbo.RESERVAS r
    INNER JOIN dbo.CLASES_PROGRAMADAS cp ON cp.id_clase_prog = r.id_clase_prog
    INNER JOIN dbo.ACTIVIDADES a ON a.id_actividad = cp.id_actividad
    WHERE r.id_socio = @id_socio
      AND r.estado_reserva IN ('Confirmada', 'Asistió')
      AND cp.id_clase_prog != @id_clase_prog
      AND cp.fecha_baja IS NULL
      AND cp.fecha_hora < @fin
      AND @inicio < DATEADD(MINUTE, a.duracion_minutos, cp.fecha_hora);

    RETURN @cant;
END;
GO

---------- SELECTS DE PRUEBA
-- el socio 1 con la clase de Boxeo (id 4): no se pisa con su Yoga del 09/11
SELECT dbo.fn_ReservasSuperpuestas(1, 4) AS reservas_que_se_pisan;     -- esperado: 0

-- el socio 5 con la clase de Funcional (id 3): no se pisa con su Pilates de las 10:30
SELECT dbo.fn_ReservasSuperpuestas(5, 3) AS reservas_que_se_pisan;     -- esperado: 0
GO
