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

   # Ajustes tras la devolucion del profesor (reentrega)
   - Auditoria: se registra estado anterior, estado nuevo, usuario y fecha 
    en dbo.AUDITORIA_RESERVAS.
   - Baja logica: se completa fecha_baja automaticamente cuando la reserva 
    pasa a 'Cancelada'.
   - Buenas practicas: se incorpora SET NOCOUNT ON.
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE OR ALTER TRIGGER dbo.trg_AuditoriaUpdateReservas
ON dbo.RESERVAS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF TRIGGER_NESTLEVEL() > 1
        RETURN;

    UPDATE R
    SET R.fecha_update = GETDATE(),
        R.fecha_baja   = CASE WHEN I.estado_reserva = 'Cancelada' THEN GETDATE() ELSE NULL END
    FROM dbo.RESERVAS R
    INNER JOIN inserted I ON R.id_reserva = I.id_reserva;

    INSERT INTO dbo.AUDITORIA_RESERVAS (id_reserva, estado_anterior, estado_nuevo, usuario_db, fecha_cambio)
    SELECT I.id_reserva, D.estado_reserva, I.estado_reserva, SUSER_SNAME(), GETDATE()
    FROM inserted I
    INNER JOIN deleted D ON I.id_reserva = D.id_reserva
    WHERE I.estado_reserva <> D.estado_reserva;
END;
GO

/* DEMO */
-- Ver estado actual de la reserva 5 (estado 'Confirmada' y fecha_update en NULL)
SELECT id_reserva, id_socio, estado_reserva, fecha_alta, fecha_update, fecha_baja
FROM dbo.RESERVAS
WHERE id_reserva = 5;

-- Modificar el estado de la reserva (dispara el trigger automáticamente)
UPDATE dbo.RESERVAS
SET estado_reserva = 'Confirmada'
WHERE id_reserva = 5;

-- Comprobar que fecha_update se cargó sola y que se registró en la auditoría
SELECT id_reserva, id_socio, estado_reserva, fecha_alta, fecha_update, fecha_baja
FROM dbo.RESERVAS
WHERE id_reserva = 5;

SELECT * FROM dbo.AUDITORIA_RESERVAS WHERE id_reserva = 5;