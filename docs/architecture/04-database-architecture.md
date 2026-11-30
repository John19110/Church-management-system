# 04 — Database Architecture

## Overview

| Item | Value |
|------|-------|
| Engine | Microsoft SQL Server |
| ORM | EF Core 10.0.11 (SQL Server provider), code-first with migrations |
| Context | `Church.DAL/DBcontext/ProgramContext.cs`, inherits `IdentityDbContext<ApplicationUser>` |
| Entity configuration | `Church.DAL/Configurations/*Configuration.cs`, loaded with `ApplyConfigurationsFromAssembly` |
| Migrations | `Church.DAL/Migrations` (22 migrations, from `20260618130310_initial` to `20261128190000_RemoveServantJoiningDate`) |
| Design-time factory | `Church.DAL/DBcontext/ProgramContextFactory.cs` (reads `../Church.API/appsettings.json` + `appsettings.{env}.json`) |
| Connection string key | `ConnectionStrings:cs` |
| Hosting | MonsterASP / databaseasp.net shared SQL Server (from `README.md`, `Church.DAL/Scripts/README-Migrations.md`) |

## The tenant base class

Most business tables inherit `ChurchEntity`:

```csharp
public abstract class ChurchEntity
{
    public int? ChurchId { get; set; }
    public ChurchModel? Church { get; set; }

    public int? MeetingId { get; set; }
    public Meeting? Meeting { get; set; }
}
```

**Why:** inheriting `ChurchEntity` automatically gives the entity a tenant query filter, an index on
`ChurchId`, and automatic `ChurchId`/`MeetingId` stamping in `SaveChanges` (see [06](06-multi-tenancy.md)).

| Inherits `ChurchEntity` | Does **not** inherit (filtered separately or not at all) |
|-------------------------|-----------------------------------------------------------|
| `Member`, `Servant`, `Classroom`, `ClassroomServant`, `MeetingAllMembersViewer`, `AttendanceRecord`, `AttendanceCriterion`, `Exam`, `ExamResult`, `SpiritualCurriculum`, `Tool`, `CustomFieldDefinition`, `CustomFeature`, `CustomEntity`, `CustomEntityField`, `CustomEntityPermission`, `CustomEntityRecord`, `OrganizationModuleActivation`, `StockItem` (19 classes) | `Church` (filtered by `Id`), `Meeting` (filtered by `ChurchId`), `AttendanceSession`, `MemberContact`, `PhoneCall`, `CustomFieldOption`, `CustomFieldValue`, `AttendanceCriterionResult`, `CustomEntityFieldOption`, `CustomEntityRecordReference` (all filtered through their parent); `AccountDeletionRequest`, `ApplicationUser` and the other Identity tables (**not filtered**) |

To re-check this list, search for `: ChurchEntity` in `Church.DAL`.

## Core ER diagram (organization, people, attendance)

Built from navigation properties and `Configurations/*.cs`. Delete behavior is shown where it is configured explicitly.

```mermaid
erDiagram
    Church ||--o{ Meeting : "has (Meeting.ChurchId)"
    Church ||--o{ Member : "ChurchId"
    Church ||--o{ Servant : "ChurchId"
    Church |o--o| Servant : "PastorId (Restrict)"

    Meeting ||--o{ Classroom : "MeetingId"
    Meeting ||--o{ Member : "MeetingId"
    Meeting ||--o{ Servant : "MeetingId"
    Meeting |o--o| Servant : "LeaderServantId (Restrict)"
    Meeting ||--o{ AttendanceSession : "MeetingId (Restrict)"
    Meeting ||--o{ AttendanceCriterion : "MeetingId (Restrict)"
    Meeting ||--o{ MeetingAllMembersViewer : "Cascade"
    Servant ||--o{ MeetingAllMembersViewer : "Cascade"

    Classroom ||--o{ Member : "ClassroomId nullable (Restrict)"
    Classroom |o--o| Servant : "LeaderServantId (Restrict)"
    Classroom ||--o{ ClassroomServant : "ClassroomId"
    Servant ||--o{ ClassroomServant : "ServantId"
    Classroom ||--o{ AttendanceSession : "ClassroomId nullable (Restrict)"

    ApplicationUser ||--o| Servant : "ApplicationUserId unique (Cascade)"
    ApplicationUser ||--o{ AccountDeletionRequest : "UserId (Cascade)"

    Member ||--o{ MemberContact : "PhoneNumbers (Cascade)"
    MemberContact ||--o{ PhoneCall : "CallsHistory (Cascade)"

    AttendanceSession ||--o{ AttendanceRecord : "Records"
    Member ||--o{ AttendanceRecord : "AttendanceHistory"
    AttendanceRecord ||--o{ AttendanceCriterionResult : "Cascade"
    AttendanceCriterion ||--o{ AttendanceCriterionResult : "Restrict"

    Member ||--o{ ExamResult : "NoAction"
    Meeting ||--o{ ExamResult : "Restrict"
```

