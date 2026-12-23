/* vw_PersonalSueldosAntiguedad (uso interno: Dueño y Administrador)
   Problema: los datos de quienes cobran sueldo (personal y profesores) estaban
   repartidos en varias tablas (PERSONAL, PROFESORES, USUARIOS y PERFILES), por lo
   que saber quién trabaja, con qué perfil, cuánto cobra y hace cuánto tiempo
   requería varias consultas.
   Solución: la vista los reúne en una sola consulta y muestra tipo, nombre, DNI,
   email, perfil, estado (Activo/Baja), sueldo, fecha de ingreso, fecha de baja y
   antigüedad en meses. La antigüedad se calcula (no se guarda): hasta hoy para
   quien está activo y hasta la fecha de baja para quien ya no trabaja. Permite
   obtener la gasto total en sueldos a nivel mensual, el sueldo promedio por perfil y el historial de bajas. */
USE GIMNASIO_DB;
GO

CREATE VIEW dbo.vw_PersonalSueldosAntiguedad
AS
SELECT
    'Personal'                                  AS tipo,
    pe.id_personal                              AS id_empleado,
    u.apellido + ', ' + u.nombre                AS persona,
    u.dni,
    u.email,
    pf.nombre_perfil                            AS perfil,
    CASE WHEN u.activo = 1 THEN 'Activo' ELSE 'Baja' END AS estado,
    pe.sueldo,
    pe.fecha_ingreso,
    u.fecha_baja,
    DATEDIFF(MONTH, pe.fecha_ingreso, ISNULL(u.fecha_baja, GETDATE())) AS antiguedad_meses
FROM dbo.PERSONAL pe
INNER JOIN dbo.USUARIOS u  ON u.id_usuario = pe.id_usuario
INNER JOIN dbo.PERFILES pf ON pf.id_perfil = u.id_perfil

UNION ALL

SELECT
    'Profesor',
    p.id_profesor,
    u.apellido + ', ' + u.nombre,
    u.dni,
    u.email,
    pf.nombre_perfil,
    CASE WHEN u.activo = 1 THEN 'Activo' ELSE 'Baja' END,
    p.sueldo,
    p.fecha_ingreso,
    u.fecha_baja,
    DATEDIFF(MONTH, p.fecha_ingreso, ISNULL(u.fecha_baja, GETDATE()))
FROM dbo.PROFESORES p
INNER JOIN dbo.USUARIOS u  ON u.id_usuario = p.id_usuario
INNER JOIN dbo.PERFILES pf ON pf.id_perfil = u.id_perfil;



GO


----------SELECTS DE PRUEBA


-- 1. Todo el personal y los profesores
SELECT * FROM dbo.vw_PersonalSueldosAntiguedad ORDER BY tipo, antiguedad_meses DESC;

-- 2. Solo activos, del más antiguo al más nuevo
SELECT tipo, persona, perfil, sueldo, fecha_ingreso, antiguedad_meses
FROM dbo.vw_PersonalSueldosAntiguedad
WHERE estado = 'Activo'
ORDER BY antiguedad_meses DESC;

-- 3. Quienes se fueron y cuánto estuvieron
SELECT tipo, persona, perfil, fecha_ingreso, fecha_baja, antiguedad_meses
FROM dbo.vw_PersonalSueldosAntiguedad
WHERE estado = 'Baja';

-- 4. Total gastado en sueldos de empleados activos
SELECT SUM(sueldo) AS nomina_activa
FROM dbo.vw_PersonalSueldosAntiguedad
WHERE estado = 'Activo';

-- 5. Gasto total de dinero en sueldos por tipo (personal / profesores)
SELECT tipo, COUNT(*) AS cantidad, SUM(sueldo) AS nomina
FROM dbo.vw_PersonalSueldosAntiguedad
WHERE estado = 'Activo'
GROUP BY tipo;

-- 6. Cantidad y sueldo promedio por perfil, solo activos
SELECT perfil, COUNT(*) AS cantidad, AVG(sueldo) AS sueldo_promedio
FROM dbo.vw_PersonalSueldosAntiguedad
WHERE estado = 'Activo'
GROUP BY perfil;

-- 7. Con menos de un año de antigüedad
SELECT tipo, persona, perfil, fecha_ingreso, antiguedad_meses
FROM dbo.vw_PersonalSueldosAntiguedad
WHERE antiguedad_meses < 12 AND estado = 'Activo';