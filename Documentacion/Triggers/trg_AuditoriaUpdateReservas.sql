/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   trg_AuditoriaUpdateReservas

   Problema: cuando se modifica una reserva (por ejemplo cambia su estado
   de confirmada a asistio o cancelada), la columna fecha_update queda en
   NULL si no se actualiza a mano en cada consulta.

   Solucion: el trigger se dispara automaticamente despues de cualquier
   UPDATE sobre la tabla RESERVAS y completa la columna fecha_update con
   la fecha y hora actual del sistema.

   Tabla: dbo.RESERVAS (AFTER UPDATE)
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE TRIGGER dbo.trg_AuditoriaUpdateReservas
ON dbo.RESERVAS
AFTER UPDATE
AS
BEGIN
    UPDATE R
    SET R.fecha_update = GETDATE()
    FROM dbo.RESERVAS R
    INNER JOIN inserted I ON R.id_reserva = I.id_reserva;
END;
GO

/* DEMO */
-- Ver estado actual de la reserva 5 (estado 'Confirmada' y fecha_update en NULL)
SELECT id_reserva, id_socio, estado_reserva, fecha_alta, fecha_update
FROM dbo.RESERVAS
WHERE id_reserva = 5;

-- Modificar el estado de la reserva (dispara el trigger automáticamente)
UPDATE dbo.RESERVAS
SET estado_reserva = 'Asistió'
WHERE id_reserva = 5;

-- Volver a consultar para comprobar que fecha_update se cargó sola
SELECT id_reserva, id_socio, estado_reserva, fecha_alta, fecha_update
FROM dbo.RESERVAS
WHERE id_reserva = 5;