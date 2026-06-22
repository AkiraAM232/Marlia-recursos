-- ============================================================
-- Nail Salon Management System
-- 00_create_database.sql — Crear base de datos
-- Ejecutar primero con permisos de SA / sysadmin
-- ============================================================

USE master;
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'NailSalonDB')
BEGIN
    CREATE DATABASE NailSalonDB
        COLLATE Modern_Spanish_CI_AI;  -- insensible a mayúsculas y acentos
END;
GO

USE NailSalonDB;
GO
