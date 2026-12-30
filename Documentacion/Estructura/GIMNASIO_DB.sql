CREATE DATABASE GIMNASIO_DB;
GO

USE GIMNASIO_DB;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- TABLA PERFILES (Destinada a la administración de permisos y tipos de perfiles de usuarios en general)
CREATE TABLE dbo.PERFILES (
    id_perfil       INT IDENTITY(1,1)   NOT NULL,
    nombre_perfil   VARCHAR(30)         NOT NULL,
    descripcion     VARCHAR(255)        NULL,
    permisos        VARCHAR(255)        NOT NULL,
    activo          BIT                 NOT NULL        DEFAULT 1, -- 1 = Activo, 0 = Inactivo
    
    CONSTRAINT PK_PERFILES              PRIMARY KEY (id_perfil)
);
GO

-- TABLA USUARIOS 
CREATE TABLE dbo.USUARIOS (
    id_usuario          INT IDENTITY(1,1)   NOT NULL,
    id_perfil           INT                 NOT NULL,
    dni                 VARCHAR(15)         NOT NULL,
    nombre              VARCHAR(50)         NOT NULL,
    apellido            VARCHAR(50)         NOT NULL,
    email               VARCHAR(100)        NOT NULL,
    telefono            VARCHAR(20)         NULL,
    nombre_usuario      VARCHAR(20)         NOT NULL,       -- usuario de login
    password_usuario    VARCHAR(255)        NOT NULL,       -- se guarda el hash, nunca la clave
    fecha_alta          DATETIME2           NOT NULL        DEFAULT GETDATE(),
    fecha_update        DATETIME2           NULL,
    fecha_baja          DATETIME2           NULL,
    activo              BIT                 NOT NULL        DEFAULT 1, -- 1 = Activo, 0 = Inactivo

    CONSTRAINT PK_USUARIOS              PRIMARY KEY (id_usuario),
    CONSTRAINT UQ_USUARIOS_DNI          UNIQUE (dni),
    CONSTRAINT UQ_USUARIOS_EMAIL        UNIQUE (email),
    CONSTRAINT UQ_USUARIOS_NOMBRE       UNIQUE (nombre_usuario),
    CONSTRAINT FK_USUARIOS_PERFILES     FOREIGN KEY (id_perfil)     REFERENCES dbo.PERFILES(id_perfil)
);
GO

-- TABLA SOCIOS (Socio que se registra)
CREATE TABLE dbo.SOCIOS (
    id_socio                    INT IDENTITY(1,1)   NOT NULL,
    id_usuario                  INT                 NOT NULL,
    certificado_medico_vigente  BIT                 NOT NULL        DEFAULT 1, -- 1 = Vigente, 0 = Vencido
    
    CONSTRAINT PK_SOCIOS            PRIMARY KEY (id_socio),
    CONSTRAINT UQ_SOCIOS_USUARIOS   UNIQUE (id_usuario),       
    CONSTRAINT FK_SOCIOS_USUARIOS   FOREIGN KEY (id_usuario)    REFERENCES dbo.USUARIOS(id_usuario)
);
GO

-- TABLA PROFESORES (Personas que dictan las clases)
CREATE TABLE dbo.PROFESORES (
    id_profesor     INT IDENTITY(1,1)   NOT NULL,
    id_usuario      INT                 NOT NULL,
    especialidad    VARCHAR(100)        NULL,
    sueldo          DECIMAL(10,2)       NOT NULL,       -- sueldo mensual
    fecha_ingreso   DATE                NOT NULL,

    CONSTRAINT PK_PROFESORES            PRIMARY KEY (id_profesor),
    CONSTRAINT UQ_PROFESORES_USUARIO    UNIQUE (id_usuario),        -- una cuenta por persona
    CONSTRAINT FK_PROFESORES_USUARIOS   FOREIGN KEY (id_usuario)    REFERENCES dbo.USUARIOS(id_usuario),
    CONSTRAINT CK_PROFESORES_SUELDO     CHECK (sueldo >= 0)
);
GO

