-- ============================================================
-- Nail Salon Management System
-- 05_seed.sql — Datos semilla (desarrollo / pruebas)
-- Los Uuid se generan automáticamente por DEFAULT NEWSEQUENTIALID()
-- ============================================================

USE NailSalonDB;
GO

-- ─── Roles ────────────────────────────────────────────────
INSERT INTO seguridad.Roles (Nombre, Descripcion) VALUES
    ('Administrador', 'Acceso total al sistema'),
    ('Empleado',      'Gestión de citas y clientes asignados'),
    ('Recepcionista', 'Gestión de citas y clientes');
GO

-- ─── Usuario administrador por defecto ────────────────────
-- Password: Admin123! (bcrypt hash de ejemplo — reemplazar en producción)
INSERT INTO seguridad.Usuarios (Email, PasswordHash, RolId) VALUES
    ('admin@nailsalon.com',
     '$2a$11$exampleHashReplaceMeInProductionXXXXXXXXXXXXXXXXXXXXXX',
     1);
GO

-- ─── Servicios ────────────────────────────────────────────
INSERT INTO catalogo.Servicios (Nombre, Descripcion, Precio, DuracionMinutos) VALUES
    ('Manicure Básico',     'Limpieza, corte y esmaltado de uñas.',              250.00, 45),
    ('Manicure Permanente', 'Esmaltado gel de larga duración.',                  350.00, 60),
    ('Pedicure Básico',     'Limpieza, corte y esmaltado de uñas de los pies.', 300.00, 60),
    ('Uñas Acrílicas',      'Extensión de uñas con acrílico.',                  600.00, 90),
    ('Uñas de Gel',         'Extensión de uñas con gel.',                       550.00, 90),
    ('Nail Art',            'Diseño artístico personalizado.',                   150.00, 30),
    ('Retiro de Acrílico',  'Retiro seguro de uñas acrílicas.',                 200.00, 45),
    ('Spa de Pies',         'Exfoliación, masaje y esmaltado.',                 450.00, 75);
GO

-- ─── Empleados ────────────────────────────────────────────
INSERT INTO gestion.Empleados (Nombre, Telefono, Correo, Especialidad) VALUES
    ('María López',    '555-0101', 'maria@nailsalon.com',  'Uñas Acrílicas y Gel'),
    ('Ana González',   '555-0102', 'ana@nailsalon.com',    'Nail Art'),
    ('Laura Martínez', '555-0103', 'laura@nailsalon.com',  'Manicure y Pedicure');
GO

-- ─── Clientes de ejemplo ──────────────────────────────────
INSERT INTO gestion.Clientes (Nombre, Telefono, Correo) VALUES
    ('Sofía Ramírez',   '555-1001', 'sofia@email.com'),
    ('Valentina Cruz',  '555-1002', 'valentina@email.com'),
    ('Isabella Torres', '555-1003', 'isabella@email.com');
GO

-- ─── Citas de ejemplo ─────────────────────────────────────
INSERT INTO gestion.Citas (ClienteId, EmpleadoId, ServicioId, Fecha, Hora, Estado) VALUES
    (1, 1, 4, CAST(GETDATE() AS DATE),                '10:00', 'Programada'),
    (2, 2, 6, CAST(GETDATE() AS DATE),                '11:30', 'Programada'),
    (3, 3, 2, CAST(DATEADD(DAY,1,GETDATE()) AS DATE), '09:00', 'Programada');
GO

-- ─── Verificación ─────────────────────────────────────────
-- Confirmar que los Uuid se generaron correctamente
SELECT 'Roles'    AS Tabla, Id, Uuid, Nombre FROM seguridad.Roles
UNION ALL
SELECT 'Usuarios' AS Tabla, Id, Uuid, Email  FROM seguridad.Usuarios
UNION ALL
SELECT 'Servicios', Id, Uuid, Nombre         FROM catalogo.Servicios
UNION ALL
SELECT 'Empleados', Id, Uuid, Nombre         FROM gestion.Empleados
UNION ALL
SELECT 'Clientes',  Id, Uuid, Nombre         FROM gestion.Clientes;
GO
