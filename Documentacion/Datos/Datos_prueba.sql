/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   Sistema de gestión de un gimnasio
   Datos de prueba de GIMNASIO_DB (script compartido del equipo)
   Ejecutar DESPUÉS de GIMNASIO_DB.sql, sobre la base recién creada.

   El archivo tiene dos partes, se ejecuta entero y una sola vez:
   PARTE 1: datos base del equipo (perfiles, usuarios, socios, profesores,
            actividades, membresías, clases y reservas).
   PARTE 2: datos ampliados para probar todas las vistas, SPs, funciones
            y triggers (más abajo, con su propio detalle).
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
INSERT INTO dbo.ACTIVIDADES (nombre_actividad, descripcion, cupo_maximo, duracion_minutos, fecha_baja) VALUES
('Yoga',       'Clase de yoga para todos los niveles',    15, 60, NULL),
('Spinning',   'Ciclismo indoor con música',              20, 45, NULL),
('Funcional',  'Entrenamiento funcional en circuito',     12, 50, NULL),
('Boxeo',      'Boxeo recreativo, grupo reducido',         3, 60, NULL),
('Pilates',    'Pilates de suelo con foco en postura',    10, 55, NULL),
('Crossfit',   NULL,                                       8, 60, GETDATE()),
('Stretching', 'Elongación y movilidad',                  25, 30, NULL);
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

-- ---------------------------------------------------------------------
-- TIPOS_MEMBRESIAS (clases_por_semana NULL = ilimitado; el último está dado de baja)
-- ---------------------------------------------------------------------
INSERT INTO dbo.TIPOS_MEMBRESIAS (nombre_tipo, descripcion, clases_por_semana, precio_lista, activo) VALUES
('Pase Libre',  'Clases ilimitadas',            NULL, 45000.00, 1),
('Pase 3x',     'Hasta 3 clases por semana',       3, 32000.00, 1),
('Pase 2x',     'Hasta 2 clases por semana',       2, 25000.00, 1),
('Pase Verano', 'Plan de temporada discontinuado', 5, 30000.00, 0);
GO

-- ---------------------------------------------------------------------
-- MEMBRESIAS (
-- 1. Socio 1: Membresía vigente y al día (Pase Libre)
-- 2. Socio 2: Membresía vigente pero con cuota atrasada / deuda (Pase 3x)
-- 3. Socio 3: Membresía vigente con precio promocional menor al de lista (Pase 2x)
-- 4. Socio 4: Membresía dada de baja / inactiva (Pase Verano discontinuado)
-- 5. Socio 5: Historial de una membresía ya vencida + su renovación actual (Pase Libre)
-- )
-- ---------------------------------------------------------------------
INSERT INTO dbo.MEMBRESIAS (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, cuota_al_dia, precio, fecha_alta, fecha_update, fecha_baja, activo) VALUES
(1, (SELECT id_tipo_membresia FROM dbo.TIPOS_MEMBRESIAS WHERE nombre_tipo = 'Pase Libre'),  '2026-11-01', '2026-12-01', 1, 45000.00, '2026-11-01 09:30:00', NULL, NULL, 1),
(2, (SELECT id_tipo_membresia FROM dbo.TIPOS_MEMBRESIAS WHERE nombre_tipo = 'Pase 3x'),     '2026-10-15', '2026-11-15', 0, 32000.00, '2026-10-15 10:15:00', '2026-11-05 14:00:00', NULL, 1),
(3, (SELECT id_tipo_membresia FROM dbo.TIPOS_MEMBRESIAS WHERE nombre_tipo = 'Pase 2x'),     '2026-11-05', '2026-12-05', 1, 22500.00, '2026-11-05 18:20:00', NULL, NULL, 1),
(4, (SELECT id_tipo_membresia FROM dbo.TIPOS_MEMBRESIAS WHERE nombre_tipo = 'Pase Verano'), '2026-01-01', '2026-03-31', 1, 30000.00, '2026-01-01 11:00:00', NULL, '2026-04-01 08:00:00', 0),
(5, (SELECT id_tipo_membresia FROM dbo.TIPOS_MEMBRESIAS WHERE nombre_tipo = 'Pase Libre'),  '2026-10-01', '2026-10-31', 1, 42000.00, '2026-10-01 12:00:00', NULL, '2026-11-01 00:01:00', 0),
(5, (SELECT id_tipo_membresia FROM dbo.TIPOS_MEMBRESIAS WHERE nombre_tipo = 'Pase Libre'),  '2026-11-01', '2026-12-01', 1, 45000.00, '2026-11-01 12:05:00', NULL, NULL, 1);
GO