-- TABLA ACTIVIDADES (Catálogo de actividades, su cupo máximo y su duración)
CREATE TABLE dbo.ACTIVIDADES (
    id_actividad        INT IDENTITY(1,1)   NOT NULL,
    nombre_actividad    VARCHAR(50)         NOT NULL,
    descripcion         VARCHAR(255)        NULL,
    cupo_maximo         INT                 NOT NULL,
    duracion_minutos    INT                 NOT NULL,
    fecha_alta          DATETIME2           NOT NULL        DEFAULT GETDATE(),
    fecha_update        DATETIME2           NULL,
    fecha_baja          DATETIME2           NULL,

    CONSTRAINT PK_ACTIVIDADES               PRIMARY KEY (id_actividad),
    CONSTRAINT UQ_ACTIVIDADES_NOMBRE        UNIQUE (nombre_actividad),
    CONSTRAINT CK_ACTIVIDADES_CUPO          CHECK (cupo_maximo > 0),
    CONSTRAINT CK_ACTIVIDADES_DURACION      CHECK (duracion_minutos > 0)
);
GO

-- TABLA PERSONAL (Empleados que no son profesores)
CREATE TABLE dbo.PERSONAL (
    id_personal     INT IDENTITY(1,1)   NOT NULL,
    id_usuario      INT                 NOT NULL,
    sueldo          DECIMAL(10,2)       NOT NULL,       -- sueldo mensual
    fecha_ingreso   DATE                NOT NULL,

    CONSTRAINT PK_PERSONAL              PRIMARY KEY (id_personal),
    CONSTRAINT UQ_PERSONAL_USUARIO      UNIQUE (id_usuario),        -- una cuenta por persona
    CONSTRAINT FK_PERSONAL_USUARIOS     FOREIGN KEY (id_usuario)    REFERENCES dbo.USUARIOS(id_usuario),
    CONSTRAINT CK_PERSONAL_SUELDO       CHECK (sueldo >= 0)
);
GO

-- TABLA TIPOS_MEMBRESIAS (tipos de pase: Pase Libre, Pase 3x, etc.)
CREATE TABLE dbo.TIPOS_MEMBRESIAS (
    id_tipo_membresia   INT IDENTITY(1,1)   NOT NULL,
    nombre_tipo         VARCHAR(50)         NOT NULL,
    descripcion         VARCHAR(255)        NULL,
    clases_por_semana   INT                 NULL,           
    precio_lista        DECIMAL(10,2)       NOT NULL,
    activo              BIT                 NOT NULL        DEFAULT 1,

    CONSTRAINT PK_TIPOS_MEMBRESIAS          PRIMARY KEY (id_tipo_membresia),
    CONSTRAINT UQ_TIPOS_MEMBRESIAS_NOMBRE   UNIQUE (nombre_tipo),
    CONSTRAINT CK_TIPOS_MEMBRESIAS_CLASES   CHECK (clases_por_semana IS NULL OR clases_por_semana > 0),
    CONSTRAINT CK_TIPOS_MEMBRESIAS_PRECIO   CHECK (precio_lista >= 0)
);
GO

-- TABLA MEMBRESIAS (ADQUIRIDAS POR UN SOCIO)
CREATE TABLE dbo.MEMBRESIAS (
    id_membresia        INT IDENTITY(1,1)   NOT NULL,
    id_socio            INT                 NOT NULL,
    id_tipo_membresia   INT                 NOT NULL,
    fecha_inicio        DATE                NOT NULL,
    fecha_fin           DATE                NOT NULL,
    cuota_al_dia        BIT                 NOT NULL        DEFAULT 1,
    precio              DECIMAL(10,2)       NOT NULL,
    fecha_alta          DATETIME2           NOT NULL        DEFAULT GETDATE(),
    fecha_update        DATETIME2           NULL,
    fecha_baja          DATETIME2           NULL,
    activo              BIT                 NOT NULL        DEFAULT 1,

    CONSTRAINT PK_MEMBRESIAS                PRIMARY KEY (id_membresia),
    CONSTRAINT FK_MEMBRESIAS_SOCIOS         FOREIGN KEY (id_socio)              REFERENCES dbo.SOCIOS(id_socio),
    CONSTRAINT FK_MEMBRESIAS_TIPOS          FOREIGN KEY (id_tipo_membresia)     REFERENCES dbo.TIPOS_MEMBRESIAS(id_tipo_membresia),
    CONSTRAINT CK_MEMBRESIAS_FECHAS         CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT CK_MEMBRESIAS_PRECIO         CHECK (precio >= 0)
);
GO

