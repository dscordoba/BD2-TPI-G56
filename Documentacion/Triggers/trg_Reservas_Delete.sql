/* =====================================================================
    TPI Base de Datos II - UTN FRGP - Equipo #56
    trg_Reservas_Delete

    Problema: las reglas del negocio establecen que las reservas no se
    eliminan físicamente, pero la tabla RESERVAS admitía sentencias DELETE.

    Solucion: el trigger intercepta cualquier intento de DELETE sobre
    RESERVAS y realiza una baja lógica pasando la reserva a estado
    'Cancelada' y completando fecha_baja y fecha_update.

    Tabla: dbo.RESERVAS (INSTEAD OF DELETE)

    # Ajustes tras la devolucion del profesor (reentrega):
    - Protección de reservas: se impide el DELETE físico convirtiéndolo
        en baja lógica.
    - Buenas prácticas: se incorpora SET NOCOUNT ON.
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE OR ALTER TRIGGER dbo.trg_Reservas_Delete
ON dbo.RESERVAS
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Baja lógica: pasa a estado 'Cancelada' en lugar de eliminar físicamente
    UPDATE reserva
    SET reserva.estado_reserva = 'Cancelada',
        reserva.fecha_baja     = GETDATE(),
        reserva.fecha_update   = GETDATE()
    FROM dbo.RESERVAS reserva
    INNER JOIN deleted reserva_borrada
        ON reserva_borrada.id_reserva = reserva.id_reserva
    WHERE reserva.estado_reserva <> 'Cancelada';

    -- Registra el cambio de estado en la tabla de auditoría
    INSERT INTO dbo.AUDITORIA_RESERVAS (id_reserva, estado_anterior, estado_nuevo, usuario_db, fecha_cambio)
    SELECT 
        reserva_borrada.id_reserva,
        reserva_borrada.estado_reserva,
        'Cancelada',
        SUSER_SNAME(),
        GETDATE()
    FROM deleted reserva_borrada
    WHERE reserva_borrada.estado_reserva <> 'Cancelada';
END;
GO

/* DEMO */
-- Consultar una reserva activa antes del DELETE (ej. id_reserva = 5)
SELECT id_reserva, id_socio, id_clase_prog, estado_reserva, fecha_baja, fecha_update
FROM dbo.RESERVAS
WHERE id_reserva = 5;

-- Intentar eliminarla fisicamente (se dispara trg_Reservas_Delete)
DELETE FROM dbo.RESERVAS
WHERE id_reserva = 5;

-- Comprobar que el registro NO se borro, sino que paso a 'Cancelada' y completo fecha_baja
SELECT id_reserva, id_socio, id_clase_prog, estado_reserva, fecha_baja, fecha_update
FROM dbo.RESERVAS
WHERE id_reserva = 5;

-- Verificar si quedo registrado en la tabla de auditoria
SELECT *
FROM dbo.AUDITORIA_RESERVAS
WHERE id_reserva = 5;