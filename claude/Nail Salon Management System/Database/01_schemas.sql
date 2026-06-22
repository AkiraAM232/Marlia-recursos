-- ============================================================
-- Nail Salon Management System
-- 01_schemas.sql — Creación de schemas
-- ============================================================

USE NailSalonDB;
GO

CREATE SCHEMA seguridad;  -- Usuarios, Roles, Permisos
GO

CREATE SCHEMA catalogo;   -- Servicios
GO

CREATE SCHEMA gestion;    -- Clientes, Empleados, Citas
GO

CREATE SCHEMA log;        -- Errores, Auditoría
GO
