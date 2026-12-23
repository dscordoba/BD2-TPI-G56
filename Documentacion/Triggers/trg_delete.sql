

/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   trg_Membresias_Delete 

   Problema: si se borra fisicamente una membresiaa se pierde el historial del socio y pueden fallar las FK de otras tablas.

   solucion: en lugar de borrar, el trigger realiza una baja logica para conservar los datos.
   (activo = 0, con fecha_baja y fecha_update).
===================================================================== */

USE GIMNASIO_DB;
GO

CREATE TRIGGER dbo.trg_Membresias_Delete
ON dbo.MEMBRESIAS
INSTEAD OF DELETE
AS
BEGIN

    UPDATE membresia
    SET membresia.activo       = 0,
        membresia.fecha_baja   = GETDATE(),
        membresia.fecha_update = GETDATE()
    FROM dbo.MEMBRESIAS membresia
    INNER JOIN deleted membresia_borrada
        ON membresia_borrada.id_membresia = membresia.id_membresia
    WHERE membresia.activo = 1;   -- si ya estaba dada de baja, no pisa su fecha_baja original

UPDATE reserva
    SET reserva.estado_reserva = 'Cancelada',
        reserva.fecha_baja     = GETDATE(),
        reserva.fecha_update   = GETDATE()
    FROM dbo.RESERVAS reserva
    INNER JOIN deleted membresia_borrada
        ON membresia_borrada.id_membresia = reserva.id_membresia
    INNER JOIN dbo.CLASES_PROGRAMADAS clase
        ON clase.id_clase_prog = reserva.id_clase_prog
    WHERE reserva.estado_reserva = 'Confirmada'
      AND clase.fecha_hora > GETDATE();
END;
GO