### Key entities

| Entity | Notes |
|--------|-------|
| `Church` (`Church.DAL.Models.Church`, alias `ChurchModel` in `ChurchAliases.cs`) | Tenant root. `PublicId` (max 16, unique) is the join code. `SupportedLanguages` (default `"en,ar"`), `DefaultLanguage`, `IsCustomizationLanguagesConfigured`. |
| `Meeting` | `PublicId` (unique), `Weekly_appointment` (`TimeOnly`), `DayOfWeek`, `HasClassrooms`, `MemberViewMode` (`AssignedOnly` / `AllAndAssigned`). |
| `Classroom` | Belongs to a meeting. `AgeOfMembers`, `NumberOfDisplineMembers`. |
| `ClassroomServant` | Many-to-many link Servant ↔ Classroom. Composite key (`ServantId`, `ClassroomId`). |
| `MeetingAllMembersViewer` | Servants allowed to see *all* members of a meeting (when `MemberViewMode = AllAndAssigned`). Composite key (`MeetingId`, `ServantId`). |
| `Member` | Names `Name1..3`, computed `FullName`, dates, `TotalNumberOfDaysAttended`, `LastAttendanceDate`, `BrothersNames` and `Notes` stored as `List<string>`, image fields. |
| `Servant` | Profile of a login user. One-to-one with `ApplicationUser` (unique index on `ApplicationUserId`). |
| `ApplicationUser` | Identity user. Login is by `PhoneNumber` (unique filtered index). `UserName` index is **not** unique. Holds `ChurchId`, `MeetingId`, `IsApproved`, `RegistrationStatus` (Pending / Approved / Rejected), requested church/meeting/role, approval audit fields, `PreferredLanguage`. |
| `AttendanceSession` | `MeetingId` required, `ClassroomId` optional (null = meeting-level attendance), `CreatedAt` (`DateOnly`). |
| `AttendanceRecord` | Unique (`AttendanceSessionId`, `MemberId`). `Status` (Present / Absent / Late / Excused). Legacy columns `MadeHomeWork`, `HasTools` are still dual-written. |
| `AttendanceCriterion` | Per-meeting yes/no criteria. Soft delete `IsDeleted`; unique (`MeetingId`, `Name`) filtered to non-deleted rows. |
| `AttendanceCriterionResult` | Value per record and criterion, with display-name snapshots so history survives renames. |
| `Exam`, `ExamResult` | Exams per member. |
| `SpiritualCurriculum`, `Tool` | Have DbSets but no feature uses them (**appears unused**). |
| `AccountDeletionRequest` | Email-confirmed deletion requests. `Guid` key, unique `TokenHash`, status, timestamps, request IP. |

## Extensibility ER diagram (custom fields, custom features, optional modules)

```mermaid
erDiagram
    CustomFieldDefinition ||--o{ CustomFieldOption : "Options (Cascade)"
    CustomFieldDefinition ||--o{ CustomFieldValue : "Values (Restrict)"

    CustomFeature ||--o{ CustomEntity : "Entities (Cascade)"
    CustomEntity ||--o{ CustomEntityField : "Fields (Cascade)"
    CustomEntity ||--o{ CustomEntityPermission : "Permissions (Cascade)"
    CustomEntity ||--o{ CustomEntityRecord : "Records (Cascade)"
    CustomEntityField ||--o{ CustomEntityFieldOption : "Options (Cascade)"
    CustomEntityField }o--o| CustomEntity : "TargetEntityId (Restrict)"
    CustomEntityField ||--o{ CustomEntityRecordReference : "References (Restrict)"
    CustomEntityRecord ||--o{ CustomEntityRecordReference : "References (Cascade)"
    CustomEntityRecordReference }o--o| CustomEntityRecord : "TargetRecordId (Restrict)"
    CustomEntityRecordReference }o--o| Member : "TargetMemberId (Restrict)"
    CustomEntityRecordReference }o--o| Servant : "TargetServantId (Restrict)"

    Church ||--o{ OrganizationModuleActivation : "ChurchId"
    Church ||--o{ StockItem : "ChurchId"
```

### Custom fields (EAV)

- `CustomFieldDefinition` describes a field for an entity type. `EntityName` is one of
  `Member`, `Classroom`, `Servant`, `Meeting`, `Church`, `StockItem` (`CustomFieldEntityNames`).
  `DataType` is stored as a string: Text, LongText, Number, Decimal, Boolean, Date, DateTime, Json,
  SingleSelect, MultiSelect.
