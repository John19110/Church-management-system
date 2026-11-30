# My Church (كنيستي) — Architecture Documentation

This folder is the developer handbook for the **My Church** system. It explains how the code
actually works today, why each part exists, and how to change it safely.

Everything here was written by reading the source code. When something could not be confirmed
from the code, it is marked **Unverified** or **Unknown**. When the text recommends something
that does not exist yet, it is marked **Recommendation**.

> Snapshot date: 2026-11-30. Backend: .NET 10 / EF Core 10.0.11. Flutter: Dart SDK >= 3.10, Riverpod 2.
> The code described here is commit `d826d42` on `main`, which includes the startup database gate
> (`Church.API/Infrastructure/Database/DatabaseStartupGate.cs`) described in [01](01-backend-architecture.md)
> and [02](02-api-request-lifecycle.md).
>
> These docs are also published as a website: <https://john19110.github.io/Church-management-system/>
> (generated from these Markdown files by `docs-site/`; see `docs-site/README.md`).

---

## Start Here

If you are new to the project, read in this order:

1. [00 — System Overview](00-system-overview.md): what the system is and its big pieces.
2. [06 — Multi-Tenant Architecture](06-multi-tenancy.md): **the most important document.** Every
   piece of data belongs to a church. If you break this, one church can see another church's data.
3. [01 — Backend Architecture](01-backend-architecture.md) and
   [02 — API and Request Lifecycle](02-api-request-lifecycle.md).
4. [03 — Business Logic and Repositories](03-business-logic-and-repositories.md).
5. [05 — Authentication and Authorization](05-authentication-authorization.md).
6. [07 — Flutter Architecture](07-flutter-architecture.md) and
   [08 — Frontend and Backend Integration](08-frontend-backend-integration.md).
7. [11 — Developer Guide](11-developer-guide.md) and
   [12 — Feature Walkthroughs](12-feature-walkthroughs.md) when you start coding.
8. [13 — Decisions and Technical Debt](13-architecture-decisions-and-technical-debt.md) before
   you plan any big change.

## Document index

| # | Document | What it answers |
|---|----------|-----------------|
| 00 | [System Overview](00-system-overview.md) | What runs where, and how the parts connect |
| 01 | [Backend Architecture](01-backend-architecture.md) | Projects, layers, startup, dependency injection |
| 02 | [API and Request Lifecycle](02-api-request-lifecycle.md) | Middleware order, controllers, errors, responses |
| 03 | [Business Logic and Repositories](03-business-logic-and-repositories.md) | Managers, repositories, Unit of Work, caching |
| 04 | [Database Architecture](04-database-architecture.md) | Entities, relationships, ER diagrams, migrations |
| 05 | [Authentication and Authorization](05-authentication-authorization.md) | Login, JWT, roles, policies, approval flow |
| 06 | [Multi-Tenant Architecture](06-multi-tenancy.md) | **Critical.** How church/meeting/classroom isolation works |
| 07 | [Flutter Architecture](07-flutter-architecture.md) | App structure, Riverpod, routing, storage |
| 08 | [Frontend and Backend Integration](08-frontend-backend-integration.md) | Dio, tokens, error mapping, uploads |
| 09 | [External Services and Infrastructure](09-external-services-infrastructure.md) | Azure, SQL host, Firebase, SMTP, CI/CD |
| 10 | [Testing and Quality](10-testing-and-quality.md) | What is tested, coverage, gaps |
| 11 | [Developer Guide](11-developer-guide.md) | Step-by-step tasks with real commands |
| 12 | [Feature Walkthroughs](12-feature-walkthroughs.md) | Stock, Member, Attendance end to end; new-feature workflow |
| 13 | [Decisions and Technical Debt](13-architecture-decisions-and-technical-debt.md) | Confirmed issues, risks, recommendations |

## The whole system in one diagram

```mermaid
flowchart LR
    subgraph Clients
        APP["Flutter app<br/>Android / iOS"]
        WEB["Flutter Web<br/>Firebase Hosting"]
        PAGES["Static pages<br/>docs/ GitHub Pages"]
    end

    subgraph Azure["Azure App Service: mychurchwebapp (Linux)"]
        MW["Middleware pipeline<br/>errors, DB gate, CORS, rate limit,<br/>JWT, authorization, tenant context"]
        CTRL["Controllers<br/>Church.API/Controllers"]
        MGR["Managers<br/>Church.BLL/Manager"]
        CACHE["MemoryCacheService<br/>in-process cache"]
        REPO["Repositories<br/>Church.DAL/Repository"]
        CTX["ProgramContext<br/>EF Core + tenant filters"]
        FILES["wwwroot<br/>uploads/ and images/"]
    end

    DB[("SQL Server<br/>hosted on MonsterASP")]
    FCM["Firebase Cloud Messaging"]
    SMTP["SMTP server<br/>optional"]

    APP -->|"HTTPS + JWT"| MW
    WEB -->|"HTTPS + JWT + CORS"| MW
    MW --> CTRL --> MGR
    MGR --> CACHE
    MGR --> REPO --> CTX --> DB
    MGR --> FILES
    MGR -->|"account deletion emails"| SMTP
    FCM -.->|"push to device<br/>client side only"| APP
```

