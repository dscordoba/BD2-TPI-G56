
/* VW_MEMBRESIAS_DETALLADAS (uso unicamente interno: Dueño, Administrador y Recepcion)
ya que los datos de las membresias de los socios se encontraban en dos tablas distintas (MEMBRESIAS y TIPOS_MEMBRESIAS) para lo cual identificar que tipo de pase tiene 
cada socio , cuantas clases por semana estan incluidas , el valor del pase y cuanto pago realmente se requeria un join en cada consulta.
esta vista soluciona dicho problema y a su vez reune en una sola consulta , mostrando el id de la membresia , el socio, el tipo de pase, las clases por semana, el precio de lista,
el precio cobrado, la fecha de inicio, la fecha de fin, si la cuota esta al dia y si la membresia se encuentra activa.
Mostrar el precio de lista junto al precio cobrado nos permite detectar diferencias por aumentos o descuentos, permite  obtener la recaudacion por tipo de pase, las cuotas pendientes de pago y la
cantidad de socios por tipo de membresia para poder realizar de manera mas eficiente reportes y ayudar a la toma de decisiones de negocio.
*/


GO
CREATE VIEW dbo.vw_MembresiasDetalladas
AS
SELECT
    membresia.id_membresia,
    membresia.id_socio,
    CONCAT(usuario.nombre, ' ', usuario.apellido)    AS nombre_socio,
    tipo.id_tipo_membresia,
    tipo.nombre_tipo,
    tipo.clases_por_semana,
    tipo.precio_lista,
    membresia.precio    AS precio_cobrado,
    tipo.precio_lista - membresia.precio    AS diferencia_precio,
    membresia.fecha_inicio,
    membresia.fecha_fin,
    DATEDIFF(DAY, CAST(GETDATE() AS DATE), membresia.fecha_fin)    AS dias_para_vencimiento,
    membresia.cuota_al_dia,
    membresia.activo,
    CASE
        WHEN membresia.activo = 0 THEN 'Inactiva'
        WHEN membresia.fecha_fin < CAST(GETDATE() AS DATE) THEN 'Vencida'
        WHEN membresia.cuota_al_dia = 0 THEN 'Con deuda'
        ELSE 'Vigente'
    END    AS estado
FROM dbo.MEMBRESIAS membresia
INNER JOIN dbo.TIPOS_MEMBRESIAS tipo
        ON tipo.id_tipo_membresia = membresia.id_tipo_membresia
INNER JOIN dbo.SOCIOS socio
        ON socio.id_socio = membresia.id_socio
INNER JOIN dbo.USUARIOS usuario
        ON usuario.id_usuario = socio.id_usuario;
GO