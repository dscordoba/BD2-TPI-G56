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