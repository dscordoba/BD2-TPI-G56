/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   Sistema de gestión de un gimnasio
   Datos de prueba de GIMNASIO_DB (script compartido del equipo)
   Ejecutar DESPUÉS de GIMNASIO_DB.sql, sobre la base recién creada.


   ===================================================================== */

USE GIMNASIO_DB;
GO


-- USUARIOS de los profesores (el último está dado de baja)

-- ---------------------------------------------------------------------
INSERT INTO dbo.USUARIOS (id_perfil, dni, nombre, apellido, email, telefono, nombre_usuario, password_usuario, activo, fecha_baja) VALUES
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '28100200', 'Lucía', 'Fernández', 'lucia.fernandez@gimnasio.com', '1144440001', 'lfernandez', 'hash_demo_lfernandez', 1, NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '31200300', 'Diego', 'Romero',    'diego.romero@gimnasio.com',    '1144440002', 'dromero',    'hash_demo_dromero',    1, NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '33300400', 'Ana',   'Torres',    'ana.torres@gimnasio.com',      '1144440003', 'atorres',    'hash_demo_atorres',    1, NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '26400500', 'Pablo', 'Medina',    'pablo.medina@gimnasio.com',    NULL,         'pmedina',    'hash_demo_pmedina',    0, '2026-09-30 10:00:00');
GO

-- ---------------------------------------------------------------------
-- PROFESORES 
-- ---------------------------------------------------------------------
INSERT INTO dbo.PROFESORES (id_usuario, especialidad) VALUES
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '28100200'), 'Yoga y Pilates'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '31200300'), 'Funcional y Boxeo'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '33300400'), 'Spinning'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '26400500'), 'Musculación');
GO

-- ---------------------------------------------------------------------
-- ACTIVIDADES (Boxeo tiene cupo 3 para poder probar una clase llena)
-- ---------------------------------------------------------------------
INSERT INTO dbo.ACTIVIDADES (nombre_actividad, descripcion, cupo_maximo, duracion_minutos, activo) VALUES
('Yoga',      'Clase de yoga para todos los niveles',     15, 60, 1),
('Spinning',  'Ciclismo indoor con música',               20, 45, 1),
('Funcional', 'Entrenamiento funcional en circuito',      12, 50, 1),
('Boxeo',     'Boxeo recreativo, grupo reducido',          3, 60, 1);



