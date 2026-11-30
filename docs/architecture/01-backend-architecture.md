# 01 — Backend Architecture

## Solution layout

The backend is one Visual Studio solution (`Church.sln`) with five projects.

```mermaid
flowchart TD
    API["Church.API<br/>(Web host)"] --> BLL["Church.BLL<br/>(business logic)"]
    API --> EXCEL["Church.Excel<br/>(Excel import/export)"]
    API --> DAL["Church.DAL<br/>(EF Core, entities)"]
    BLL --> DAL
    EXCEL --> BLL
    TESTS["Church.Tests"] --> API
    TESTS --> BLL
    TESTS --> EXCEL
```

| Project | Type | References | Why it is separate |
|---------|------|------------|--------------------|
| `Church.API` | ASP.NET Core Web API | BLL, Excel, DAL | Only project that knows about HTTP hosting, middleware, Kestrel, Swagger. |
| `Church.BLL` | Class library | DAL | Business rules. Can be tested without a web server. |
| `Church.DAL` | Class library (uses `Microsoft.AspNetCore.App` framework reference) | — | Owns the database model, migrations and tenant filters. |
| `Church.Excel` | Class library | BLL | Keeps ClosedXML / ExcelDataReader dependencies out of the BLL. Its `RootNamespace` is `Church.BLL.Manager.Implementations`, so `MemberExcelService` looks like a BLL class. |
| `Church.Tests` | xUnit test project | API, BLL, Excel | Tests (see [10](10-testing-and-quality.md)). |

> **Note:** `Church.API` references `Church.DAL` directly. This is needed for `ProgramContext`
> registration, migrations at startup and the JWT database check, but it also means controllers
> *could* reach the database without a manager. Today they do not.

## Folder guide

### `Church.API`

| Folder / file | Purpose |
|---------------|---------|
| `Program.cs` | Composition root: registers services, builds the pipeline, starts the server, then initializes the database. |
| `Controllers/` | 16 controllers + `AuthResponseHelper`. Thin HTTP layer. |
| `Infrastructure/DependencyInjection/` | One extension class per concern (`AddApiServices`, `AddApplicationServices`, `AddAuthenticationServices`, ...). Keeps `Program.cs` short. |
| `Infrastructure/Database/` | Startup gate, migration runner, schema repair classes, diagnostics. |
| `Infrastructure/DatabaseBootstrap.cs` | Runs migrations, then the schema repair classes. |
| `Infrastructure/Auth/JwtTokenService.cs` | Creates JWT access tokens. |
| `Infrastructure/Tenant/` | `TenantContextPopulationMiddleware`, `HttpCurrentUserContext`. |
| `Infrastructure/Caching/` | `MemoryCacheService`, `TenantAwareCacheKeyBuilder`, `HttpCacheContextAccessor`. |
| `Infrastructure/Email/SmtpEmailSender.cs` | Sends email (account deletion), or logs it if SMTP is not configured. |
| `Middlewares/GlobalExceptionMiddleware.cs` | Turns exceptions into ProblemDetails JSON. |
| `Middlewares/ChurchMiddleware.cs`, `MeetingMiddleware.cs` | **Dead code.** Not registered anywhere. |
| `Filters/FormDataExceptionFilter.cs` | Extra error detail for `form-data` endpoints in development. |
| `Services/Implementations/LocalFileStorage.cs` | `IFileStorage` implementation, saves files under `wwwroot/uploads`. |
| `Json/TimeOnlyJsonConverter.cs` | Serializes `TimeOnly` as `HH:mm:ss`. |
| `wwwroot/` | Uploaded images and the compliance pages (`account-deletion`, `privacy-policy`). |

### `Church.BLL`

| Folder | Purpose |
|--------|---------|
| `Manager/Interfaces`, `Manager/Implementations` | `IXxxManager` + `XxxManager`. The core of the business logic. |
| `DTOS/` | Request/response classes. Some sub-folders per feature. |
| `Services/` | Helpers that are not tied to one entity: `AccountDeletion`, `Auth` (`PhoneNumberNormalizer`), `CustomFields`, `CustomFeatures`, `UnifiedForms`, `Email`, `PublicIdResolver`, `ImageUploadValidator`. |
| `Abstractions/` | Interfaces the API implements: `ICurrentUserContext`, `ITokenService`, and caching (`Abstractions/Caching`: `ICacheService`, `ICacheKeyBuilder`, `ICacheContextAccessor`, `CacheTtls`). Note that `IFileStorage` is **not** here; it lives in `Church.API/Services/Interfaces`, so only controllers can use it. |
| `Authorization/` | Policy name constants: `CustomFieldPolicies`, `CustomFeaturePolicies`, `OptionalModulePolicies`. |
| `OptionalModules/PredefinedModules.cs` | The list of optional modules (only `stock`). |
| `AutoMapper/MappingProfile.cs` | AutoMapper maps (used by some managers, not all). |
| `Exceptions/` | Domain exceptions mapped to HTTP codes by `GlobalExceptionMiddleware`. |
| `Configuration/`, `Identity/`, `Json/`, `Utilities/`, `Application/Servants` | Options classes, user validator, helpers. |

