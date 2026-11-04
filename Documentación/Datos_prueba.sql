/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   Sistema de gestión de un gimnasio
   Datos de prueba de GIMNASIO_DB (script compartido del equipo)
   Ejecutar DESPUÉS de GIMNASIO_DB.sql, sobre la base recién creada.
   ===================================================================== */

USE GIMNASIO_DB;
GO

-- ---------------------------------------------------------------------
-- PERFILES de los usuarios (Invitado está inactivo)
-- ---------------------------------------------------------------------
INSERT INTO dbo.PERFILES (nombre_perfil, descripcion, permisos, activo)
VALUES 
('Dueño', 'Propietario del gimnasio con acceso total a la configuración y finanzas', 'SUPERADMIN', 1),
('Administrador', 'Gestión diaria del gimnasio, alta de profesores, planes y reportes', 'ADMIN', 1),
('Socio', 'Cliente con membresía activa. Puede asistir a las instalaciones y reservar actividades', 'CLIENT', 1),
('Profesor', 'Gestión de clases, marcado de asistencia de alumnos y horarios asignados', 'STAFF_TEACHER', 1),
('Recepcionista', 'Control de acceso en puerta, venta de membresías y cobros diarios', 'STAFF_DESK', 1),
('Invitado', 'Perfil de prueba para pases diarios o temporales - Actualmente deshabilitado', 'GUEST', 0);
GO

-- ---------------------------------------------------------------------
-- USUARIOS de los socios (Julieta está dada de baja)
-- ---------------------------------------------------------------------
INSERT INTO dbo.USUARIOS (id_perfil, dni, nombre, apellido, email, telefono, nombre_usuario, password_usuario, activo, fecha_alta, fecha_update, fecha_baja) VALUES
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111001', 'Juan',      'Pérez',    'juan.perez@mail.com',      '1155550001', 'jperez',    'hash_demo_jperez',    1, '2026-10-01 10:00:00', '2026-10-21 16:30:00', NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111002', 'María',     'González', 'maria.gonzalez@mail.com',  '1155550002', 'mgonzalez', 'hash_demo_mgonzalez', 1, '2026-10-02 11:15:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111003', 'Carlos',    'Ruiz',     'carlos.ruiz@mail.com',     '1155550003', 'cruiz',     'hash_demo_cruiz',     1, '2026-10-03 09:40:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111004', 'Sofía',     'Martínez', 'sofia.martinez@mail.com',  '1155550004', 'smartinez', 'hash_demo_smartinez', 1, '2026-08-28 18:00:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111005', 'Lucas',     'Álvarez',  'lucas.alvarez@mail.com',   '1155550005', 'lalvarez',  'hash_demo_lalvarez',  1, '2026-10-10 12:20:00', '2026-10-25 09:00:00', NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111006', 'Valentina', 'López',    'valentina.lopez@mail.com', '1155550006', 'vlopez',    'hash_demo_vlopez',    1, '2026-10-12 15:45:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111007', 'Mateo',     'Díaz',     'mateo.diaz@mail.com',      '1155550007', 'mdiaz',     'hash_demo_mdiaz',     1, '2026-10-15 19:10:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111008', 'Camila',    'Herrera',  'camila.herrera@mail.com',  NULL,         'cherrera',  'hash_demo_cherrera',  1, '2026-10-16 08:30:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111009', 'Nicolás',   'Acosta',   'nicolas.acosta@mail.com',  '1155550009', 'nacosta',   'hash_demo_nacosta',   1, '2026-08-15 17:00:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111010', 'Julieta',   'Castro',   'julieta.castro@mail.com',  '1155550010', 'jcastro',   'hash_demo_jcastro',   0, '2026-06-20 10:00:00', NULL,                  '2026-09-30 10:00:00'),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111011', 'Tomás',     'Benítez',  'tomas.benitez@mail.com',   '1155550011', 'tbenitez',  'hash_demo_tbenitez',  1, '2026-10-25 14:00:00', NULL,                  NULL);
GO

-- ---------------------------------------------------------------------
-- USUARIOS de los profesores (Pablo está dado de baja)
-- ---------------------------------------------------------------------
INSERT INTO dbo.USUARIOS (id_perfil, dni, nombre, apellido, email, telefono, nombre_usuario, password_usuario, activo, fecha_alta, fecha_update, fecha_baja) VALUES
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '28100200', 'Lucía', 'Fernández', 'lucia.fernandez@gimnasio.com', '1144440001', 'lfernandez', 'hash_demo_lfernandez', 1, '2025-01-15 09:00:00', NULL, NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '31200300', 'Diego', 'Romero',    'diego.romero@gimnasio.com',    '1144440002', 'dromero',    'hash_demo_dromero',    1, '2025-01-15 09:00:00', NULL, NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '33300400', 'Ana',   'Torres',    'ana.torres@gimnasio.com',      '1144440003', 'atorres',    'hash_demo_atorres',    1, '2025-01-15 09:00:00', NULL, NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '26400500', 'Pablo', 'Medina',    'pablo.medina@gimnasio.com',    NULL,         'pmedina',    'hash_demo_pmedina',    0, '2025-01-15 09:00:00', NULL, '2026-09-30 10:00:00'),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Profesor'), '35500600', 'Julián','Vega',      'julian.vega@gimnasio.com',     NULL,         'jvega',      'hash_demo_jvega',      1, '2026-06-02 09:00:00', NULL, NULL);
GO

