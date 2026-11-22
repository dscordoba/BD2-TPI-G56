/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   sp_ReservarClase

   problema: reservar una clase no es solo insertar una fila. hay que
   revisar que el socio pueda entrar (membresía, cuota, certificado), que la
   clase todavía se pueda tomar y que se respeten las reglas del plan.

   solución: el procedimiento revisa todo en orden y frena con un mensaje en
   el primer problema que encuentra. si está todo bien, guarda la reserva
   como "Confirmada" con el id de la membresía que la habilitó.

   membresía vigente = activa, con la cuota al día y hoy entre fecha_inicio
   y fecha_fin.

   recibe: @id_socio y @id_clase_prog
   usa: fn_ReservasSuperpuestas (que no se pisen las clases)
        fn_ReservasSemana (para el límite semanal)
   las funciones se crean en sus propios archivos, hay que crearlas antes
   los errores se muestran en la pestaña Mensajes (PRINT en el CATCH)
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE PROCEDURE dbo.sp_ReservarClase
    @id_socio       INT,
    @id_clase_prog  INT
AS
BEGIN
    DECLARE @hoy            DATE = CAST(GETDATE() AS DATE);
    DECLARE @existe_socio   INT;
    DECLARE @usuario_activo BIT;
    DECLARE @certificado    BIT;
    DECLARE @id_membresia   INT;
    DECLARE @cuota_al_dia   BIT;
    DECLARE @fecha_inicio   DATE;
    DECLARE @fecha_fin      DATE;
    DECLARE @limite_semanal INT;           
    DECLARE @fecha_clase    DATETIME2;
    DECLARE @cupo_maximo    INT;
    DECLARE @baja_clase     DATETIME2;
    DECLARE @baja_actividad DATETIME2;
    DECLARE @id_reserva_ant INT;
    DECLARE @estado_ant     VARCHAR(20);
    DECLARE @ocupados       INT;
    DECLARE @id_reserva     INT;

    BEGIN TRY
        -- 1. busco al socio y veo si está activo
        SELECT @existe_socio = s.id_socio,
               @usuario_activo = u.activo,
               @certificado = s.certificado_medico_vigente
        FROM dbo.SOCIOS s
        INNER JOIN dbo.USUARIOS u ON u.id_usuario = s.id_usuario
        WHERE s.id_socio = @id_socio;

        IF @existe_socio IS NULL
        BEGIN
            RAISERROR('El socio indicado no existe.', 16, 1);
        END

        IF @usuario_activo = 0
        BEGIN
            RAISERROR('El socio está dado de baja.', 16, 1);
        END

        -- 2. su membresía activa y cuántas clases por semana le deja el plan
        SELECT TOP 1
               @id_membresia   = m.id_membresia,
               @cuota_al_dia   = m.cuota_al_dia,
               @fecha_inicio   = m.fecha_inicio,
               @fecha_fin      = m.fecha_fin,
               @limite_semanal = t.clases_por_semana
        FROM dbo.MEMBRESIAS m
        INNER JOIN dbo.TIPOS_MEMBRESIAS t ON t.id_tipo_membresia = m.id_tipo_membresia
        WHERE m.id_socio = @id_socio
          AND m.activo = 1
        ORDER BY m.fecha_inicio DESC;

        IF @id_membresia IS NULL
        BEGIN
            RAISERROR('El socio no tiene una membresía activa.', 16, 1);
        END

        IF @cuota_al_dia = 0
        BEGIN
            RAISERROR('El socio tiene la cuota atrasada.', 16, 1);
        END

        IF @hoy < @fecha_inicio OR @hoy > @fecha_fin
        BEGIN
            RAISERROR('La membresía del socio está vencida o todavía no comenzó.', 16, 1);
        END

        -- 3. certificado médico
        IF @certificado = 0
        BEGIN
            RAISERROR('El socio tiene el certificado médico vencido.', 16, 1);
        END

        -- 4. datos de la clase: que exista, no esté de baja y sea futura
        SELECT @fecha_clase    = cp.fecha_hora,
               @baja_clase     = cp.fecha_baja,
               @baja_actividad = a.fecha_baja,
               @cupo_maximo    = a.cupo_maximo
        FROM dbo.CLASES_PROGRAMADAS cp
        INNER JOIN dbo.ACTIVIDADES a ON a.id_actividad = cp.id_actividad
        WHERE cp.id_clase_prog = @id_clase_prog;

        IF @fecha_clase IS NULL
        BEGIN
            RAISERROR('La clase indicada no existe.', 16, 1);
        END

        IF @baja_clase IS NOT NULL OR @baja_actividad IS NOT NULL
        BEGIN
            RAISERROR('La clase está dada de baja.', 16, 1);
        END

        IF @fecha_clase <= GETDATE()
        BEGIN
            RAISERROR('La clase ya comenzó o ya pasó.', 16, 1);
        END

        IF CAST(@fecha_clase AS DATE) > @fecha_fin
        BEGIN
            RAISERROR('La membresía del socio vence antes de la fecha de la clase.', 16, 1);
        END

        -- 5. si ya la reservó no se repite (si la había cancelado, la reactivo al final)
        SELECT @id_reserva_ant = id_reserva,
               @estado_ant     = estado_reserva
        FROM dbo.RESERVAS
        WHERE id_socio = @id_socio
          AND id_clase_prog = @id_clase_prog;

        IF @id_reserva_ant IS NOT NULL AND @estado_ant != 'Cancelada'
        BEGIN
            RAISERROR('El socio ya tiene una reserva para esta clase.', 16, 1);
        END

        -- 6. que no se pise con otra clase que ya reservó
        IF dbo.fn_ReservasSuperpuestas(@id_socio, @id_clase_prog) > 0
        BEGIN
            RAISERROR('La clase se superpone con otra reserva del socio.', 16, 1);
        END

        -- 7. límite de clases por semana del plan
        IF @limite_semanal IS NOT NULL
           AND dbo.fn_ReservasSemana(@id_socio, @fecha_clase) >= @limite_semanal
        BEGIN
            RAISERROR('El socio alcanzó el límite de clases por semana de su plan.', 16, 1);
        END

        -- 8. que quede lugar
        SELECT @ocupados = COUNT(*)
        FROM dbo.RESERVAS
        WHERE id_clase_prog = @id_clase_prog
          AND estado_reserva IN ('Confirmada', 'Asistió');

        IF @ocupados >= @cupo_maximo
        BEGIN
            RAISERROR('La clase está completa, no hay cupo disponible.', 16, 1);
        END

        -- pasó todo, guardo la reserva
        IF @id_reserva_ant IS NULL
        BEGIN
            INSERT INTO dbo.RESERVAS (id_socio, id_clase_prog, id_membresia, estado_reserva)
            VALUES (@id_socio, @id_clase_prog, @id_membresia, 'Confirmada');

            SET @id_reserva = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE dbo.RESERVAS
            SET estado_reserva = 'Confirmada',
                id_membresia   = @id_membresia,
                fecha_baja     = NULL,
                fecha_update   = GETDATE()
            WHERE id_reserva = @id_reserva_ant;

            SET @id_reserva = @id_reserva_ant;
        END

        SELECT 'Reserva confirmada' AS mensaje,
               @id_reserva          AS id_reserva,
               @id_socio            AS id_socio,
               @id_clase_prog       AS id_clase_prog,
               @id_membresia        AS id_membresia;
    END TRY
    BEGIN CATCH
        PRINT ERROR_MESSAGE();
    END CATCH
END;
GO