### `Church.DAL`

| Folder | Purpose |
|--------|---------|
| `DBcontext/ProgramContext.cs` | The EF Core context. **Contains all tenant filters.** |
| `DBcontext/ProgramContextFactory.cs` | Design-time factory so `dotnet ef` can build the context. |
| `DBcontext/IdentitySeeder.cs` | Seeds the roles `Admin`, `Servant`, `SuperAdmin`. |
| `Abstractions/` | `ITenantContext`, `TenantContextState`, `TenantScopes`. |
| `Models/` | Entities. Sub-folders `CustomFields`, `CustomFeatures`, `OptionalModules`. |
| `Configurations/` | `IEntityTypeConfiguration<T>` classes (keys, indexes, delete behavior). |
| `Repository/Interfaces`, `Repository/Implementations` | Repositories + `UnitOfWork`. |
| `Infrastructure/SqlServerResilience.cs` | Connection-string preparation, retry settings, transient error list. |
| `Migrations/` | 22 EF migrations + model snapshot. |
| `Scripts/` | Hand-run SQL scripts and `README-Migrations.md`. |

## Startup sequence

`Program.cs` is short because every concern lives in an extension method:

```csharp
builder.Services
    .AddSingleton<DatabaseStartupGate>()
    .AddApiServices()
    .AddApplicationServices(builder.Configuration)
    .AddDatabaseServices(builder.Configuration)
    .AddIdentityServices()
    .AddAuthenticationServices(builder.Configuration)
    .AddAuthorizationServices()
    .AddCorsServices(builder.Configuration, builder.Environment)
    .AddRateLimitingServices()
    .AddSwaggerServices();

var app = builder.Build();

app.UseApplicationMiddleware();
app.MapApplicationEndpoints();

await app.StartAsync();
```

**Why the server starts before the database is ready:** Azure Linux App Service pings the container
as soon as the process starts. Migrations and schema repair can take minutes against the remote SQL
host. So the API starts listening first, and the database is initialized afterwards.

```mermaid
sequenceDiagram
    participant P as Program.cs
    participant K as Kestrel
    participant G as DatabaseStartupGate
    participant DB as SQL Server

    P->>K: app.StartAsync() (listening)
    loop up to 12 attempts, 5s backoff doubling to max 60s
        P->>DB: InitializeDatabaseAsync (migrate + schema repair)
        P->>DB: SeedIdentityAsync (roles)
        alt success
            P->>G: MarkReady()
        else transient SQL / timeout error
            P->>G: MarkRetrying(category)
        else permanent error
            P->>G: MarkFailed(category) and stop trying
        end
    end
    Note over K,G: While the gate is not ready, /api requests get 503 DATABASE_UNAVAILABLE
```

Database initialization steps (`Infrastructure/DatabaseBootstrap.cs`):

1. `MigrationRunner` runs `MigrateAsync` and logs applied/pending migrations.
2. Schema repair classes run in order: `PublicIdSchemaRepair`, `RegistrationSchemaRepair`,
   `CustomFieldSchemaRepair`, `IdentitySchemaRepair`, `ConstraintSchemaRepair`.
   They exist because some schema changes were applied by hand or drifted from the migration
   snapshot (see [04](04-database-architecture.md)).
3. `IdentitySeeder.SeedIdentityAsync` creates missing roles. A seed failure is logged and ignored.

`ConfigureAppServiceListening` binds Kestrel to `PORT` or `WEBSITES_PORT` when `ASPNETCORE_URLS`
is not set, because the custom startup command on Linux App Service does not inherit the default URL wiring.

## Dependency injection map

All registrations are in `Infrastructure/DependencyInjection/`. Lifetimes are **scoped** (one per
HTTP request) unless stated otherwise.

