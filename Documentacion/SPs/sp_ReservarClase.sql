
/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   sp_ReservarClase

   problema: reservar una clase no es solo insertar una fila. hay que
   revisar que el socio pueda entrar (membresía, cuota, certificado), que la
   clase todavía se pueda tomar y que se respeten las reglas del plan.

   solución: el procedimiento revisa todo en orden y frena con un mensaje en
   el primer problema que encuentra. si está todo bien, guarda la reserva
   como "Confirmada" con el id de la membresía que la habilitó.

   membresía vigente = activa, con la cuota al día y que cubre la fecha de la
   clase (fecha_inicio <= fecha de la clase <= fecha_fin).

   recibe: @id_socio y @id_clase_prog
   usa: fn_ReservasSuperpuestas (que no se pisen las clases)
        fn_ReservasSemana (para el límite semanal)
   las funciones se crean en sus propios archivos, hay que crearlas antes
   los errores se devuelven con THROW (pestaña Mensajes)

   ---------------------------------------------------------------------
   ajustes tras la devolucion del profesor (reentrega)

   1. transaccion y bloqueo: antes el procedimiento controlaba el cupo y
      despues guardaba la reserva, sin transaccion. si dos socios reservaban
      el ultimo lugar al mismo tiempo, los dos pasaban el control y se
      superaba el cupo. ahora todo va dentro de BEGIN TRANSACTION ... COMMIT
      y la clase y el conteo de reservas se leen con UPDLOCK, HOLDLOCK: el
      segundo socio espera a que termine el primero y recien ahi cuenta los
      lugares.

   2. manejo de errores: el CATCH terminaba en PRINT ERROR_MESSAGE(), que una
      aplicacion no recibe como error. ahora los errores se lanzan con THROW
      y el CATCH hace ROLLBACK si hay una transaccion abierta y vuelve a
      lanzar el error con THROW.

   3. membresia vigente a la fecha de la clase: antes se tomaba la membresia
      mas reciente y se comparaba con la fecha de hoy, asi que un socio que
      renovaba por adelantado no podia reservar hasta que empezara la nueva.
      ahora se elige la membresia activa que cubre la fecha de la clase (por
      eso la clase se lee antes que la membresia). va de la mano con
      trg_Membresias_Insert, que ya no apaga la membresia vigente si la nueva
      empieza despues.
   ===================================================================== */

USE GIMNASIO_DB;
GO

CREATE PROCEDURE dbo.sp_ReservarClase
    @id_socio       INT,
    @id_clase_prog  INT
AS
BEGIN
    DECLARE @existe_socio   INT;
    DECLARE @usuario_activo BIT;
    DECLARE @certificado    BIT;
    DECLARE @id_membresia   INT;
    DECLARE @cuota_al_dia   BIT;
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
        BEGIN TRANSACTION;

        -- 1. busco al socio y veo si esta activo
        SELECT @existe_socio   = s.id_socio,
               @usuario_activo = u.activo,
               @certificado    = s.certificado_medico_vigente
        FROM dbo.SOCIOS s
        INNER JOIN dbo.USUARIOS u ON u.id_usuario = s.id_usuario
        WHERE s.id_socio = @id_socio;

        IF @existe_socio IS NULL
        BEGIN
            THROW 50001, 'El socio indicado no existe.', 1;
        END

        IF @usuario_activo = 0
        BEGIN
            THROW 50002, 'El socio está dado de baja.', 1;
        END

        -- 2. datos de la clase: que exista, no este de baja y sea futura
        --    la bloqueo hasta el commit, asi las reservas de esta clase van de a una
        SELECT @fecha_clase    = cp.fecha_hora,
               @baja_clase     = cp.fecha_baja,
               @baja_actividad = a.fecha_baja,
               @cupo_maximo    = a.cupo_maximo
        FROM dbo.CLASES_PROGRAMADAS cp WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.ACTIVIDADES a ON a.id_actividad = cp.id_actividad
        WHERE cp.id_clase_prog = @id_clase_prog;

        IF @fecha_clase IS NULL
        BEGIN
            THROW 50003, 'La clase indicada no existe.', 1;
        END

        IF @baja_clase IS NOT NULL OR @baja_actividad IS NOT NULL
        BEGIN
            THROW 50004, 'La clase está dada de baja.', 1;
        END

        IF @fecha_clase <= GETDATE()
        BEGIN
            THROW 50005, 'La clase ya comenzó o ya pasó.', 1;
        END

        -- 3. su membresia activa que cubre la fecha de la clase y cuantas clases por semana deja
        SELECT TOP 1
               @id_membresia   = m.id_membresia,
               @cuota_al_dia   = m.cuota_al_dia,
               @limite_semanal = t.clases_por_semana
        FROM dbo.MEMBRESIAS m
        INNER JOIN dbo.TIPOS_MEMBRESIAS t ON t.id_tipo_membresia = m.id_tipo_membresia
        WHERE m.id_socio = @id_socio
          AND m.activo = 1
          AND CAST(@fecha_clase AS DATE) BETWEEN m.fecha_inicio AND m.fecha_fin
        ORDER BY m.fecha_inicio DESC;

        IF @id_membresia IS NULL
        BEGIN
            THROW 50006, 'El socio no tiene una membresía vigente para la fecha de la clase.', 1;
        END

        IF @cuota_al_dia = 0
        BEGIN
            THROW 50007, 'El socio tiene la cuota atrasada.', 1;
        END

        -- 4. certificado medico
        IF @certificado = 0
        BEGIN
            THROW 50008, 'El socio tiene el certificado médico vencido.', 1;
        END

        -- 5. si ya la reservo no se repite (si la habia cancelado, la reactivo al final)
        SELECT @id_reserva_ant = id_reserva,
               @estado_ant     = estado_reserva
        FROM dbo.RESERVAS
        WHERE id_socio = @id_socio
          AND id_clase_prog = @id_clase_prog;

        IF @id_reserva_ant IS NOT NULL AND @estado_ant != 'Cancelada'
        BEGIN
            THROW 50009, 'El socio ya tiene una reserva para esta clase.', 1;
        END

        -- 6. que no se pise con otra clase que ya reservo
        IF dbo.fn_ReservasSuperpuestas(@id_socio, @id_clase_prog) > 0
        BEGIN
            THROW 50010, 'La clase se superpone con otra reserva del socio.', 1;
        END

        -- 7. limite de clases por semana del plan
        IF @limite_semanal IS NOT NULL
           AND dbo.fn_ReservasSemana(@id_socio, @fecha_clase) >= @limite_semanal
        BEGIN
            THROW 50011, 'El socio alcanzó el límite de clases por semana de su plan.', 1;
        END

        -- 8. que quede lugar (UPDLOCK, HOLDLOCK: nadie mas reserva esta clase hasta el commit)
        SELECT @ocupados = COUNT(*)
        FROM dbo.RESERVAS WITH (UPDLOCK, HOLDLOCK)
        WHERE id_clase_prog = @id_clase_prog
          AND estado_reserva IN ('Confirmada', 'Asistió');

        IF @ocupados >= @cupo_maximo
        BEGIN
            THROW 50012, 'La clase está completa, no hay cupo disponible.', 1;
        END

        -- paso todo, guardo la reserva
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

        COMMIT TRANSACTION;

        SELECT 'Reserva confirmada' AS mensaje,
               @id_reserva          AS id_reserva,
               @id_socio            AS id_socio,
               @id_clase_prog       AS id_clase_prog,
               @id_membresia        AS id_membresia;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO
