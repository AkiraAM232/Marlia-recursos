-- ============================================================
-- Nail Salon Management System
-- 02_tables.sql — Creación de tablas
--
-- Patrón de identidad:
--   Id   INT IDENTITY   → uso interno (FK, joins, rendimiento)
--   Uuid UNIQUEIDENTIFIER → expuesto al front-end (nunca el Id entero)
-- ============================================================

USE NailSalonDB;
GO

-- ─────────────────────────────────────────────
-- SCHEMA: seguridad
-- ─────────────────────────────────────────────

CREATE TABLE seguridad.Roles (
    Id              INT              NOT NULL IDENTITY(1,1),
    Uuid            UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    Nombre          NVARCHAR(50)     NOT NULL,
    Descripcion     NVARCHAR(200)    NULL,
    Activo          BIT              NOT NULL DEFAULT 1,
    FechaCreacion   DATETIME2        NOT NULL DEFAULT GETDATE(),

    CONSTRAINT PK_Roles      PRIMARY KEY (Id),
    CONSTRAINT UQ_Roles_Uuid  UNIQUE (Uuid),
    CONSTRAINT UQ_Roles_Nombre UNIQUE (Nombre)
);
GO

CREATE TABLE seguridad.Usuarios (
    Id              INT              NOT NULL IDENTITY(1,1),
    Uuid            UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    Email           NVARCHAR(100)    NOT NULL,
    PasswordHash    NVARCHAR(500)    NOT NULL,
    RolId           INT              NOT NULL,
    RefreshToken    NVARCHAR(500)    NULL,
    TokenExpiracion DATETIME2        NULL,
    Activo          BIT              NOT NULL DEFAULT 1,
    FechaCreacion   DATETIME2        NOT NULL DEFAULT GETDATE(),
    UltimoAcceso    DATETIME2        NULL,

    CONSTRAINT PK_Usuarios       PRIMARY KEY (Id),
    CONSTRAINT UQ_Usuarios_Uuid   UNIQUE (Uuid),
    CONSTRAINT UQ_Usuarios_Email  UNIQUE (Email),
    CONSTRAINT FK_Usuarios_Rol    FOREIGN KEY (RolId) REFERENCES seguridad.Roles(Id)
);
GO

-- ─────────────────────────────────────────────
-- SCHEMA: gestion
-- ─────────────────────────────────────────────

CREATE TABLE gestion.Clientes (
    Id                  INT              NOT NULL IDENTITY(1,1),
    Uuid                UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    Nombre              NVARCHAR(100)    NOT NULL,
    Telefono            NVARCHAR(20)     NULL,
    Correo              NVARCHAR(100)    NULL,
    FechaNacimiento     DATE             NULL,
    Notas               NVARCHAR(500)    NULL,
    Activo              BIT              NOT NULL DEFAULT 1,
    FechaCreacion       DATETIME2        NOT NULL DEFAULT GETDATE(),
    FechaModificacion   DATETIME2        NULL,
    UsuarioCreacionId   INT              NULL,   -- FK interna (INT)

    CONSTRAINT PK_Clientes        PRIMARY KEY (Id),
    CONSTRAINT UQ_Clientes_Uuid   UNIQUE (Uuid),
    CONSTRAINT FK_Clientes_Usuario FOREIGN KEY (UsuarioCreacionId) REFERENCES seguridad.Usuarios(Id)
);
GO

CREATE TABLE gestion.Empleados (
    Id                  INT              NOT NULL IDENTITY(1,1),
    Uuid                UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    Nombre              NVARCHAR(100)    NOT NULL,
    Telefono            NVARCHAR(20)     NULL,
    Correo              NVARCHAR(100)    NULL,
    Especialidad        NVARCHAR(100)    NULL,
    Activo              BIT              NOT NULL DEFAULT 1,
    FechaCreacion       DATETIME2        NOT NULL DEFAULT GETDATE(),
    FechaModificacion   DATETIME2        NULL,
    UsuarioId           INT              NULL,   -- vínculo con cuenta de acceso (FK interna)

    CONSTRAINT PK_Empleados         PRIMARY KEY (Id),
    CONSTRAINT UQ_Empleados_Uuid    UNIQUE (Uuid),
    CONSTRAINT UQ_Empleados_Correo  UNIQUE (Correo),
    CONSTRAINT FK_Empleados_Usuario FOREIGN KEY (UsuarioId) REFERENCES seguridad.Usuarios(Id)
);
GO

-- ─────────────────────────────────────────────
-- SCHEMA: catalogo
-- ─────────────────────────────────────────────

CREATE TABLE catalogo.Servicios (
    Id                  INT              NOT NULL IDENTITY(1,1),
    Uuid                UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    Nombre              NVARCHAR(100)    NOT NULL,
    Descripcion         NVARCHAR(500)    NULL,
    Precio              DECIMAL(10, 2)   NOT NULL,
    DuracionMinutos     INT              NOT NULL DEFAULT 30,
    Activo              BIT              NOT NULL DEFAULT 1,
    FechaCreacion       DATETIME2        NOT NULL DEFAULT GETDATE(),
    FechaModificacion   DATETIME2        NULL,

    CONSTRAINT PK_Servicios      PRIMARY KEY (Id),
    CONSTRAINT UQ_Servicios_Uuid UNIQUE (Uuid)
);
GO

-- ─────────────────────────────────────────────
-- SCHEMA: gestion — Citas
-- ─────────────────────────────────────────────

CREATE TABLE gestion.Citas (
    Id                  INT              NOT NULL IDENTITY(1,1),
    Uuid                UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    ClienteId           INT              NOT NULL,   -- FK interna
    EmpleadoId          INT              NOT NULL,   -- FK interna
    ServicioId          INT              NOT NULL,   -- FK interna
    Fecha               DATE             NOT NULL,
    Hora                TIME             NOT NULL,
    Estado              NVARCHAR(20)     NOT NULL DEFAULT 'Programada',
    Notas               NVARCHAR(500)    NULL,
    FechaCreacion       DATETIME2        NOT NULL DEFAULT GETDATE(),
    FechaModificacion   DATETIME2        NULL,
    UsuarioCreacionId   INT              NULL,       -- FK interna

    CONSTRAINT PK_Citas           PRIMARY KEY (Id),
    CONSTRAINT UQ_Citas_Uuid      UNIQUE (Uuid),
    CONSTRAINT FK_Citas_Cliente   FOREIGN KEY (ClienteId)       REFERENCES gestion.Clientes(Id),
    CONSTRAINT FK_Citas_Empleado  FOREIGN KEY (EmpleadoId)      REFERENCES gestion.Empleados(Id),
    CONSTRAINT FK_Citas_Servicio  FOREIGN KEY (ServicioId)      REFERENCES catalogo.Servicios(Id),
    CONSTRAINT FK_Citas_Usuario   FOREIGN KEY (UsuarioCreacionId) REFERENCES seguridad.Usuarios(Id),
    CONSTRAINT CK_Citas_Estado    CHECK (Estado IN ('Programada', 'Completada', 'Cancelada'))
);
GO

-- ─────────────────────────────────────────────
-- SCHEMA: log
-- ─────────────────────────────────────────────

CREATE TABLE log.Errores (
    Id              INT             NOT NULL IDENTITY(1,1),
    Uuid            UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    Mensaje         NVARCHAR(MAX)   NOT NULL,
    StackTrace      NVARCHAR(MAX)   NULL,
    Contexto        NVARCHAR(MAX)   NULL,   -- JSON con el request que originó el error
    UsuarioId       INT             NULL,   -- FK interna
    FechaRegistro   DATETIME2       NOT NULL DEFAULT GETDATE(),

    CONSTRAINT PK_Errores     PRIMARY KEY (Id),
    CONSTRAINT UQ_Errores_Uuid UNIQUE (Uuid),
    CONSTRAINT FK_Errores_Usuario FOREIGN KEY (UsuarioId) REFERENCES seguridad.Usuarios(Id)
);
GO

CREATE TABLE log.Auditoria (
    Id          INT              NOT NULL IDENTITY(1,1),
    Uuid        UNIQUEIDENTIFIER NOT NULL DEFAULT NEWSEQUENTIALID(),
    Tabla       NVARCHAR(100)    NOT NULL,
    Accion      NVARCHAR(10)     NOT NULL,   -- INSERT | UPDATE | DELETE
    RegistroId  INT              NOT NULL,   -- Id interno del registro afectado
    RegistroUuid UNIQUEIDENTIFIER NULL,      -- Uuid del registro afectado
    Anterior    NVARCHAR(MAX)    NULL,
    Nuevo       NVARCHAR(MAX)    NULL,
    UsuarioId   INT              NULL,       -- FK interna
    Fecha       DATETIME2        NOT NULL DEFAULT GETDATE(),

    CONSTRAINT PK_Auditoria      PRIMARY KEY (Id),
    CONSTRAINT UQ_Auditoria_Uuid UNIQUE (Uuid),
    CONSTRAINT FK_Auditoria_Usuario FOREIGN KEY (UsuarioId) REFERENCES seguridad.Usuarios(Id)
);
GO