- Built-in columns are also provisioned as definitions (`EntityDefaultFieldProvisioner`,
  `EntityDefaultFieldTemplates`) so the unified form can render built-in and custom fields together.
- `CustomFieldValue` stores one value per (`EntityName`, `EntityId`, `CustomFieldDefinitionId`) — unique index.
  **There is no foreign key from `EntityId` to the real entity table.** Cleaning values is the job of the code
  (for example `MemberRepository.DeleteWithDependenciesAsync`, `StockItemRepository.DeleteAsync`).

**Why EAV:** churches want different extra fields. EAV avoids schema changes per church, at the cost
of weaker integrity and harder queries.

### Custom features

A custom feature is a small user-defined app: entities (like tables), fields (17 field types as strings),
role permissions (`CanCreate`, `CanRead`, `CanUpdate`, `CanDelete`), and records. Record data is stored as JSON
in `CustomEntityRecord.DataJson`. Links between records, members and servants are real rows in
`CustomEntityRecordReference` so references can be validated and cleaned.

### Optional modules

- `OrganizationModuleActivation` stores whether a module (`ModuleId`, today only `"stock"`) is enabled, either
  church-wide (`MeetingId = null`) or for one meeting. A meeting row overrides the church row.
- `StockItem` stores the inventory. A check constraint keeps `Amount >= 0`.

## Delete behavior summary

| Relationship | Behavior | Why it matters |
|--------------|----------|----------------|
| Member → MemberContact → PhoneCall | Cascade | Deleting a member removes contacts and call logs. |
| Member → AttendanceRecord, ExamResult, CustomFieldValue | Not cascaded | `MemberRepository.DeleteWithDependenciesAsync` deletes them first with `ExecuteDeleteAsync` + `IgnoreQueryFilters`. |
| Classroom → Member | Restrict | A classroom with members cannot be deleted until members move. |
| Meeting → AttendanceSession / AttendanceCriterion | Restrict | Meetings with history cannot be deleted directly. |
| ApplicationUser → Servant | Cascade | Deleting a login deletes its servant profile. |
| Church → Pastor, Meeting/Classroom → LeaderServant | Restrict | A servant who is a leader cannot be deleted while assigned. |
| CustomFeature → entities → fields/permissions/records | Cascade | Deleting a feature removes everything inside it. |

## Migrations

```mermaid
flowchart LR
    A["Change entity or Configuration"] --> B["dotnet ef migrations add Name"]
    B --> C["Review generated migration and snapshot"]
    C --> D["Commit"]
    D --> E["Deploy API"]
    E --> F["Startup: MigrationRunner.MigrateAsync"]
    F --> G["Startup: schema repair classes"]
```

Facts from the code:

- Migrations run **automatically at API startup** (`DatabaseBootstrap.ApplyMigrationsAndRepairSchemaAsync`).
- `PendingModelChangesWarning` is **ignored** in `DatabaseServiceCollectionExtensions.cs`. Some migrations were written
  by hand and the model snapshot can be behind the model. `Church.Tests/ModelSnapshotSyncTests.cs` documents this.
- Startup **schema repair** classes in `Church.API/Infrastructure/Database/` (`PublicIdSchemaRepair`,
  `RegistrationSchemaRepair`, `CustomFieldSchemaRepair`, `IdentitySchemaRepair`, `ConstraintSchemaRepair`) fix columns,
  indexes and data that migrations did not reliably create. They run every startup and should be idempotent.
- `Church.DAL/Scripts/` contains SQL scripts for running changes by hand in the hosting panel when your PC cannot reach the database.
- `dotnet-ef` 10.0.11 is pinned in `.config/dotnet-tools.json`.

Commands are in [11 — Developer Guide](11-developer-guide.md#task-3-add-a-database-column-and-migration).

> **Risk:** because the snapshot can drift, `dotnet ef migrations add` may generate unexpected
> operations (re-creating things that already exist). Always read the generated migration before committing.

## Indexes worth knowing

- `ChurchId` index on every `ChurchEntity` (added in `ApplyChurchIdIndexes`).
- Unique: `Church.PublicId`, `Meeting.PublicId`, `Servant.ApplicationUserId`, `ApplicationUser.PhoneNumber` (filtered),
  (`AttendanceSessionId`, `MemberId`), (`AttendanceRecordId`, `AttendanceCriterionId`),
  (`EntityName`, `Name`, `ChurchId`, `MeetingId`) for custom field definitions,
  (`EntityName`, `EntityId`, `CustomFieldDefinitionId`) for custom field values,
  `AccountDeletionRequest.TokenHash`.

## What to read next

- [06 — Multi-Tenant Architecture](06-multi-tenancy.md)