-- ---------------------------------------------------------------------
-- CLASES PROGRAMADAS (
-- 1. Yoga (Especialidad: Yoga y Pilates) - Clase pasada ya dictada
-- 2. Pilates (Especialidad: Yoga y Pilates) - Clase programada a futuro
-- 3. Funcional (Especialidad: Funcional y Boxeo) - Clase próxima (para probar reservas)
-- 4. Boxeo (Especialidad: Funcional y Boxeo) - Cupo reducido de 3 personas (para probar validación de cupo lleno)
-- 5. Spinning (Especialidad: Spinning) - Clase programada a futuro
-- 6. Stretching (Profesor sin especialidad asignada / suplente) - Clase programada a futuro
-- 7. Spinning (Especialidad: Spinning) - Clase cancelada / dada de baja (fecha_baja cargada)
-- )
-- ---------------------------------------------------------------------
INSERT INTO dbo.CLASES_PROGRAMADAS (id_actividad, id_profesor, fecha_hora, fecha_alta, fecha_update, fecha_baja) VALUES
(
    (SELECT id_actividad FROM dbo.ACTIVIDADES WHERE nombre_actividad = 'Yoga'),
    (SELECT id_profesor FROM dbo.PROFESORES WHERE especialidad = 'Yoga y Pilates'),
    '2026-11-09 09:00:00', '2026-11-01 10:00:00', NULL, NULL
),
(
    (SELECT id_actividad FROM dbo.ACTIVIDADES WHERE nombre_actividad = 'Pilates'),
    (SELECT id_profesor FROM dbo.PROFESORES WHERE especialidad = 'Yoga y Pilates'),
    '2026-11-11 10:30:00', '2026-11-02 11:00:00', NULL, NULL
),
(
    (SELECT id_actividad FROM dbo.ACTIVIDADES WHERE nombre_actividad = 'Funcional'),
    (SELECT id_profesor FROM dbo.PROFESORES WHERE especialidad = 'Funcional y Boxeo'),
    '2026-11-11 18:00:00', '2026-11-02 11:15:00', '2026-11-05 16:00:00', NULL
),
(
    (SELECT id_actividad FROM dbo.ACTIVIDADES WHERE nombre_actividad = 'Boxeo'),
    (SELECT id_profesor FROM dbo.PROFESORES WHERE especialidad = 'Funcional y Boxeo'),
    '2026-11-12 19:30:00', '2026-11-03 09:00:00', NULL, NULL
),
(
    (SELECT id_actividad FROM dbo.ACTIVIDADES WHERE nombre_actividad = 'Spinning'),
    (SELECT id_profesor FROM dbo.PROFESORES WHERE especialidad = 'Spinning'),
    '2026-11-12 08:00:00', '2026-11-03 09:30:00', NULL, NULL
),
(
    (SELECT id_actividad FROM dbo.ACTIVIDADES WHERE nombre_actividad = 'Stretching'),
    (SELECT id_profesor FROM dbo.PROFESORES WHERE especialidad IS NULL),
    '2026-11-13 17:00:00', '2026-11-04 14:00:00', NULL, NULL
),
(
    (SELECT id_actividad FROM dbo.ACTIVIDADES WHERE nombre_actividad = 'Spinning'),
    (SELECT id_profesor FROM dbo.PROFESORES WHERE especialidad = 'Spinning'),
    '2026-11-14 11:00:00', '2026-11-04 14:15:00', NULL, '2026-11-08 12:30:00'
);
GO

