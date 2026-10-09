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
    activo          BIT                 NOT NULL        DEFAULT 1, -- 1 = Activo, 0 = Inactivo
    
    CONSTRAINT PK_PERFILES              PRIMARY KEY (id_perfil)
);
GO

-- TABLA SOCIOS (Datos principales del socio que se registra)
CREATE TABLE dbo.SOCIOS (
    id_socio    INT IDENTITY(1,1)   NOT NULL,
    dni         VARCHAR(15)         NOT NULL,
    nombre      VARCHAR(50)         NOT NULL,
    apellido    VARCHAR(50)         NOT NULL,
    email       VARCHAR(100)        NOT NULL,
    telefono    VARCHAR(20)         NULL,
    id_perfil   INT                 NOT NULL,
    activo      BIT                 NOT NULL        DEFAULT 1, 
    
    CONSTRAINT PK_SOCIOS            PRIMARY KEY (id_socio),
    CONSTRAINT UQ_SOCIOS_DNI        UNIQUE (dni),
    CONSTRAINT UQ_SOCIOS_EMAIL      UNIQUE (email),
    CONSTRAINT FK_SOCIOS_PERFILES   FOREIGN KEY (id_perfil)         REFERENCES dbo.PERFILES(id_perfil)
);
GO

-- TABLA PROFESORES (Personas que dictan las clases)
CREATE TABLE dbo.PROFESORES (
    id_profesor     INT IDENTITY(1,1)   NOT NULL,
    dni             VARCHAR(15)         NOT NULL,
    nombre          VARCHAR(50)         NOT NULL,
    apellido        VARCHAR(50)         NOT NULL,
    especialidad    VARCHAR(100)        NULL,

    CONSTRAINT PK_PROFESORES            PRIMARY KEY (id_profesor),
    CONSTRAINT UQ_PROFESORES_DNI        UNIQUE (dni)
);
GO

-- TABLA ACTIVIDADES (Catálogo de actividades y su cupo máximo)
CREATE TABLE dbo.ACTIVIDADES (
    id_actividad        INT IDENTITY(1,1)   NOT NULL,
    nombre_actividad    VARCHAR(50)         NOT NULL,
    descripcion         VARCHAR(MAX)        NULL,
    cupo_maximo         INT                 NOT NULL,

    CONSTRAINT PK_ACTIVIDADES               PRIMARY KEY (id_actividad),
    CONSTRAINT UQ_ACTIVIDADES_NOMBRE        UNIQUE (nombre_actividad),
    CONSTRAINT CK_ACTIVIDADES_CUPO          CHECK (cupo_maximo > 0)
);
GO
CREATE TABLE dbo.PERSONAL (
    id_personal INT IDENTITY(1,1)   NOT NULL,
    dni         VARCHAR(15)         NOT NULL,
    nombre      VARCHAR(50)         NOT NULL,
    apellido    VARCHAR(50)         NOT NULL,
    email       VARCHAR(100)        NOT NULL,
    id_perfil   INT                 NOT NULL,
    activo      BIT                 NOT NULL        DEFAULT 1,

    CONSTRAINT PK_PERSONAL              PRIMARY KEY (id_personal),
    CONSTRAINT UQ_PERSONAL_DNI          UNIQUE (dni),
    CONSTRAINT UQ_PERSONAL_EMAIL        UNIQUE (email),
    CONSTRAINT FK_PERSONAL_PERFILES     FOREIGN KEY (id_perfil)    REFERENCES dbo.PERFILES(id_perfil)
);
GO