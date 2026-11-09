/* VW_MEMBRESIAS_DETALLE (uso interno: Dueño, Administrador y Recepción)
   Problema: los datos de las membresías de los socios estaban repartidos en dos
   tablas (MEMBRESIAS y TIPOS_MEMBRESIAS), por lo que saber qué tipo de pase tiene
   cada socio, cuántas clases por semana incluye, cuánto cuesta el pase y cuánto
   pagó realmente requería un JOIN en cada consulta.
   Solución: la vista los reúne en una sola consulta y muestra el id de la
   membresía, el socio, el tipo de pase, las clases por semana, el precio de lista,
   el precio cobrado, la fecha de inicio, la fecha de fin, si la cuota está al día
   y si la membresía está activa. Mostrar el precio de lista junto al precio
   cobrado permite detectar diferencias por aumentos o descuentos. Permite
   obtener la recaudación por tipo de pase, las cuotas pendientes de pago y la
   cantidad de socios por tipo de membresía. */





GO
CREATE VIEW dbo.vw_MembresiasDetalladas
AS
SELECT
    m.id_membresia,
    m.id_socio,
    t.id_tipo_membresia,
    t.nombre_tipo,
    t.clases_por_semana,
    t.precio_lista,
    m.precio            AS precio_cobrado,
    m.fecha_inicio,
    m.fecha_fin,
    m.cuota_al_dia,
    m.activo
FROM dbo.MEMBRESIAS m
INNER JOIN dbo.TIPOS_MEMBRESIAS t
        ON t.id_tipo_membresia = m.id_tipo_membresia;
GO
