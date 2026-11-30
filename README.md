# MyChurch — Multi-Tenant Church Management System

[![.NET](https://img.shields.io/badge/.NET-10.0-512BD4?logo=dotnet&logoColor=white)](https://dotnet.microsoft.com/)
[![ASP.NET Core](https://img.shields.io/badge/ASP.NET%20Core-10.0-512BD4?logo=dotnet&logoColor=white)](https://dotnet.microsoft.com/apps/aspnet)
[![Flutter](https://img.shields.io/badge/Flutter-Mobile-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-CC2927?logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/sql-server)
[![JWT](https://img.shields.io/badge/Auth-JWT-black)](https://jwt.io/)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20Layers-blue)](https://learn.microsoft.com/aspnet/core/fundamentals/)

**Church** is a production-oriented church management platform for organizing Sunday schools and youth ministries. It combines an **ASP.NET Core 10 Web API** with a **Flutter** mobile client to help churches manage members, servants, meetings, classrooms, attendance, and tenant-specific configuration — with strong multi-tenancy, role-based security, and bilingual support (English / Arabic).

---

## Overview

| Layer | Technology | Responsibility |
|-------|------------|----------------|
| **Mobile** | Flutter + Riverpod | Role-aware UI, offline-friendly local cache, JWT auth |
| **API** | ASP.NET Core 10 | REST endpoints, JWT, Swagger, tenant middleware |
| **BLL** | C# class library | Business rules, DTOs, caching, unified forms |
| **DAL** | EF Core 10 + SQL Server | Entities, repositories, migrations, Identity |

The mobile app talks to the API over HTTPS. Each church operates as an isolated tenant; data is scoped by `ChurchId` (and often `MeetingId`) at the database query-filter level and in JWT claims.

---

## Features

### Authentication & onboarding
- Phone/password login with JWT bearer tokens
- User registration flows (servant, meeting admin, church super admin)
- Admin approval workflow for pending users
- ASP.NET Core Identity with role-based authorization

### Core modules
- **Churches** — tenant settings, public IDs, pastor assignment
- **Meetings** — weekly groups within a church (servants, members, classrooms)
- **Classrooms** — groups within a meeting, servant assignments
- **Members** — student profiles, contacts, custom fields, classroom assignment
- **Servants** — teacher profiles, classroom links, profile self-service
- **Attendance** — session creation, per-member records, classroom history
- **Custom fields** — admin-defined dynamic fields per entity (Member, Servant, Meeting, etc.)
- **Unified forms** — schema-driven create/edit screens shared by API and mobile

### Platform capabilities
- **Multi-tenancy** — church/meeting-scoped data via EF global query filters
- **Role-based access** — `SuperAdmin`, `Admin`, `Servant` (and related policies)
- **Tenant-aware caching** — `ICacheService` with memory cache, stampede protection, scoped invalidation
- **Localization** — English and Arabic in the Flutter app (RTL-ready)
- **Swagger / OpenAPI** — interactive API documentation in Development

---

## Tech stack

| Area | Stack |
|------|-------|
| Backend runtime | .NET 10 |
| Web framework | ASP.NET Core Web API |
| ORM | Entity Framework Core 10 |
| Database | Microsoft SQL Server |
| Auth | ASP.NET Identity + JWT Bearer |
| Mapping | AutoMapper |
| API docs | Swashbuckle (Swagger) |
| Mobile | Flutter 3.x, Dart 3.3+ |
| Mobile state | Riverpod |
| Mobile routing | GoRouter |
| Mobile HTTP | Dio |
| Mobile local cache | Hive + secure token storage |
| Mobile UI | Material 3, Google Fonts |

---

## Project structure

```
Church/
├── Church.sln
├── Church.API/                 # REST API, middleware, infrastructure
│   ├── Controllers/
│   ├── Infrastructure/         # Auth, caching, tenant context
│   └── Program.cs
├── Church.BLL/                 # Managers, DTOs, services, caching abstractions
│   ├── Manager/
│   ├── DTOS/
│   └── Abstractions/Caching/
├── Church.DAL/                 # EF Core DbContext, entities, repositories, migrations
│   ├── DBcontext/
│   ├── Models/
│   └── Repository/
├── Church.Mobile/
│   └── moble_flutter/          # Flutter app (package: church_app)
│       ├── lib/
│       │   ├── core/           # Theme, routing, cache, l10n
│       │   └── features/       # Auth, members, meetings, attendance, …
│       └── pubspec.yaml
└── README.md
```

---

## Architecture

Clean layered architecture keeps concerns separated and testable:

```mermaid
flowchart TB
  subgraph client [Flutter Client]
    UI[Screens and Widgets]
    RP[Riverpod Providers]
    REPO[Repositories]
    CACHE[Hive Local Cache]
    UI --> RP --> REPO
    REPO --> CACHE
  end

  subgraph api [Church.API]
    CTRL[Controllers]
    MW[Tenant and Auth Middleware]
    CTRL --> MW
  end

  subgraph bll [Church.BLL]
    MGR[Managers]
    SVC[Services]
    CACHESVC[ICacheService]
    MGR --> CACHESVC
  end

  subgraph dal [Church.DAL]
    REPO_DAL[Repositories]
    CTX[ProgramContext EF Core]
    REPO_DAL --> CTX
  end

  DB[(SQL Server)]

  REPO -->|HTTPS JSON JWT| CTRL
  MW --> MGR
  MGR --> REPO_DAL
  CTX --> DB
```

**Request flow:** Mobile → API Controller → BLL Manager (business rules + cache) → DAL Repository → SQL Server. Tenant and role context flow from JWT claims through middleware into query filters and cache key builders.

---

## Request Lifecycle

How a typical authenticated API call moves through My Church, using:

```http
GET /api/churches/{id}
Authorization: Bearer <JWT>
```

Configured in `UseApplicationMiddleware()` (`WebApplicationExtensions.cs`) and `MapControllers()`.

### End-to-end flow

```text
Client (Flutter / Web)
        ↓
HTTP Request
        ↓
GlobalExceptionMiddleware
        ↓
Security Headers
        ↓
HTTPS Redirection
        ↓
Static Files
        ↓
CORS (FlutterWeb)
        ↓
Rate Limiting
        ↓
JWT Authentication ("jwt")
        ↓
Authorization
        ↓
TenantContextPopulationMiddleware
        ↓
ChurchController.GetById
        ↓
ChurchManager.GetByIdAsync
        ↓
ChurchRepository.GetByIdAsync
        ↓
ProgramContext.Churches
        ↓
EF Core global query filter
        ↓
SQL Server
        ↓
ChurchModel → ChurchReadDTO → Ok(dto)
        ↓
JSON Response
        ↓
Client
```

(Non-Production also runs HSTS; Swagger UI only when enabled. Neither changes this business path.)

### 1. Client request

Flutter or Flutter Web calls the API over HTTPS with a JWT in the `Authorization` header. The example route is handled by `ChurchController.GetById`.

### 2. Middleware

| Step | What it does |
|------|----------------|
| `GlobalExceptionMiddleware` | Catches unhandled exceptions and returns ProblemDetails |
| Security headers | Sets `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Cross-Origin-Resource-Policy` |
| HTTPS redirection | Forces HTTPS |
| Static files | Serves `/uploads` and `/images` (and privacy pages) |
| CORS (`FlutterWeb`) | Allows configured Flutter Web origins (fail-closed outside Development) |
| Rate limiting | Per-IP limits (stricter on auth endpoints) |
| Authentication | Validates the JWT |
| Authorization | Enforces `[Authorize]` / fallback policy |
| `TenantContextPopulationMiddleware` | Copies tenant claims into `TenantContextState` |

### 3. Authentication

```text
JWT Bearer header
        ↓
JWT authentication scheme "jwt"
        ↓
ClaimsPrincipal → HttpContext.User
```

After signature and lifetime checks, `OnTokenValidated` (`ValidateAccountStillAuthorizedAsync`) re-reads the user from the database: account must still exist, be approved, and the token `ChurchId` must still match.

### 4. Authorization

Authentication answers **who are you?** Authorization answers **are you allowed?**

`ChurchController` has `[Authorize]`. The app also sets a **fallback policy** requiring an authenticated user on any endpoint that is not explicitly `[AllowAnonymous]`.

### 5. Tenant isolation

```text
JWT ChurchId claim
        ↓
TenantContextPopulationMiddleware
        ↓
TenantContextState.ChurchId
        ↓
ChurchManager.EnsureCallerOwnsChurch(id)
        ↓
ProgramContext ChurchModel query filter
        ↓
SQL restricted to the current church
```

Defense in depth: the manager rejects cross-tenant route ids, and EF Core hides other churches via a **fail-closed** filter (no resolved `ChurchId` ⇒ no church rows).

### 6. Application layers

| Layer | Class | Responsibility |
|-------|--------|----------------|
| API | `ChurchController` | HTTP, status codes |
| BLL | `ChurchManager` | Tenant ownership, caching, DTO mapping |
| DAL | `ChurchRepository` | LINQ / includes against `ProgramContext` |
| EF | `ProgramContext` | DbContext, global query filters |
| DB | SQL Server | Persistence |

### 7. Response

```text
SQL Server → EF Core → Repository → Manager → ChurchReadDTO
        → Ok(dto) → JSON serialization → HTTP 200 → Client
```

### 8. Errors

Unhandled exceptions (including `NotFoundException` when the church is missing) are handled by `GlobalExceptionMiddleware` and returned as ProblemDetails with the appropriate status code.

---

## Getting started

### Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/download)
- [SQL Server](https://www.microsoft.com/sql-server) (local or remote)
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (for mobile)
- IDE: Visual Studio 2022, VS Code, or Rider

### Backend setup

1. **Clone and restore**

```bash
git clone <repository-url>
cd Church
dotnet restore Church.sln
```

2. **Configure connection string and JWT**

Copy the example settings and fill in your values:

```bash
cp Church.API/appsettings.Development.json.example Church.API/appsettings.Development.json
```

Edit `Church.API/appsettings.Development.json`:

```json
{
  "ConnectionStrings": {
    "cs": "Server=YOUR_SERVER;Database=YOUR_DB;User Id=...;Password=...;TrustServerCertificate=True;"
  },
  "SecretKey": "YOUR_JWT_SIGNING_KEY_MIN_32_CHARS"
}
```

3. **Apply database migrations**

```bash
dotnet ef database update --project Church.DAL --startup-project Church.API
```

4. **Run the API**

```bash
dotnet run --project Church.API
```

The API listens on the URLs shown in the console (typically `https://localhost:7xxx`).

### Flutter setup

1. **Install dependencies**

```bash
cd Church.Mobile/moble_flutter
flutter pub get
```

2. **Point the app at your API**

Edit `lib/core/constants/app_constants.dart`:

```dart
static const String baseUrl = 'https://your-api-host';
```

3. **Run the app**

```bash
flutter run
```

VS Code launch configs are in `.vscode/launch.json` (`cwd` → `Church.Mobile/moble_flutter`).

---

## Configuration

| Setting | Location | Purpose |
|---------|----------|---------|
| `ConnectionStrings:cs` | `appsettings.Development.json` | SQL Server connection |
| `SecretKey` | `appsettings.Development.json` | JWT signing key |
| `Cors:AllowedOrigins` | `appsettings.*.json` / App Settings | Exact browser origins allowed to call the API |
| `baseUrl` | Flutter `app_constants.dart` | API base URL for Dio |

> **Security:** Never commit real credentials. Use `appsettings.Development.json` locally (gitignored) or environment variables in production.

Outside Development the API **fails fast at startup** when `Cors:AllowedOrigins` is empty, so it can never silently fall back to allowing every origin.

---

## Deployment

| | |
|---|---|
| **Production API** | Azure App Service `mychurchwebapp` |
| **Hostname** | `https://mychurchwebapp-cdfpdedgfdd7cqhb.germanywestcentral-01.azurewebsites.net` |
| **Runtime** | .NET 10 |
| **OS** | Linux |
| **Region** | Germany West Central |
| **Database** | MonsterASP SQL Server |
| **Deployment** | GitHub Actions → `.github/workflows/deploy-api.yml` |

Pushing to `main` (or running the workflow manually) restores, builds, tests, publishes **only** `Church.API/Church.API.csproj`, and zip-deploys the result to `mychurchwebapp`. The workflow authenticates to Azure with OIDC federated credentials — no publish profile or credential file is stored in the repository.

### Where secrets live

All production secrets are configured in **Azure Portal → App Service `mychurchwebapp` → Settings → Environment variables**, never in source control:

| App Setting | Purpose |
|-------------|---------|
| `ASPNETCORE_ENVIRONMENT` | Must be `Production` |
| `ASPNETCORE_URLS` | `http://0.0.0.0:8080` (Linux probe port; set by CI) |
| `WEBSITES_PORT` | `8080` (tells App Service which container port to forward) |
| `ConnectionStrings__cs` | MonsterASP SQL Server connection string |
| `SecretKey` | JWT signing key (≥ 32 bytes) |
| `Cors__AllowedOrigins__0`, `__1`, `__2` | Flutter Web + GitHub Pages origins |

Do **not** set `SCM_DO_BUILD_DURING_DEPLOYMENT` — the ZIP is already `dotnet publish` output. Do **not** set `WEBSITE_RUN_FROM_PACKAGE` for this `az webapp deploy --type zip` flow.

### SQL firewall (required)

Production SQL is MonsterASP (`db66355.public.databaseasp.net`). App Service lives in **Germany West Central** and reaches SQL over the public internet. If MonsterASP blocks Azure outbound IPs, every API call fails with `DATABASE_ERROR` / connection timeout.

Allowlist **all** `possibleOutboundIpAddresses` for `mychurchwebapp` in the MonsterASP firewall / remote access panel:

```bash
az webapp show -g mychurchwebapp_group -n mychurchwebapp --query possibleOutboundIpAddresses -o tsv
```

`appsettings.Production.json` is gitignored and is **not** part of the deployment package; the workflow fails the build if it ever appears in the publish output.

### Notes

- Swagger is disabled in Production by design, so readiness is probed via the anonymous `GET /` endpoint (returns `204` when Swagger is off).
- The previous App Service (`mychurch`, UAE North) is retained as a temporary fallback but no longer receives deployments.

---

## API documentation

When running in **Development**, Swagger UI is available at:

```
https://localhost:<port>/swagger
```

Authenticate protected endpoints with a Bearer token from `POST /api/account/login`.

**Main controller groups:**

| Controller | Examples |
|------------|----------|
| `Account` | Login, register, logout |
| `Church` | Church settings |
| `Meeting` | Meetings, form data, meeting-scoped members/servants |
| `Member` | Members, classroom members, unified forms |
| `Servant` | Servants, profile |
| `Classroom` | Classrooms, visibility |
| `AttendanceSession` | Take/view attendance |
| `CustomField` | Dynamic field definitions |
| `Admin` / `SuperAdmin` | Pending user approval |

---

## Multi-tenant architecture

Each **church** is a tenant. Many entities inherit from `ChurchEntity` and carry `ChurchId` and optional `MeetingId`.

- JWT claims include church (and often meeting) context after login.
- `TenantContextPopulationMiddleware` populates `ITenantContext` per request.
- EF Core global query filters restrict reads/writes to the current tenant.
- Flutter clears local Hive cache when the active church (tenant) changes.
- Cache keys include tenant, role, and user segments for safe isolation.

Meeting-scoped lists (e.g. members/servants for one meeting) use dedicated endpoints such as `GET /api/meetings/{meetingId}/members`.

---

## Security

| Concern | Implementation |
|---------|----------------|
| Authentication | JWT Bearer tokens via `Microsoft.AspNetCore.Authentication.JwtBearer` |
| Identity | ASP.NET Core Identity (`ApplicationUser`, roles, password hashing) |
| Authorization | `[Authorize]`, role attributes (`Admin`, `SuperAdmin`, `Servant`), custom policies |
| Tenant isolation | EF query filters + middleware |
| Mobile tokens | `flutter_secure_storage` |
| HTTPS | Required for production API base URL |

**Roles (typical):**
- **SuperAdmin** — church-wide administration, pending user approval
- **Admin** — meeting/church management, custom fields
- **Servant** — classroom members, attendance, limited scope

---

## Localization

The Flutter app supports **English** and **Arabic** via `AppLocalizations` (`lib/core/l10n/app_localizations.dart`). Users can toggle language from the dashboard; layouts use directional padding for RTL.

---

## Caching

**Backend:** `ICacheService` / `MemoryCacheService` with tenant-role-user-aware keys, TTL presets (`CacheTtls`), and invalidation on writes.

**Mobile:** `CacheManager` + Hive (`LocalCacheService`) for cache-first reads with background refresh and tenant cache sync on church switch.

---

## Future improvements

- Redis-backed distributed cache (`ICacheService` abstraction is Redis-ready)
- Push notifications for approvals and announcements
- Expanded offline sync and conflict resolution
- Automated CI/CD pipelines and containerized deployment
- Additional locales beyond English/Arabic

---

## Contributing

1. Fork the repository and create a feature branch.
2. Follow existing naming and layered architecture conventions.
3. Run `dotnet build Church.sln` and `flutter analyze` before opening a PR.
4. Describe API or schema changes clearly in the PR body.

---

## License

This project is provided for portfolio and educational use.

---

<p align="center">
  Built with ASP.NET Core and Flutter for real-world church ministry operations.
</p>
