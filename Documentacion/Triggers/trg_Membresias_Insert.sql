/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   trg_Membresias_Insert (AFTER INSERT sobre MEMBRESIAS)

   problema: un socio no puede tener dos membresías activas que cubran los
   mismos días. cuando mejora de plan se da de alta una nueva y la anterior
   tiene que quedar como historial, sin depender de que alguien se acuerde de
   apagarla a mano.

   solución: cuando se inserta una membresía activa, el trigger apaga las
   otras activas del mismo socio que se pisan en fechas con la nueva
   (activo = 0, con fecha_baja y fecha_update).

   ---------------------------------------------------------------------
   ajustes tras la devolucion del profesor (reentrega)

   1. renovacion anticipada: antes el trigger apagaba todas las membresias
      activas anteriores del socio. si renovaba por adelantado (la nueva
      empieza cuando termina la actual), la actual se daba de baja en el
      momento y el socio no podia reservar hasta que empezara la nueva. ahora
      solo apaga las que se pisan en fechas con la nueva (fecha_inicio y
      fecha_fin). si no se pisan, la actual sigue activa hasta que venza.
      sp_ReservarClase elige la membresia que cubre la fecha de la clase.

   2. buenas practicas: se agrego SET NOCOUNT ON.
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE TRIGGER dbo.trg_Membresias_Insert
ON dbo.MEMBRESIAS
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- apago las activas anteriores del mismo socio que se pisan en fechas con la nueva
    UPDATE m
    SET m.activo       = 0,
        m.fecha_baja   = GETDATE(),
        m.fecha_update = GETDATE()
    FROM dbo.MEMBRESIAS m
    INNER JOIN inserted i ON i.id_socio = m.id_socio
    WHERE i.activo = 1
      AND m.activo = 1
      AND m.id_membresia < i.id_membresia
      AND m.fecha_inicio <= i.fecha_fin
      AND m.fecha_fin    >= i.fecha_inicio;
END;
GO

---------- PRUEBA
-- antes: el socio 1 tiene una membresía activa (Pase Libre)
SELECT id_membresia, id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, activo, fecha_baja
FROM dbo.MEMBRESIAS WHERE id_socio = 1;

-- caso 1, mejora de plan: la nueva se pisa con la actual (tipo 2 = Pase 3x)
INSERT INTO dbo.MEMBRESIAS (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, cuota_al_dia, precio)
VALUES (1, 2, '2026-11-22', '2026-12-22', 1, 32000.00);

-- después: la anterior quedó inactiva con su fecha_baja y la nueva está activa
SELECT id_membresia, id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, activo, fecha_baja, fecha_update
FROM dbo.MEMBRESIAS WHERE id_socio = 1;

-- caso 2, renovación anticipada: la nueva empieza cuando termina la actual
INSERT INTO dbo.MEMBRESIAS (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, cuota_al_dia, precio)
VALUES (1, 2, '2026-12-23', '2027-01-22', 1, 32000.00);

-- después: la del caso 1 sigue activa (no se pisan) y la renovación también
SELECT id_membresia, id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, activo, fecha_baja, fecha_update
FROM dbo.MEMBRESIAS WHERE id_socio = 1;
GO
