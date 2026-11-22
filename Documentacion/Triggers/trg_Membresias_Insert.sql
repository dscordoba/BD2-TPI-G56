/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   trg_Membresias_Insert (AFTER INSERT sobre MEMBRESIAS)

   problema: un socio tiene una sola membresía activa. cuando mejora de plan
   se da de alta una nueva y la anterior tiene que quedar como historial, sin
   depender de que alguien se acuerde de apagarla a mano.

   solución: cuando se inserta una membresía activa, el trigger apaga las
   otras activas del mismo socio (activo = 0, con fecha_baja y fecha_update).
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE TRIGGER dbo.trg_Membresias_Insert
ON dbo.MEMBRESIAS
AFTER INSERT
AS
BEGIN
    -- apago las activas anteriores del mismo socio
    UPDATE m
    SET m.activo       = 0,
        m.fecha_baja   = GETDATE(),
        m.fecha_update = GETDATE()
    FROM dbo.MEMBRESIAS m
    INNER JOIN inserted i ON i.id_socio = m.id_socio
    WHERE i.activo = 1
      AND m.activo = 1
      AND m.id_membresia < i.id_membresia;
END;
GO

---------- PRUEBA
-- antes: el socio 1 tiene una membresía activa (Pase Libre)
SELECT id_membresia, id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, activo, fecha_baja
FROM dbo.MEMBRESIAS WHERE id_socio = 1;

-- le damos de alta una membresía nueva (tipo 2 = Pase 3x, mejora de plan)
INSERT INTO dbo.MEMBRESIAS (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, cuota_al_dia, precio)
VALUES (1, 2, '2026-11-22', '2026-12-22', 1, 32000.00);

-- después: la anterior quedó inactiva con su fecha_baja y la nueva está activa
SELECT id_membresia, id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, activo, fecha_baja, fecha_update
FROM dbo.MEMBRESIAS WHERE id_socio = 1;
GO