/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   sp_RegistrarSocio

   problema: registrar un nuevo socio no requiere solo insertar una fila. se necesita crear su usuario con el tipo de perfil "Socio" y si eligio un determinado
   plan, su primera membresia. 

   solucion: el procedimiento chequea todo antes de modificar las tablas y se detiene con un mensaje en el primer problema que encuentra.
   si el flujo de la transaccion es el correcto, crea el usuario, el socio y el tipo de  membresia. si falla en algun punto, se deshace todo.

  
   recibe: @dni, @nombre, @apellido, @email, @telefono, @nombre_usuario,
           @password_usuario e @id_tipo_membresia (opcional, si es NULL no se crea membresia)
   devuelve: id_usuario, id_socio e id_membresia creados (la membresia
             queda en NULL si no se indico tipo)
   los errores se muestran en la pestaña Mensajes (PRINT en el CATCH)
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE PROCEDURE dbo.sp_RegistrarSocio
    @dni                VARCHAR(15),
    @nombre             VARCHAR(50),
    @apellido           VARCHAR(50),
    @email              VARCHAR(100),
    @telefono           VARCHAR(20)  = NULL,
    @nombre_usuario     VARCHAR(20),
    @password_usuario   VARCHAR(255),
    @id_tipo_membresia  INT          = NULL
    @certificado_medico_vigente BIT  = 0  
AS
BEGIN
   
    DECLARE @hoy            DATE = CAST(GETDATE() AS DATE);
    DECLARE @id_perfil      INT;
    DECLARE @perfil_activo  BIT;
    DECLARE @tipo_activo    BIT;
    DECLARE @precio_lista   DECIMAL(10,2);
    DECLARE @id_usuario     INT;
    DECLARE @id_socio       INT;
    DECLARE @id_membresia   INT = NULL;

     BEGIN TRY
        -- 1. que el perfil "Socio" exista y este activo
        SELECT @id_perfil     = id_perfil,
               @perfil_activo = activo
        FROM dbo.PERFILES
        WHERE nombre_perfil = 'Socio';

        IF @id_perfil IS NULL
        BEGIN
            RAISERROR('No existe el perfil ', 16, 1);
        END

        IF @perfil_activo = 0
        BEGIN
            RAISERROR('El perfil esta dado de baja.', 16, 1);
        END

        -- 2. que no se repitan DNI, email ni usuario
        IF EXISTS (SELECT 1 FROM dbo.USUARIOS WHERE dni = @dni)
        BEGIN
            RAISERROR('Ya existe un usuario con ese DNI.', 16, 1);
        END

        IF EXISTS (SELECT 1 FROM dbo.USUARIOS WHERE email = @email)
        BEGIN
            RAISERROR('Ya existe un usuario con ese email.', 16, 1);
        END

        IF EXISTS (SELECT 1 FROM dbo.USUARIOS WHERE nombre_usuario = @nombre_usuario)
        BEGIN
            RAISERROR('El nombre de usuario ya esta en uso.', 16, 1);
        END

        -- 3. si se indico un tipo de membresia: que exista y este activo
        IF @id_tipo_membresia IS NOT NULL
        BEGIN
            SELECT @precio_lista = precio_lista,
                   @tipo_activo  = activo
            FROM dbo.TIPOS_MEMBRESIAS
            WHERE id_tipo_membresia = @id_tipo_membresia;

            IF @precio_lista IS NULL
            BEGIN
                RAISERROR('No existe el tipo de membresia', 16, 1);
            END

            IF @tipo_activo = 0
            BEGIN
                RAISERROR('El tipo de membresia esta dado de baja.', 16, 1);
            END
        END

        -- paso todo, guardo todo junto o deshacer
        BEGIN TRANSACTION;

            INSERT INTO dbo.USUARIOS (id_perfil, dni, nombre, apellido, email, telefono,
                                      nombre_usuario, password_usuario)
            VALUES (@id_perfil, @dni, @nombre, @apellido, @email, @telefono,
                    @nombre_usuario, @password_usuario);

            SET @id_usuario = SCOPE_IDENTITY();

            INSERT INTO dbo.SOCIOS (id_usuario, certificado_medico_vigente)
            VALUES (@id_usuario , @certificado_medico_vigente);

            SET @id_socio = SCOPE_IDENTITY();

            IF @id_tipo_membresia IS NOT NULL
            BEGIN
                INSERT INTO dbo.MEMBRESIAS (id_socio, id_tipo_membresia, fecha_inicio, fecha_fin,
                                            cuota_al_dia, precio)
                VALUES (@id_socio, @id_tipo_membresia, @hoy, DATEADD(DAY, 30, @hoy),
                        1, @precio_lista);

                SET @id_membresia = SCOPE_IDENTITY();
            END

        COMMIT TRANSACTION;

        SELECT 'Socio registrado' AS mensaje,
               @id_usuario        AS id_usuario,
               @id_socio          AS id_socio,
               @id_membresia      AS id_membresia;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT ERROR_MESSAGE();
    END CATCH
END;
GO
/* testing

EXEC dbo.sp_RegistrarSocio
     @dni = '30111224', @nombre = 'Luis', @apellido = 'Diaz',
     @email = 'luis@mail.com', @nombre_usuario = 'ldiaz',
     @password_usuario = 'hash_demo', @id_tipo_membresia = 2;


SELECT * FROM dbo.USUARIOS 
*/