## Glossary

| Term | Meaning in this codebase |
|------|--------------------------|
| **Church** | The top-level tenant. Class `Church.DAL.Models.Church` (aliased `ChurchModel`). Every tenant-owned row has a `ChurchId`. |
| **Meeting** | A group inside a church, for example a weekly Sunday-school meeting. Class `Meeting`. Called "events" in some cache keys. |
| **Classroom** | A sub-group inside a meeting. Class `Classroom`. Only used when `Meeting.HasClassrooms` is true. |
| **Member** | A person served by the church (usually a child or youth). Class `Church.Domain.Member`. |
| **Servant** | A volunteer teacher/leader. Class `Church.Domain.Servant`, linked one-to-one with a login account. |
| **ApplicationUser** | The ASP.NET Identity login account (phone number + password). |
| **SuperAdmin** | Role. Manages a whole church. Tenant scope `Church`. |
| **Admin** | Role. Manages one meeting. Tenant scope `Meeting`. |
| **Servant (role)** | Role. Works with assigned classrooms. Tenant scope `Classroom`. |
| **Tenant scope** | One of `Church`, `Meeting`, `Classroom` (`Church.DAL.Abstractions.TenantScopes`). Decides how much data a user can see. |
| **ChurchEntity** | Abstract base class with `ChurchId` and `MeetingId`. Entities that inherit it get automatic tenant filters. |
| **Global query filter** | EF Core rule added to every query for an entity. Used here to hide other tenants' rows. |
| **IgnoreQueryFilters** | EF Core call that turns the tenant filters off. Dangerous; only for special flows. |
| **Manager** | Business-logic class in `Church.BLL/Manager` (for example `MemberManager`). Called by controllers. |
| **Repository** | Data-access class in `Church.DAL/Repository` (for example `MemberRepository`). Called by managers. |
| **PublicId** | Short join code for a church or meeting, used during registration. |
| **Custom field** | Admin-defined extra field stored in `CustomFieldValues` (EAV style). |
| **Custom feature** | Admin-defined mini-module with its own entities, fields and records (stored as JSON). |
| **Optional module** | A built-in module that can be switched on/off per church or meeting. Today only `stock`. |
| **Unified form** | Schema-driven create/edit form API (`form-schema`, `form-data`) shared by built-in and custom fields. |
| **Pending user** | A self-registered user waiting for approval (`RegistrationStatus.Pending`). |

## Conventions used in these docs

- File paths are relative to the repository root, for example `Church.API/Program.cs`.
- The Flutter app lives in `Church.Mobile/moble_flutter/` (the folder name really is spelled `moble`).
  Flutter paths like `lib/core/api/dio_client.dart` are relative to that folder.
- **Confirmed** means read in code. **Unverified** means it is inferred and not proven. **Recommendation** means it does not exist yet.
- No secrets, connection strings or keys appear anywhere in these documents. Do not add any.

## Relationship to other docs in the repository

- Root `README.md` gives a product-level overview. A few details there are older than the code:
  it says to edit `baseUrl` in `app_constants.dart` (the app actually uses `--dart-define=API_BASE_URL`),
  and it says cache keys include user segments (most keys do not; see [doc 13](13-architecture-decisions-and-technical-debt.md)).
- `Church.DAL/Scripts/README-Migrations.md` explains how to apply migrations when the hosted SQL server blocks your IP.
- `TEST_COVERAGE_REPORT.md`, `CUSTOM_FIELDS_TEST_PLAN.md`, `CUSTOM_FEATURES_TEST_PLAN.md` cover custom fields/features testing.
- `docs/privacy-policy.html`, `docs/privacy-policy/`, `docs/account-deletion/` and `docs/images/` are public web pages
  and assets, not developer docs. They are published unchanged at the same URLs by the GitHub Pages workflow
  (`.github/workflows/deploy-docs.yml`). The site root now shows this documentation instead of `docs/index.html`
  (the old "Public assets" link list); its links are in the website sidebar under "Public app pages".
