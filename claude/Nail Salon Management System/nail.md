# Nail Salon Management System

## Stack

| Capa | Tecnología |
|------|-----------|
| Front-end | Angular + Angular Material |
| Back-end | .NET Core 10 |
| Base de datos | SQL Server |
| Auth | JWT |
| ORM | Entity Framework Core |
| Mapeo | Mapster |
| Contenedores | Docker |

---

## Módulos

1. **Clientes** — CRUD: nombre, teléfono, correo
2. **Citas** — programar / editar / cancelar (fecha, hora, servicio)
3. **Servicios** — CRUD: nombre, descripción, precio
4. **Empleados** — CRUD: nombre, teléfono, correo
5. **Reportes** — clientes, citas, servicios, empleados
6. **Auth & Roles** — JWT · roles: administrador, empleado

---

## Arquitectura Back-end (.NET Core 10)

### Capas

```
NailSalon.API            ← Endpoints únicamente, sin lógica de negocio
NailSalon.Services       ← Lógica de negocio, validaciones, mapeo (Mapster)
NailSalon.Infrastructure ← EF Core, repositorios, Unit of Work, logging
NailSalon.Domain         ← Entidades, interfaces, principios DDD/SOLID
```

### Capa 1 — API
- Solo expone endpoints REST
- Sin lógica de negocio
- Recibe y devuelve DTOs

```csharp
[HttpPost("crear")]
public async Task<ActionResult> Crear([FromBody] ClienteRequestDTO request)
{
    var response = await _clienteService.Crear(request);
    return StatusCode(response.StatusCode, response);
}
```

### Capa 2 — Services
- Lógica de negocio y validaciones
- Mapeo entidad ↔ DTO con **Mapster**
- Manejo de errores centralizado con `ResultSet<T>`

```csharp
public async Task<ResultSet<ClienteResponseDTO>> Crear(ClienteRequestDTO request)
{
    ResultSet<ClienteResponseDTO> resultSet = new();
    Response<ClienteResponseDTO> response = new();
    try
    {
        // validación
        if (string.IsNullOrEmpty(request.Nombre))
            throw new ArgumentException("El nombre es requerido.");

        var entidad = request.Adapt<Cliente>();
        var result = await _clienteRepository.Crear(entidad);

        resultSet = result.Data != null
            ? response.OkData(result.Data.Adapt<ClienteResponseDTO>())
            : response.OkNoData("No se pudo crear el cliente.");
    }
    catch (ArgumentException aex) { resultSet = response.OkNoData(aex.Message); }
    catch (Exception ex)
    {
        resultSet.ErrorMessage = ex.Message;
        resultSet.StatusCode = 500;
        int idError = await _errorManager.LogAsync(ex, request);
        resultSet.Message = $"Error interno. Contacte soporte. Ref: {idError}";
    }
    return resultSet;
}
```

### Capa 3 — Infrastructure
- **EF Core** para acceso a datos (reemplaza Dapper)
- Patrón **Repository** por entidad
- Patrón **Unit of Work** para transacciones
- Logging de errores

```csharp
public async Task<ResultSet<Cliente>> Crear(Cliente cliente)
{
    ResultSet<Cliente> resultSet = new();
    Response<Cliente> response = new();
    try
    {
        await _context.Clientes.AddAsync(cliente);
        await _context.SaveChangesAsync();
        resultSet = response.OkData(cliente);
    }
    catch { throw; }
    return resultSet;
}
```

### Capa 4 — Domain
- Entidades: `Cliente`, `Cita`, `Servicio`, `Empleado`, `Usuario`, `Rol`
- Interfaces de repositorios (`IClienteRepository`, etc.)
- Principios **SOLID** + **DDD**
- Validaciones de negocio en las entidades

---

## Base de Datos (SQL Server)

- **Esquemas**: `seguridad`, `gestion`, `catalogo`, `log`
- **Stored procedures** para operaciones complejas y reportes
- **Índices** filtrados en columnas de búsqueda frecuente
- **Relaciones** con integridad referencial (FK)
- **Migraciones** con EF Core (`dotnet ef migrations add`)

### Patrón de identidad

Todas las tablas tienen **dos columnas de identificación**:

| Columna | Tipo | Uso |
|---------|------|-----|
| `Id` | `INT IDENTITY` | Clave primaria interna, FK entre tablas, joins |
| `Uuid` | `UNIQUEIDENTIFIER DEFAULT NEWSEQUENTIALID()` | Expuesto al front-end, nunca el `Id` entero |

> **Regla:** el front-end solo conoce `Uuid`. Las FK internas siempre usan `Id INT` para mayor rendimiento. `NEWSEQUENTIALID()` evita fragmentación de índices frente a `NEWID()`.

### Entidades principales

```
seguridad.Roles     (Id, Uuid, Nombre, Descripcion, Activo)
seguridad.Usuarios  (Id, Uuid, Email, PasswordHash, RolId, RefreshToken, Activo)
gestion.Clientes    (Id, Uuid, Nombre, Telefono, Correo, FechaNacimiento, Activo)
gestion.Empleados   (Id, Uuid, Nombre, Telefono, Correo, Especialidad, UsuarioId, Activo)
catalogo.Servicios  (Id, Uuid, Nombre, Descripcion, Precio, DuracionMinutos, Activo)
gestion.Citas       (Id, Uuid, ClienteId, EmpleadoId, ServicioId, Fecha, Hora, Estado)
log.Errores         (Id, Uuid, Mensaje, StackTrace, Contexto, UsuarioId)
log.Auditoria       (Id, Uuid, Tabla, Accion, RegistroId, RegistroUuid, Anterior, Nuevo)
```

---

## Funcionalidades Transversales

| Feature | Implementación |
|---------|---------------|
| Auth | JWT + Refresh Tokens |
| Roles y permisos | Middleware de autorización por rol |
| Notificaciones | Servicio de notificaciones (citas próximas, cambios) |
| Logging | Sistema centralizado de errores (`_errorManager.LogAsync`) |
| Pruebas | Unitarias (xUnit) + Integración |
| Contenedores | Docker / docker-compose |
| API | RESTful, versionada |

---

## Estructura de Solución

```
NailSalon.sln
├── src/
│   ├── NailSalon.API/
│   │   ├── Controllers/
│   │   └── Program.cs
│   ├── NailSalon.Services/
│   │   ├── Interfaces/
│   │   └── Implementations/
│   ├── NailSalon.Infrastructure/
│   │   ├── Repositories/
│   │   ├── Context/  (AppDbContext)
│   │   └── UnitOfWork/
│   └── NailSalon.Domain/
│       ├── Entities/
│       ├── Interfaces/
│       └── DTOs/
└── tests/
    ├── NailSalon.Services.Tests/
    └── NailSalon.API.Tests/
```

---

## Alcance Actual

> **Fase 1 — Back-end únicamente.**
> Front-end Angular en fase posterior.