-- TABLA CLASES PROGRAMADAS
CREATE TABLE dbo.CLASES_PROGRAMADAS (
    id_clase_prog       INT IDENTITY(1,1)   NOT NULL,
    id_actividad        INT                 NOT NULL,
    id_profesor         INT                 NOT NULL,
    fecha_hora          DATETIME2           NOT NULL,
    fecha_alta          DATETIME2           NOT NULL        DEFAULT GETDATE(),
    fecha_update        DATETIME2           NULL,
    fecha_baja          DATETIME2           NULL,

    CONSTRAINT PK_CLASES_PROGRAMADAS    PRIMARY KEY (id_clase_prog),
    CONSTRAINT FK_ACTIVIDADES           FOREIGN KEY (id_actividad)      REFERENCES dbo.ACTIVIDADES(id_actividad),
    CONSTRAINT FK_PROFESORES            FOREIGN KEY (id_profesor)       REFERENCES dbo.PROFESORES(id_profesor)
);   
GO

-- TABLA RESERVAS (Reserva de clases que realizan los socios)
CREATE TABLE dbo.RESERVAS (
    id_reserva          INT IDENTITY(1,1)   NOT NULL,
    id_socio            INT                 NOT NULL,
    id_clase_prog       INT                 NOT NULL,
    id_membresia        INT                 NOT NULL,
    estado_reserva      VARCHAR(20)         NOT NULL        DEFAULT 'Confirmada',
    fecha_alta          DATETIME2           NOT NULL        DEFAULT GETDATE(),
    fecha_update        DATETIME2           NULL,
    fecha_baja          DATETIME2           NULL,

    CONSTRAINT PK_RESERVAS              PRIMARY KEY (id_reserva),
    CONSTRAINT FK_SOCIOS                FOREIGN KEY (id_socio)          REFERENCES dbo.SOCIOS(id_socio),
    CONSTRAINT FK_CLASES_PROGRAMADAS    FOREIGN KEY (id_clase_prog)     REFERENCES dbo.CLASES_PROGRAMADAS(id_clase_prog),
    CONSTRAINT FK_MEMBRESIAS            FOREIGN KEY (id_membresia)      REFERENCES dbo.MEMBRESIAS(id_membresia),
    CONSTRAINT CK_RESERVAS_ESTADO       CHECK (estado_reserva IN ('Confirmada', 'Cancelada', 'Asistió', 'Ausente')),
    CONSTRAINT UQ_RESERVAS_SOCIO_CLASE  UNIQUE (id_socio, id_clase_prog)
);
GO 

-- TABLA AUDITORIA RESERVAS (Registro de cambios realizados en las reservas)
CREATE TABLE dbo.AUDITORIA_RESERVAS (
    id_auditoria    INT IDENTITY(1,1) PRIMARY KEY,
    id_reserva      INT NOT NULL,
    estado_anterior VARCHAR(20) NOT NULL,
    estado_nuevo    VARCHAR(20) NOT NULL,
    usuario_db      VARCHAR(100) NOT NULL DEFAULT SUSER_SNAME(),
    fecha_cambio    DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_AuditoriaReservas_Reservas FOREIGN KEY (id_reserva)
        REFERENCES dbo.RESERVAS(id_reserva)
);
GO