| Area | Registrations | File |
|------|---------------|------|
| HTTP basics | `AddProblemDetails`, `AddHttpContextAccessor`, controllers + `FormDataExceptionFilter`, JSON options, 8 MB multipart limit | `ApiServiceCollectionExtensions.cs` |
| Tenant | `TenantContextState` (scoped) and `ITenantContext` → the same instance | `ApplicationServiceCollectionExtensions.cs` |
| Current user | `ICurrentUserContext` → `HttpCurrentUserContext` | same |
| Tokens | `ITokenService` → `JwtTokenService` | same |
| Files | `IFileStorage` → `LocalFileStorage`, `IFileManager` → `FileManager` | same |
| Email | `IEmailSender` → `SmtpEmailSender` (**singleton**) | same |
| Caching | `ICacheService` → `MemoryCacheService` (**singleton**), key builder and context accessor (scoped) | `Infrastructure/Caching/CachingServiceCollectionExtensions.cs` |
| Repositories | 13 repositories (`AddRepositoryServices`) + `IUnitOfWork` → `UnitOfWork` | `ApplicationServiceCollectionExtensions.cs` |
| Managers | 15 managers (`AddManagerServices`) + `IMemberExcelService` → `MemberExcelService` | same |
| Other services | `IAccountDeletionService`, `IPublicIdResolver`, `IChurchPublicIdService`, `IMeetingPublicIdService`, `UserRegistrationApprovalService`, `ICustomFieldValidator`, `CustomFieldHelper`, `IServantProfileService`, AutoMapper `MappingProfile` | same |
| Options | `ServantProfileOptions` (section `Servants`), `AccountDeletionOptions`, `SmtpEmailOptions` | same |
| Database | `AddDbContext<ProgramContext>` with SQL Server, retry on failure, migrations assembly `Church.DAL` | `DatabaseServiceCollectionExtensions.cs` |
| Identity | `AddIdentityCore<ApplicationUser>`, roles, EF stores, custom `ApplicationUserValidator` | `IdentityServiceCollectionExtensions.cs` |
| Auth | JWT scheme `jwt`, fallback policy, custom policies | `AuthenticationServiceCollectionExtensions.cs`, `AuthorizationServiceCollectionExtensions.cs` |
| CORS | Policy `FlutterWeb` | `CorsServiceCollectionExtensions.cs` |
| Rate limiting | Policy `auth` and a global limiter | `RateLimitingServiceCollectionExtensions.cs` |
| Swagger | Bearer security definition | `SwaggerServiceCollectionExtensions.cs` |

**Why `TenantContextState` and `ITenantContext` are the same object:** the middleware needs to *write*
the tenant (it uses `TenantContextState`), but everything else should only *read* it (through `ITenantContext`).
Registering both against one scoped instance gives write access in one place and read-only access everywhere else.

## Database connection resilience

`Church.DAL/Infrastructure/SqlServerResilience.cs` prepares the connection string and EF options:

- `EnableRetryOnFailure` with max 10 retries and max 10 s delay.
- Connection timeout raised to at least 120 s (remote host can be slow).
- `IsTransientSqlError` lists SQL error numbers treated as temporary (network errors, Azure SQL throttling, etc.).

Because retries are enabled, **manual transactions must run inside an execution strategy**. That is why
`UnitOfWork.ExecuteInTransactionAsync` uses `CreateExecutionStrategy()` (see [03](03-business-logic-and-repositories.md)).

## Configuration keys

Only key names are listed. Values are never stored in this documentation.

| Key | Used by | Notes |
|-----|---------|-------|
| `ConnectionStrings:cs` | `DatabaseServiceCollectionExtensions` | Empty in committed `appsettings.json`. Set locally in gitignored `appsettings.Development.json` or as an Azure app setting. |
| `SecretKey` | `AuthenticationServiceCollectionExtensions`, `JwtTokenService` | Must be at least 32 bytes or startup fails. |
| `Cors:AllowedOrigins` | `CorsServiceCollectionExtensions` | Required outside Development. |
| `DetailedErrors` | `FormDataExceptionFilter` | Adds stack traces to form-data errors. |
| `AccountDeletion:PublicBaseUrl`, `TokenLifetimeHours`, `SupportEmail` | `AccountDeletionService` | Link base for deletion emails. |
| `Smtp:Host`, `Port`, `EnableSsl`, `UserName`, `Password`, `FromAddress`, `FromDisplayName` | `SmtpEmailSender` | Empty host means "log instead of send". |
| `Swagger:EnableInProduction` | `SwaggerServiceCollectionExtensions` | Swagger is off in Production by default. |
| `Servants` section | `ServantProfileOptions` | Servant profile behavior. |

Local files `appsettings.Development.json` and `appsettings.Production.json` are gitignored and must stay that way.

## What to read next

- [02 — API and Request Lifecycle](02-api-request-lifecycle.md)
- [03 — Business Logic and Repositories](03-business-logic-and-repositories.md)