-- ---------------------------------------------------------------------
-- RESERVAS (
-- 1. Socio 1 reservó Yoga (clase pasada del 09/11) -> Estado: Asistió
-- 2. Socio 2 reservó Yoga (clase pasada del 09/11) -> Estado: Ausente
-- 3. Socio 3 reservó Funcional (clase futura del 11/11) -> Estado: Cancelada (con fecha_baja)
-- 4, 5 y 6. Socios 1, 3 y 5 reservan Boxeo (clase futura del 12/11) -> Estado: Confirmada
-- (Esto llena exactamente los 3 lugares del cupo_maximo de Boxeo para probar límite de cupo)
-- 7. Socio 5 reservó Pilates (clase futura del 11/11) -> Estado: Confirmada
-- )
-- ---------------------------------------------------------------------
INSERT INTO dbo.RESERVAS ( id_socio,  id_clase_prog,  id_membresia,  estado_reserva,  fecha_alta,  fecha_update,  fecha_baja) VALUES
(
    1,
    (SELECT TOP 1 id_clase_prog FROM dbo.CLASES_PROGRAMADAS cp JOIN dbo.ACTIVIDADES a ON cp.id_actividad = a.id_actividad WHERE a.nombre_actividad = 'Yoga'),
    (SELECT TOP 1 id_membresia FROM dbo.MEMBRESIAS WHERE id_socio = 1 AND activo = 1),
    'Asistió', '2026-11-05 10:00:00', '2026-11-09 10:05:00', NULL
),
(
    2,
    (SELECT TOP 1 id_clase_prog FROM dbo.CLASES_PROGRAMADAS cp JOIN dbo.ACTIVIDADES a ON cp.id_actividad = a.id_actividad WHERE a.nombre_actividad = 'Yoga'),
    (SELECT TOP 1 id_membresia FROM dbo.MEMBRESIAS WHERE id_socio = 2 AND activo = 1),
    'Ausente', '2026-11-06 14:20:00', '2026-11-09 10:10:00', NULL
),
(
    3,
    (SELECT TOP 1 id_clase_prog FROM dbo.CLASES_PROGRAMADAS cp JOIN dbo.ACTIVIDADES a ON cp.id_actividad = a.id_actividad WHERE a.nombre_actividad = 'Funcional'),
    (SELECT TOP 1 id_membresia FROM dbo.MEMBRESIAS WHERE id_socio = 3 AND activo = 1),
    'Cancelada', '2026-11-07 09:00:00', '2026-11-09 18:30:00', '2026-11-09 18:30:00'
),
(
    1,
    (SELECT TOP 1 id_clase_prog FROM dbo.CLASES_PROGRAMADAS cp JOIN dbo.ACTIVIDADES a ON cp.id_actividad = a.id_actividad WHERE a.nombre_actividad = 'Boxeo'),
    (SELECT TOP 1 id_membresia FROM dbo.MEMBRESIAS WHERE id_socio = 1 AND activo = 1),
    'Confirmada', '2026-11-08 11:00:00', NULL, NULL
),
(
    3,
    (SELECT TOP 1 id_clase_prog FROM dbo.CLASES_PROGRAMADAS cp JOIN dbo.ACTIVIDADES a ON cp.id_actividad = a.id_actividad WHERE a.nombre_actividad = 'Boxeo'),
    (SELECT TOP 1 id_membresia FROM dbo.MEMBRESIAS WHERE id_socio = 3 AND activo = 1),
    'Confirmada', '2026-11-08 11:15:00', NULL, NULL
),
(
    5,
    (SELECT TOP 1 id_clase_prog FROM dbo.CLASES_PROGRAMADAS cp JOIN dbo.ACTIVIDADES a ON cp.id_actividad = a.id_actividad WHERE a.nombre_actividad = 'Boxeo'),
    (SELECT TOP 1 id_membresia FROM dbo.MEMBRESIAS WHERE id_socio = 5 AND activo = 1),
    'Confirmada', '2026-11-08 12:00:00', NULL, NULL
),
(
    5,
    (SELECT TOP 1 id_clase_prog FROM dbo.CLASES_PROGRAMADAS cp JOIN dbo.ACTIVIDADES a ON cp.id_actividad = a.id_actividad WHERE a.nombre_actividad = 'Pilates'),
    (SELECT TOP 1 id_membresia FROM dbo.MEMBRESIAS WHERE id_socio = 5 AND activo = 1),
    'Confirmada', '2026-11-09 15:40:00', NULL, NULL
);
GO

