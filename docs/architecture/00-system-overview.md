# 00 — System Overview

## What the system does

My Church (كنيستي) helps churches run Sunday schools and youth meetings. Churches use it to:

- register a church, its meetings and classrooms,
- manage members (children/youth) and servants (volunteer teachers),
- take attendance, with configurable attendance criteria,
- approve or reject people who self-register,
- add custom fields and custom "features" without code changes,
- switch on optional modules (today only **stock / inventory**),
- import and export members with Excel,
- let users delete their account (required by app stores).

The app is bilingual (English and Arabic, with right-to-left layout for Arabic).

## The parts

| Part | Folder | Technology | Why it exists |
|------|--------|------------|---------------|
| Web API | `Church.API/` | ASP.NET Core (.NET 10) | Single HTTP entry point. Hosts controllers, middleware, auth, file storage, startup DB bootstrap. |
| Business logic | `Church.BLL/` | Class library | Managers hold the rules: who may do what, validation, caching, mapping to DTOs. |
| Data access | `Church.DAL/` | EF Core 10 + SQL Server | `ProgramContext`, entities, repositories, migrations, **tenant query filters**. |
| Excel | `Church.Excel/` | ClosedXML + ExcelDataReader | Member import/export (`MemberExcelService`). Separate project so the Excel libraries stay out of the BLL. |
| Backend tests | `Church.Tests/` | xUnit, Moq, EF Sqlite | Unit/integration tests for managers, filters, middleware. |
| Mobile + web app | `Church.Mobile/moble_flutter/` | Flutter, Riverpod, go_router, Dio | The only user interface. Runs on Android, iOS and the web. |
| Public pages | `docs/` (except `docs/architecture/`) | Static HTML | Landing page, privacy policy and account-deletion pages. |
| CI/CD | `.github/workflows/deploy-api.yml` | GitHub Actions | Builds, tests and deploys the API to Azure. |

## How a user request flows

```mermaid
sequenceDiagram
    participant U as User
    participant F as Flutter app
    participant A as Church.API
    participant B as Church.BLL manager
    participant D as Church.DAL repository
    participant S as SQL Server

    U->>F: Taps "Save"
    F->>A: HTTPS request with "Authorization: Bearer JWT"
    A->>A: Middleware: errors, DB gate, CORS, rate limit, JWT, roles, tenant context
    A->>B: Controller calls IManager
    B->>B: Business rules, permission checks, cache
    B->>D: Calls IRepository
    D->>S: EF Core query + tenant filter
    S-->>D: Rows for this church only
    D-->>B: Entities
    B-->>A: DTO
    A-->>F: JSON (camelCase)
    F-->>U: Updated screen
```

## Layers and their rules

The backend uses a classic layered design:

```
Controller  ->  IManager (BLL)  ->  IRepository (DAL)  ->  ProgramContext (EF Core)  ->  SQL Server
```

- There is **no CQRS and no MediatR**. Controllers call managers directly through interfaces.
- Controllers should only handle HTTP (routes, status codes, model binding).
- Managers own business rules and permission checks.
- Repositories own LINQ queries.
- `ProgramContext` enforces tenant isolation automatically (see [06](06-multi-tenancy.md)).

Some code breaks these rules (for example `AccountDeletionService` uses `ProgramContext` directly, and some
BLL DTOs use `IFormFile`). These are listed in [13](13-architecture-decisions-and-technical-debt.md).

## The tenant model in one picture

```mermaid
flowchart TD
    C["Church (tenant)"] --> M1["Meeting A"]
    C --> M2["Meeting B"]
    M1 --> CL1["Classroom 1"]
    M1 --> CL2["Classroom 2"]
    CL1 --> MB1["Members"]
    CL2 --> MB2["Members"]
    M2 --> MB3["Members (meeting without classrooms)"]

    SA["SuperAdmin: sees whole church"] -.-> C
    AD["Admin: sees one meeting"] -.-> M1
    SV["Servant: sees assigned classrooms"] -.-> CL1
```

## Where it runs (production)

| Component | Where | Confirmed by |
|-----------|-------|--------------|
| API | Azure App Service `mychurchwebapp` (Linux, port 8080) | `.github/workflows/deploy-api.yml` |
| Database | SQL Server hosted on MonsterASP / databaseasp.net | Root `README.md`, `Church.DAL/Scripts/README-Migrations.md`, comment in `Program.cs` |
| Flutter Web | Firebase Hosting, project `my-church-e838a` | `Church.Mobile/moble_flutter/firebase.json` (how it is deployed is **Unverified**, no CI for it) |
| Mobile apps | App stores | **Unverified** (no store pipeline in the repo) |
| Uploaded images | API server disk, `wwwroot/uploads` and `wwwroot/images` | `LocalFileStorage`, `FileManager` |
| Push notifications | Firebase Cloud Messaging, client side only | `lib/core/notifications/notification_service.dart` |

Details in [09](09-external-services-infrastructure.md).

## Key numbers (from the code)

| Item | Count |
|------|-------|
| API controllers | 16 (plus `AuthResponseHelper`) |
| Managers | 15 + `FileManager` |
| Repositories | 13 + `UnitOfWork` |
| EF migrations | 22 |
| DbSets in `ProgramContext` | 30 (plus Identity tables) |
| Backend tests | 106 test cases, all passing on 2026-11-30 |
| Flutter `lib/` Dart files | 229 |
| Flutter tests | 12 files |

## What to read next

- [01 — Backend Architecture](01-backend-architecture.md)
- [06 — Multi-Tenant Architecture](06-multi-tenancy.md)
