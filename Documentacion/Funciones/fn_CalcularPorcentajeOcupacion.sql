/* =====================================================================
   TPI Base de Datos II - UTN FRGP - Equipo #56
   fn_CalcularPorcentajeOcupacion

   Problema: calcular el porcentaje de ocupación de clases o profesores
   requiere repetir la misma formula y controlar que el cupo total no
   sea cero para evitar errores de ejecución.

   Solución: función escalar que recibe la cantidad de asistentes y el
   cupo total, evita la división por cero con NULLIF y devuelve el
   porcentaje redondeado a dos decimales.

   Recibe: @asistentes (INT), @cupo_total (INT)

   Devuelve: DECIMAL(5,2) con el porcentaje de ocupación
   ===================================================================== */
   
USE GIMNASIO_DB;
GO

CREATE FUNCTION dbo.fn_CalcularPorcentajeOcupacion (
    @asistentes INT,
    @cupo_total INT
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @porcentaje DECIMAL(5,2);

    SET @porcentaje = CAST(
        ISNULL((CAST(@asistentes AS DECIMAL(10,2)) / NULLIF(@cupo_total, 0)) * 100, 0)
    AS DECIMAL(5,2));

    RETURN @porcentaje;
END;
GO

/* DEMO */
-- Cálculo normal (ej. 15 asistentes sobre 20 lugares = 75.00%)
SELECT dbo.fn_CalcularPorcentajeOcupacion(15, 20) AS ocupacion_normal;

-- Control de división por cero (cupo 0 devuelve 0.00 sin dar error)
SELECT dbo.fn_CalcularPorcentajeOcupacion(0, 0) AS ocupacion_sin_cupo;