/* ---------------------------------------------------------------------
   PARTE 2: datos ampliados para probar vistas, SPs, funciones y triggers.
   no toca nada de la parte 1, solo agrega filas. las fechas son relativas
   a hoy (@hoy), así que sirve en cualquier momento.

   socios 12 a 18 nuevos, membresías 7 a 17, clases 8 a 31, reservas nuevas.
   clases 8 a 19: futuras (hoy + 7 y hoy + 8). clases 20 a 31: últimas dos semanas.


   --------------------------------------------------------------------- */

DECLARE @hoy DATETIME2 = CAST(CAST(GETDATE() AS DATE) AS DATETIME2);

-- USUARIOS y SOCIOS nuevos (socios 12 a 18)
INSERT INTO dbo.USUARIOS (id_perfil, dni, nombre, apellido, email, telefono, nombre_usuario, password_usuario, fecha_alta) VALUES
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111012', 'Brenda',   'Molina', 'brenda.molina@mail.com',   '1155550012', 'bmolina', 'hash_demo_bmolina', DATEADD(DAY, -60, @hoy)),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111013', 'Federico', 'Luna',   'federico.luna@mail.com',   '1155550013', 'fluna',   'hash_demo_fluna',   DATEADD(DAY, -45, @hoy)),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111014', 'Agustina', 'Paz',    'agustina.paz@mail.com',    NULL,         'apaz',    'hash_demo_apaz',    DATEADD(DAY, -50, @hoy)),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111015', 'Gonzalo',  'Ríos',   'gonzalo.rios@mail.com',    '1155550015', 'grios',   'hash_demo_grios',   DATEADD(DAY, -90, @hoy)),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111016', 'Rocío',    'Acuña',  'rocio.acuna@mail.com',     '1155550016', 'racuna',  'hash_demo_racuna',  DATEADD(DAY, -40, @hoy)),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111017', 'Emanuel',  'Sosa',   'emanuel.sosa@mail.com',    '1155550017', 'esosa',   'hash_demo_esosa',   DATEADD(DAY, -35, @hoy)),
((SELECT id_perfil FROM dbo.PERFILES WHERE nombre_perfil = 'Socio'), '40111018', 'Martina',  'Gil',    'martina.gil@mail.com',     '1155550018', 'mgil',    'hash_demo_mgil',    DATEADD(DAY, -35, @hoy));

INSERT INTO dbo.SOCIOS (id_usuario, certificado_medico_vigente) VALUES
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111012'), 1),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111013'), 1),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111014'), 1),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111015'), 1),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111016'), 1),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111017'), 1),
((SELECT id_usuario FROM dbo.USUARIOS WHERE dni = '40111018'), 1);

-- MEMBRESIAS nuevas (ids 7 a 17)
INSERT INTO dbo.MEMBRESIAS (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin, cuota_al_dia, precio) VALUES
(6,  1, DATEADD(DAY, -30, @hoy), DATEADD(DAY, 60, @hoy), 1, 45000.00),   -- id 7:  vigente
(8,  1, DATEADD(DAY, -30, @hoy), DATEADD(DAY, 60, @hoy), 1, 45000.00),   -- id 8:  vigente
(9,  2, DATEADD(DAY, -30, @hoy), DATEADD(DAY, 60, @hoy), 1, 32000.00),   -- id 9:  vigente (el socio tiene el certificado vencido)
(11, 3, DATEADD(DAY, -30, @hoy), DATEADD(DAY, 60, @hoy), 1, 22500.00),   -- id 10: vigente, precio promocional
(12, 3, DATEADD(DAY, -30, @hoy), DATEADD(DAY, 60, @hoy), 1, 25000.00),   -- id 11: vigente
(13, 2, DATEADD(DAY, 3, @hoy),   DATEADD(DAY, 33, @hoy), 1, 32000.00),   -- id 12: todavía no empezó
(14, 2, DATEADD(DAY, -20, @hoy), DATEADD(DAY, 3, @hoy),  1, 32000.00),   -- id 13: vence antes de las clases de la semana que viene
(15, 1, DATEADD(DAY, -60, @hoy), DATEADD(DAY, -5, @hoy), 1, 45000.00),   -- id 14: vencida pero todavía marcada como activa
(16, 1, DATEADD(DAY, -30, @hoy), DATEADD(DAY, 60, @hoy), 1, 45000.00),   -- id 15: vigente
(17, 1, DATEADD(DAY, -30, @hoy), DATEADD(DAY, 60, @hoy), 1, 48000.00),   -- id 16: vigente, precio cobrado mayor al de lista
(18, 1, DATEADD(DAY, -30, @hoy), DATEADD(DAY, 60, @hoy), 1, 45000.00);   -- id 17: vigente

-- CLASES_PROGRAMADAS nuevas
INSERT INTO dbo.CLASES_PROGRAMADAS (id_actividad, id_profesor, fecha_hora, fecha_baja) VALUES

(1, 1, DATEADD(HOUR, 10, DATEADD(DAY, 7, @hoy)), NULL),                         -- id 8:  Yoga 10:00
(5, 1, DATEADD(HOUR, 12, DATEADD(DAY, 7, @hoy)), NULL),                         -- id 9:  Pilates 12:00
(3, 2, DATEADD(HOUR, 18, DATEADD(DAY, 7, @hoy)), NULL),                         -- id 10: Funcional 18:00 (hasta las 18:50)
(4, 2, DATEADD(MINUTE, 19 * 60 + 30, DATEADD(DAY, 7, @hoy)), NULL),             -- id 11: Boxeo 19:30 (cupo 3)
(2, 3, DATEADD(MINUTE, 18 * 60 + 30, DATEADD(DAY, 7, @hoy)), NULL),             -- id 12: Spinning 18:30 (se pisa con la 10)
(7, 5, DATEADD(HOUR, 8, DATEADD(DAY, 7, @hoy)), NULL),                          -- id 13: Stretching 08:00
(1, 1, DATEADD(MINUTE, 18 * 60 + 50, DATEADD(DAY, 7, @hoy)), NULL),             -- id 14: Yoga 18:50 (empieza cuando termina la 10)

(1, 1, DATEADD(HOUR, 10, DATEADD(DAY, 8, @hoy)), NULL),                         -- id 15: Yoga 10:00
(2, 3, DATEADD(HOUR, 7, DATEADD(DAY, 8, @hoy)), NULL),                          -- id 16: Spinning 07:00
(3, 2, DATEADD(HOUR, 19, DATEADD(DAY, 8, @hoy)), NULL),                         -- id 17: Funcional 19:00
(5, 1, DATEADD(HOUR, 17, DATEADD(DAY, 8, @hoy)), @hoy),                         -- id 18: Pilates 17:00, clase dada de baja
(6, 2, DATEADD(HOUR, 20, DATEADD(DAY, 8, @hoy)), NULL),                         -- id 19: Crossfit 20:00, actividad dada de baja

