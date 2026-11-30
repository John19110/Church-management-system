# 06 — Multi-Tenant Architecture (CRITICAL)

> **Why this document matters most:** many churches share one database. If tenant isolation breaks,
> one church can read or change another church's children, phone numbers and attendance. Read this
> before changing any entity, repository, query, cache key or JWT claim.

## The model

There are three nested levels of isolation:

| Level | Key | Who is limited to it |
|-------|-----|----------------------|
| Church (tenant) | `ChurchId` | Everyone. No user can ever see another church. |
| Meeting | `MeetingId` | `Admin` (and `Servant`, whose token also carries a meeting) |
| Classroom | `ClassroomIds` | `Servant` |

All three come from **JWT claims** issued at login (see [05](05-authentication-authorization.md#jwt-claims)).
Nothing in a request body or query string decides the tenant.

## How the tenant flows through a request

```mermaid
flowchart TD
    L["Login: AccountManager.BuildJwtClaims<br/>ChurchId, MeetingId, ClassroomIds, Scope"] --> T["JWT stored on device"]
    T --> R["Request: Authorization: Bearer ..."]
    R --> A["JwtBearer validates signature + lifetime<br/>OnTokenValidated: user exists, approved, ChurchId unchanged"]
    A --> M["TenantContextPopulationMiddleware<br/>writes TenantContextState (scoped)"]
    M --> B["Managers read ITenantContext<br/>(same scoped instance)"]
    M --> P["ProgramContext reads ITenantContext<br/>global query filters + SaveChanges stamping"]
    P --> SQL["SQL WHERE ChurchId = @tenant ..."]
```

### 1. Middleware: `Church.API/Infrastructure/Tenant/TenantContextPopulationMiddleware.cs`

```csharp
if (int.TryParse(user.FindFirst("ChurchId")?.Value, out var churchId))
    tenant.ChurchId = churchId;

var scopeClaim = user.FindFirst("Scope")?.Value;
if (!string.IsNullOrWhiteSpace(scopeClaim))
    tenant.Scope = scopeClaim;

// ClassroomIds: comma-separated -> List<int>

if (!user.IsInRole("SuperAdmin")
    && int.TryParse(user.FindFirst("MeetingId")?.Value, out var meetingId))
    tenant.MeetingId = meetingId;
```

- Runs **after** `UseAuthentication`/`UseAuthorization`, so `context.User` is populated.
- SuperAdmin never gets a `MeetingId` in the tenant, which is what makes them church-wide.
- Values are also copied into `HttpContext.Items` (legacy readers).

### 2. Scoped state: `Church.DAL/Abstractions`

- `ITenantContext` — read-only: `ChurchId`, `MeetingId`, `Scope`, `ClassroomIds`.
- `TenantContextState` — the mutable implementation the middleware writes to.
- `TenantScopes` — constants `Church`, `Meeting`, `Classroom`.

Both are registered as the **same scoped instance** (`ApplicationServiceCollectionExtensions.cs`), so the
`ProgramContext` created for a request sees exactly what the middleware set.

**Why this lives in the DAL:** `ProgramContext` needs it, and the DAL must not depend on ASP.NET's `HttpContext`.
(An older approach read `HttpContext` directly; the unused `ChurchMiddleware` and `MeetingMiddleware` are leftovers of it.)

### 3. Global query filters: `Church.DAL/DBcontext/ProgramContext.cs`

`OnModelCreating` → `ApplyTenantQueryFilters`. The rules:

**Generic rule for every `ChurchEntity`** (added by reflection through `SetGlobalFilter<T>`):

```csharp
e => CurrentChurchId.HasValue
     && e.ChurchId == CurrentChurchId
     && (!CurrentMeetingId.HasValue || e.MeetingId == CurrentMeetingId)
     && (!IsClassroomScoped || CurrentClassroomIds.Contains(EF.Property<int>(e, "ClassroomId")))
     //  ^ classroom part only when the entity has a ClassroomId property
```

**Special rules** (declared after the loop so they replace the generic one):

| Entity | Rule | Why |
|--------|------|-----|
| `ChurchModel` | `Id == CurrentChurchId` | A church is the tenant itself. |
| `Meeting` | `ChurchId == CurrentChurchId` (**no meeting restriction**) | Meeting is a tenant root, not a `ChurchEntity`. Managers enforce meeting access. |
| `Classroom` | church + meeting + `Id` in `ClassroomIds` when classroom-scoped | Its own key is `Id`, not `ClassroomId`. |
| `CustomFieldDefinition`, `CustomFeature`, `CustomEntity`, `CustomEntityField`, `CustomEntityPermission`, `CustomEntityRecord`, `OrganizationModuleActivation`, `StockItem` | church + (`MeetingId == null` **or** current meeting) | Church-wide items (created by a SuperAdmin) must be visible to meeting users. |
| `MemberContact`, `PhoneCall` | through `Member` (church, meeting, classroom) | Dependents of a filtered parent need their own filter (EF warning 10622). |
| `CustomFieldOption`, `CustomFieldValue` | through `Definition` | Same reason. |
| `AttendanceCriterionResult` | through `AttendanceCriterion` | Same reason. |
| `CustomEntityFieldOption`, `CustomEntityRecordReference` | through `Field` / `Record` | Same reason. |
| `AttendanceSession` | through `Classroom` when `ClassroomId` is set, otherwise through `Meeting` (and hidden from classroom-scoped users) | Sessions can be meeting-level or classroom-level. |

**Fail-closed:** every filter starts with `CurrentChurchId.HasValue &&`. A request with no tenant sees **no**
tenant rows at all. A servant with scope `Classroom` and no classroom ids sees **no** classroom data
(not the whole meeting). Members without a classroom are not visible to classroom-scoped servants.

**Not filtered:** `ApplicationUser` and the other Identity tables, `AccountDeletionRequest`. Code that reads users must
check `ChurchId` itself.

### 4. Automatic stamping on save

`SaveChanges` / `SaveChangesAsync` call `ApplyTenantValues()`:

- For every **Added or Modified** `ChurchEntity` with `ChurchId` null or 0 → set it to the tenant `ChurchId`.
  If there is no tenant `ChurchId`, it **throws** `InvalidOperationException` (prevents orphan rows).
- For every **Added or Modified** `ChurchEntity` with `MeetingId` null or 0 → set it to the tenant `MeetingId` if there is one.

> **Potential risk (from reading the code, not reproduced):** the `MeetingId` stamping also applies to
> **Modified** rows. A church-wide row (`MeetingId = null`, for example a stock item or a custom feature
> created by a SuperAdmin) that is edited by an Admin would get the Admin's `MeetingId` and stop being
> church-wide. Test this before relying on church-wide editable data.

### 5. Defense in depth in managers

Filters are the safety net, but managers still check ownership, because:

- some repositories intentionally bypass filters (see below), and
- the `Meeting` filter is church-wide only.

Examples:

- `ChurchManager.EnsureCallerOwnsChurch(id)` — route id must equal tenant `ChurchId`.
- `MemberManager.EnsureCallerCanAccessMeetingAsync` — SuperAdmin: same church; Admin: own meeting; Servant: own meeting.
- `MemberManager.AddToClassroomAsync` — classroom church must equal the user's church; servant must be assigned.
- `StockItemManager.RequireChurchId()` — explicit tenant on create.

## Where filters are bypassed (`IgnoreQueryFilters`)

Every bypass is a place where a bug can leak data. Current usage (excluding tests and migrations):

| File | Count | Why |
|------|-------|-----|
| `MeetingRepository.cs` | 22 | PublicId lookups for registration, startup repair, and `DeleteWithDependenciesAsync` (deletes a meeting's classrooms, members, exams, tools, stock, ...) |
| `AccountDeletionService.cs` | 14 | Deleting a user's data across tables |
| `ServantRepository.cs` | 12 | Login (`GetProfileByApplicationUserIdAsync` runs before a tenant exists), cleanup |
| `ClassroomRepository.cs` | 12 | Classroom cascade deletes, servant classroom ids at login |
| `MemberRepository.cs` | 8 | Cascade deletes; "all members" viewer mode (`GetAllByMeetingForTenantAsync`, `GetByIdIgnoringFiltersAsync`) |
| `ChurchRepository.cs` | 5 | PublicId and name checks for anonymous registration, startup repair |
| `StockItemRepository.cs` | 1 | Deleting `CustomFieldValues` of a stock item |
| `AuthenticationServiceCollectionExtensions.cs` | 1 | JWT re-check of the user |

Rules for using `IgnoreQueryFilters()`:

1. Only when there is no tenant yet (anonymous flows, startup) **or** for cascade cleanup **of an id that was
   already loaded through a filtered query**.
2. Always add an explicit `ChurchId` condition when a tenant exists. `MemberRepository.GetAllByMeetingForTenantAsync(churchId, meetingId)`
   takes the church id as a parameter for this reason, and `MemberManager.LoadMemberForReadAsync` re-checks
   `unfiltered.ChurchId != _tenantContext.ChurchId`.
3. Write a comment saying why the bypass is safe.

## Cache and tenant isolation

The server cache (`MemoryCacheService`) is shared by all users of the instance. Keys are built by
`TenantAwareCacheKeyBuilder`:

```
tenant:{churchId}[:role:{role}][:user:{userId}]:{segment}:{k=v...}
```

So cached data never crosses **churches**. But many keys do not include the **meeting**, **classroom** or **user**:

| Manager | Key | Problem |
|---------|-----|---------|
| `MemberManager.GetAllAsync` | `TenantRole(role, "member-list", ("scope","all"))` | Admin of meeting A and Admin of meeting B (same church) share one entry. |
| `MemberManager.GetByIdAsync` | `Tenant("members", ("id", id))` | One entry for **all roles** in the church. A member cached by an Admin can be served to a Servant whose classroom filter would have hidden it. |
| `MemberManager.GetSpecificClassroomAsync` | `TenantRole(role, "member-list", ("classroomId", id))` | Mostly safe: classroom existence is checked through filters first. |
| `ClassroomManager.GetVisibleClassrooms` | `TenantRole(role, "dashboard", ("resource","classrooms"), ("meetingId", meetingId))` | Two servants with different classrooms share the list. |
| `MeetingManager.GetMeetingsForSelection`, `GetVisibleMeetings` | `TenantRole(role, "events", ("view", ...))` | The loader returns *the caller's own meeting* for Admin/Servant, but the key has no meeting or user. The first Admin's meeting list is served to every other Admin of the church. |
| `ServantManager` lists | `TenantRole(role, "ministries", ..., ("meetingId", ...))` | **Already fixed:** the key includes the meeting id (see the comment in `ServantManager.cs`). This is the pattern to copy. |
| `AttendanceManager` | `Tenant("attendance", ("sessionId", id))`, `Tenant("statistics", ...)` | Shared across roles and scopes. |

**Status:** Potential cross-meeting / cross-classroom leak **inside one church**, for up to the TTL
(2–30 minutes). Found by reading code; not reproduced at runtime. The query filters do not help here because
the cached result was produced under another user's filters.

**Fix direction (Recommendation):** include `MeetingId`, scope and classroom ids (or the user id for servants)
in every cache key whose data depends on them, or remove caching for scoped lists. See
[13](13-architecture-decisions-and-technical-debt.md).

## Flutter side

- The client never decides the tenant. It only shows/hides UI based on the role decoded from the JWT
  (`auth_role_utils.dart`). This is cosmetic; the server enforces everything.
- Local Hive cache keys are prefixed with `tenant_{churchId}_...` (`lib/core/cache/cache_manager.dart`), and
  `tenant_cache_sync.dart` clears the previous church's entries when `ChurchId` changes.

## Checklist for every change

- [ ] New tenant-owned entity inherits `ChurchEntity` (or gets an explicit filter through its parent).
- [ ] If it has a `ClassroomId` property, the generic filter will classroom-scope it automatically. Make sure that is what you want.
- [ ] If it can be church-wide (`MeetingId = null`), add a special filter like `StockItem`.
- [ ] No `IgnoreQueryFilters()` without an explicit `ChurchId` check and a comment.
- [ ] Manager checks ownership of every id that comes from the route or body.
- [ ] Cache keys include every dimension the data depends on (church, meeting, classroom/user, role) — or no cache.
- [ ] Add a test like `Church.Tests/ProgramContextTenantFilterTests.cs` (`ChurchA_cannot_query_ChurchB_data`) or
  `StockItemManagerTests.ChurchB_cannot_see_ChurchA_stock`.
- [ ] Changes to claims are reflected in both `AccountManager.BuildJwtClaims` and `TenantContextPopulationMiddleware`.

## What to read next

- [13 — Decisions and Technical Debt](13-architecture-decisions-and-technical-debt.md)
- [12 — Feature Walkthroughs](12-feature-walkthroughs.md)