-- ---------------------------------------------------------------------
-- USUARIOS del personal: dueño y administradores (Hernán está dado de baja)
-- ---------------------------------------------------------------------
INSERT INTO dbo.USUARIOS (id_perfil, dni, nombre, apellido, email, telefono, nombre_usuario, password_usuario, activo, fecha_alta, fecha_update, fecha_baja) VALUES
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Dueño'),         '27555666', 'Carolina', 'Ibarra', 'carolina.ibarra@gimnasio.com', '1144440011', 'cibarra', 'hash_demo_cibarra', 1, '2025-01-10 09:00:00', '2026-03-05 11:00:00', NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Administrador'), '29333444', 'Martín',   'Sosa',   'martin.sosa@gimnasio.com',     '1144440012', 'msosa',   'hash_demo_msosa',   1, '2025-01-15 09:00:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Administrador'), '30111222', 'Laura',    'Gómez',  'laura.gomez@gimnasio.com',     '1144440013', 'lgomez',  'hash_demo_lgomez',  1, '2025-01-15 09:00:00', NULL,                  NULL),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Administrador'), '32777888', 'Hernán',   'Paz',    'hernan.paz@gimnasio.com',      NULL,         'hpaz',    'hash_demo_hpaz',    0, '2025-01-15 09:00:00', NULL,                  '2026-09-30 10:00:00'),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Administrador'), '36600700', 'Valeria',  'Núñez',  'valeria.nunez@gimnasio.com',   '1144440014', 'vnunez',  'hash_demo_vnunez',  1, '2026-09-15 09:00:00', NULL,                  NULL);
GO

-- ---------------------------------------------------------------------
-- PROFESORES 
-- ---------------------------------------------------------------------
INSERT INTO dbo.PROFESORES (id_usuario, especialidad, sueldo, fecha_ingreso) VALUES
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '28100200'), 'Yoga y Pilates',    780000.00, '2022-03-01'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '31200300'), 'Funcional y Boxeo', 820000.00, '2021-08-15'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '33300400'), 'Spinning',          760000.00, '2023-02-01'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '26400500'), 'Musculación',       700000.00, '2020-05-10'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '35500600'), NULL,                690000.00, '2026-06-02');
GO

-- ---------------------------------------------------------------------
-- PERSONAL 
-- ---------------------------------------------------------------------
INSERT INTO dbo.PERSONAL (id_usuario, sueldo, fecha_ingreso) VALUES
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '27555666'), 1500000.00, '2019-06-01'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '29333444'),  900000.00, '2021-03-15'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '30111222'),  850000.00, '2022-09-01'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '32777888'),  800000.00, '2023-01-10'),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '36600700'),  780000.00, '2026-09-15');
GO

-- ---------------------------------------------------------------------
-- ACTIVIDADES (Boxeo tiene cupo 3 para poder probar una clase llena)
-- ---------------------------------------------------------------------
INSERT INTO dbo.ACTIVIDADES (nombre_actividad, descripcion, cupo_maximo, duracion_minutos, activo) VALUES
('Yoga',       'Clase de yoga para todos los niveles',    15, 60, 1),
('Spinning',   'Ciclismo indoor con música',              20, 45, 1),
('Funcional',  'Entrenamiento funcional en circuito',     12, 50, 1),
('Boxeo',      'Boxeo recreativo, grupo reducido',         3, 60, 1),
('Pilates',    'Pilates de suelo con foco en postura',    10, 55, 1),
('Crossfit',   NULL,                                       8, 60, 0),
('Stretching', 'Elongación y movilidad',                  25, 30, 1);
GO

-- ---------------------------------------------------------------------
-- SOCIOS (40111005 (Vencido) - 40111007 (Vencido) - 40111009 (Vencido) - 40111010 (Baja / Vencido))
-- ---------------------------------------------------------------------
INSERT INTO dbo.SOCIOS (id_usuario, certificado_medico_vigente) VALUES
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111001'), 1), 
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111002'), 1), 
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111003'), 1), 
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111004'), 1), 
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111005'), 0),  
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111006'), 1), 
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111007'), 0),  
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111008'), 1), 
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111009'), 0), 
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111010'), 0),  
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111011'), 1); 
GO