(1, 1, DATEADD(HOUR, 10, DATEADD(DAY, -2, @hoy)), NULL),                        -- id 20: Yoga
(5, 1, DATEADD(HOUR, 12, DATEADD(DAY, -2, @hoy)), NULL),                        -- id 21: Pilates
(3, 2, DATEADD(HOUR, 18, DATEADD(DAY, -3, @hoy)), NULL),                        -- id 22: Funcional
(4, 2, DATEADD(MINUTE, 19 * 60 + 30, DATEADD(DAY, -3, @hoy)), NULL),            -- id 23: Boxeo (100% de ocupación)
(2, 3, DATEADD(HOUR, 8, DATEADD(DAY, -4, @hoy)), NULL),                         -- id 24: Spinning
(2, 3, DATEADD(HOUR, 11, DATEADD(DAY, -5, @hoy)), DATEADD(DAY, -6, @hoy)),      -- id 25: Spinning cancelada
(7, 5, DATEADD(HOUR, 17, DATEADD(DAY, -6, @hoy)), NULL),                        -- id 26: Stretching
(1, 1, DATEADD(HOUR, 10, DATEADD(DAY, -9, @hoy)), NULL),                        -- id 27: Yoga
(3, 2, DATEADD(HOUR, 18, DATEADD(DAY, -9, @hoy)), NULL),                        -- id 28: Funcional
(5, 1, DATEADD(HOUR, 12, DATEADD(DAY, -10, @hoy)), NULL),                       -- id 29: Pilates (sin reservas)
(2, 3, DATEADD(HOUR, 8, DATEADD(DAY, -11, @hoy)), NULL),                        -- id 30: Spinning
(7, 5, DATEADD(HOUR, 17, DATEADD(DAY, -12, @hoy)), DATEADD(DAY, -13, @hoy));    -- id 31: Stretching cancelada

-- RESERVAS nuevas (socio, clase, membresía, estado, fecha_baja)
INSERT INTO dbo.RESERVAS (id_socio, id_clase_prog, id_membresia, estado_reserva, fecha_baja) VALUES
-- clases futuras
(12, 8,  11, 'Confirmada', NULL),     -- Brenda ya tiene 2 clases el día A (límite del Pase 2x)
(12, 9,  11, 'Confirmada', NULL),
(16, 10, 15, 'Confirmada', NULL),
(6,  11, 7,  'Confirmada', NULL),     -- Boxeo completo: socios 6, 16 y 17
(16, 11, 15, 'Confirmada', NULL),
(17, 11, 16, 'Confirmada', NULL),
(17, 12, 16, 'Confirmada', NULL),
(8,  13, 8,  'Confirmada', NULL),
(6,  15, 7,  'Confirmada', NULL),     -- el socio 6 ya reservó esta clase (reserva repetida)
(16, 15, 15, 'Confirmada', NULL),
(17, 16, 16, 'Confirmada', NULL),
(18, 16, 17, 'Confirmada', NULL),
(8,  17, 8,  'Cancelada',  @hoy),     -- el socio 8 canceló esta reserva (se puede reactivar)
(16, 17, 15, 'Confirmada', NULL),
(17, 17, 16, 'Confirmada', NULL),
(18, 17, 17, 'Confirmada', NULL),
-- clases pasadas
(1,  20, 1,  'Asistió',    NULL),
(3,  20, 3,  'Asistió',    NULL),
(6,  20, 7,  'Ausente',    NULL),
(8,  20, 8,  'Cancelada',  @hoy),
(1,  21, 1,  'Asistió',    NULL),
(11, 21, 10, 'Asistió',    NULL),
(5,  21, 6,  'Ausente',    NULL),
(1,  22, 1,  'Asistió',    NULL),
(6,  22, 7,  'Asistió',    NULL),
(8,  22, 8,  'Asistió',    NULL),
(16, 22, 15, 'Ausente',    NULL),
(17, 22, 16, 'Asistió',    NULL),
(1,  23, 1,  'Asistió',    NULL),
(6,  23, 7,  'Asistió',    NULL),
(16, 23, 15, 'Asistió',    NULL),
(3,  24, 3,  'Asistió',    NULL),
(8,  24, 8,  'Confirmada', NULL),     
(3,  25, 3,  'Cancelada',  @hoy),
(11, 25, 10, 'Cancelada',  @hoy),
(11, 26, 10, 'Asistió',    NULL),
(1,  27, 1,  'Asistió',    NULL),
(3,  27, 3,  'Asistió',    NULL),
(6,  28, 7,  'Asistió',    NULL),
(1,  30, 1,  'Asistió',    NULL),
(6,  30, 7,  'Asistió',    NULL),
(8,  30, 8,  'Asistió',    NULL);
GO

