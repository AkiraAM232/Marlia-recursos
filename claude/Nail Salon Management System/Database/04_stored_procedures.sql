-- ============================================================
-- Nail Salon Management System
-- 04_stored_procedures.sql — Procedimientos almacenados
--
-- Regla: los resultados exponen Uuid (nunca Id entero).
--        Los parámetros de entrada aceptan Uuid cuando vienen
--        del front-end y resuelven el Id interno en el SP.
-- ============================================================

USE NailSalonDB;
GO

-- ─────────────────────────────────────────────────────────────
-- SP: Reporte de citas por rango de fecha
-- ─────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE gestion.sp_Citas_ReportePorFecha
    @FechaInicio    DATE,
    @FechaFin       DATE,
    @Estado         NVARCHAR(20) = NULL   -- NULL = todos los estados
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        c.Uuid                  AS CitaUuid,
        c.Fecha,
        c.Hora,
        c.Estado,
        cl.Uuid                 AS ClienteUuid,
        cl.Nombre               AS Cliente,
        cl.Telefono             AS TelefonoCliente,
        e.Uuid                  AS EmpleadoUuid,
        e.Nombre                AS Empleado,
        s.Uuid                  AS ServicioUuid,
        s.Nombre                AS Servicio,
        s.Precio,
        s.DuracionMinutos,
        c.Notas,
        c.FechaCreacion
    FROM gestion.Citas c
        INNER JOIN gestion.Clientes   cl ON cl.Id = c.ClienteId
        INNER JOIN gestion.Empleados   e ON  e.Id = c.EmpleadoId
        INNER JOIN catalogo.Servicios  s ON  s.Id = c.ServicioId
    WHERE c.Fecha BETWEEN @FechaInicio AND @FechaFin
      AND (@Estado IS NULL OR c.Estado = @Estado)
    ORDER BY c.Fecha, c.Hora;
END;
GO

-- ─────────────────────────────────────────────────────────────
-- SP: Citas del día por empleado
-- ─────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE gestion.sp_Citas_AgendaDia
    @Fecha          DATE,
    @EmpleadoUuid   UNIQUEIDENTIFIER = NULL   -- NULL = todos los empleados
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        c.Uuid              AS CitaUuid,
        c.Hora,
        c.Estado,
        cl.Uuid             AS ClienteUuid,
        cl.Nombre           AS Cliente,
        cl.Telefono         AS TelefonoCliente,
        e.Uuid              AS EmpleadoUuid,
        e.Nombre            AS Empleado,
        s.Uuid              AS ServicioUuid,
        s.Nombre            AS Servicio,
        s.DuracionMinutos,
        c.Notas
    FROM gestion.Citas c
        INNER JOIN gestion.Clientes   cl ON cl.Id = c.ClienteId
        INNER JOIN gestion.Empleados   e ON  e.Id = c.EmpleadoId
        INNER JOIN catalogo.Servicios  s ON  s.Id = c.ServicioId
    WHERE c.Fecha = @Fecha
      AND (@EmpleadoUuid IS NULL OR e.Uuid = @EmpleadoUuid)
      AND c.Estado = 'Programada'
    ORDER BY c.Hora;
END;
GO

-- ─────────────────────────────────────────────────────────────
-- SP: Reporte de ingresos por período
-- ─────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE gestion.sp_Reporte_Ingresos
    @FechaInicio DATE,
    @FechaFin    DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        s.Uuid                          AS ServicioUuid,
        s.Nombre                        AS Servicio,
        COUNT(c.Id)                     AS TotalCitas,
        SUM(s.Precio)                   AS IngresoTotal,
        AVG(s.Precio)                   AS PrecioPromedio
    FROM gestion.Citas c
        INNER JOIN catalogo.Servicios s ON s.Id = c.ServicioId
    WHERE c.Fecha BETWEEN @FechaInicio AND @FechaFin
      AND c.Estado = 'Completada'
    GROUP BY s.Uuid, s.Nombre
    ORDER BY IngresoTotal DESC;
END;
GO

-- ─────────────────────────────────────────────────────────────
-- SP: Clientes con citas próximas (para notificaciones)
-- ─────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE gestion.sp_Notificaciones_CitasProximas
    @HorasAnticipacion INT = 24
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FechaLimite DATETIME2 = DATEADD(HOUR, @HorasAnticipacion, GETDATE());

    SELECT
        c.Uuid              AS CitaUuid,
        cl.Uuid             AS ClienteUuid,
        cl.Nombre           AS Cliente,
        cl.Correo,
        cl.Telefono,
        c.Fecha,
        c.Hora,
        s.Uuid              AS ServicioUuid,
        s.Nombre            AS Servicio,
        e.Uuid              AS EmpleadoUuid,
        e.Nombre            AS Empleado
    FROM gestion.Citas c
        INNER JOIN gestion.Clientes   cl ON cl.Id = c.ClienteId
        INNER JOIN catalogo.Servicios  s ON  s.Id = c.ServicioId
        INNER JOIN gestion.Empleados   e ON  e.Id = c.EmpleadoId
    WHERE c.Estado = 'Programada'
      AND CAST(CAST(c.Fecha AS NVARCHAR) + ' ' + CAST(c.Hora AS NVARCHAR) AS DATETIME2)
          BETWEEN GETDATE() AND @FechaLimite
    ORDER BY c.Fecha, c.Hora;
END;
GO

-- ─────────────────────────────────────────────────────────────
-- SP: Registro de errores (usado por ErrorManager en .NET)
-- Devuelve el Uuid del error registrado
-- ─────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE log.sp_Errores_Insertar
    @Mensaje        NVARCHAR(MAX),
    @StackTrace     NVARCHAR(MAX)    = NULL,
    @Contexto       NVARCHAR(MAX)    = NULL,
    @UsuarioUuid    UNIQUEIDENTIFIER = NULL,
    @ErrorUuid      UNIQUEIDENTIFIER OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    -- Resuelve el Id interno a partir del Uuid del usuario
    DECLARE @UsuarioId INT = NULL;
    IF @UsuarioUuid IS NOT NULL
        SELECT @UsuarioId = Id FROM seguridad.Usuarios WHERE Uuid = @UsuarioUuid;

    INSERT INTO log.Errores (Mensaje, StackTrace, Contexto, UsuarioId)
    VALUES (@Mensaje, @StackTrace, @Contexto, @UsuarioId);

    -- Devuelve el Uuid generado automáticamente
    SELECT @ErrorUuid = Uuid FROM log.Errores WHERE Id = SCOPE_IDENTITY();
END;
GO

-- ─────────────────────────────────────────────────────────────
-- SP: Obtener cliente por Uuid (ejemplo de resolución Uuid → Id)
-- ─────────────────────────────────────────────────────────────
CREATE OR ALTER PROCEDURE gestion.sp_Clientes_ObtenerPorUuid
    @Uuid UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        c.Uuid,
        c.Nombre,
        c.Telefono,
        c.Correo,
        c.FechaNacimiento,
        c.Notas,
        c.Activo,
        c.FechaCreacion,
        c.FechaModificacion
    FROM gestion.Clientes c
    WHERE c.Uuid = @Uuid
      AND c.Activo = 1;
END;
GO
