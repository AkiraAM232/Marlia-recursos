-- ============================================================
-- Nail Salon Management System
-- 03_indexes.sql — Índices para optimización de consultas
-- ============================================================

USE NailSalonDB;
GO

-- ─── seguridad.Usuarios ───────────────────────────────────
CREATE NONCLUSTERED INDEX IX_Usuarios_Email
    ON seguridad.Usuarios(Email)
    WHERE Activo = 1;
GO

CREATE NONCLUSTERED INDEX IX_Usuarios_RolId
    ON seguridad.Usuarios(RolId);
GO

-- Búsqueda por Uuid (front-end → resolución interna)
CREATE NONCLUSTERED INDEX IX_Usuarios_Uuid
    ON seguridad.Usuarios(Uuid);
GO

-- ─── seguridad.Roles ──────────────────────────────────────
CREATE NONCLUSTERED INDEX IX_Roles_Uuid
    ON seguridad.Roles(Uuid);
GO

-- ─── gestion.Clientes ─────────────────────────────────────
CREATE NONCLUSTERED INDEX IX_Clientes_Uuid
    ON gestion.Clientes(Uuid);
GO

CREATE NONCLUSTERED INDEX IX_Clientes_Nombre
    ON gestion.Clientes(Nombre)
    WHERE Activo = 1;
GO

CREATE NONCLUSTERED INDEX IX_Clientes_Correo
    ON gestion.Clientes(Correo)
    WHERE Activo = 1;
GO

-- ─── gestion.Empleados ────────────────────────────────────
CREATE NONCLUSTERED INDEX IX_Empleados_Uuid
    ON gestion.Empleados(Uuid);
GO

CREATE NONCLUSTERED INDEX IX_Empleados_Nombre
    ON gestion.Empleados(Nombre)
    WHERE Activo = 1;
GO

-- ─── catalogo.Servicios ───────────────────────────────────
CREATE NONCLUSTERED INDEX IX_Servicios_Uuid
    ON catalogo.Servicios(Uuid);
GO

-- ─── gestion.Citas ────────────────────────────────────────
-- Búsqueda por Uuid desde el front-end
CREATE NONCLUSTERED INDEX IX_Citas_Uuid
    ON gestion.Citas(Uuid);
GO

-- Búsqueda por fecha (agenda del día / semana)
CREATE NONCLUSTERED INDEX IX_Citas_Fecha
    ON gestion.Citas(Fecha)
    INCLUDE (ClienteId, EmpleadoId, ServicioId, Hora, Estado);
GO

-- Citas por cliente
CREATE NONCLUSTERED INDEX IX_Citas_ClienteId
    ON gestion.Citas(ClienteId)
    INCLUDE (Fecha, Hora, Estado);
GO

-- Citas por empleado
CREATE NONCLUSTERED INDEX IX_Citas_EmpleadoId
    ON gestion.Citas(EmpleadoId)
    INCLUDE (Fecha, Hora, Estado);
GO

-- Filtro por estado
CREATE NONCLUSTERED INDEX IX_Citas_Estado
    ON gestion.Citas(Estado)
    INCLUDE (Fecha, ClienteId, EmpleadoId);
GO

-- ─── log.Errores ──────────────────────────────────────────
CREATE NONCLUSTERED INDEX IX_Errores_Fecha
    ON log.Errores(FechaRegistro DESC);
GO
