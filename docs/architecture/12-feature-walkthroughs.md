# 12 — Feature Implementation Walkthroughs

Three real features traced end to end, followed by a reusable workflow for building new ones.

- **Stock (inventory)** — the cleanest, newest code. Use it as the template.
- **Member creation** — the most-used feature; shows older patterns and their problems.
- **Attendance** — shows a feature with meeting-level vs classroom-level scope.

---

## Walkthrough 1: Stock (optional module)

### Files

| Layer | File |
|-------|------|
| Flutter screen | `Church.Mobile/moble_flutter/lib/features/optional_module/screens/stock_list_screen.dart`, `stock_item_form_screen.dart` |
| Flutter providers | `.../optional_module/providers/optional_module_providers.dart` |
| Flutter repository | `.../optional_module/repositories/optional_module_repository.dart` (`StockItemRepository`) |
| Flutter models | `.../optional_module/models/optional_module_models.dart` |
| Controller | `Church.API/Controllers/StockItemController.cs` |
| Manager | `Church.BLL/Manager/Implementations/StockItemManager.cs` |
| Module switch | `Church.BLL/Manager/Implementations/OptionalModuleManager.cs`, `Church.BLL/OptionalModules/PredefinedModules.cs` |
| DTOs | `Church.BLL/DTOS/OptionalModules/` (`StockItemReadDto`, `StockItemCreateDto`, `StockItemUpdateDto`, `StockAmountChangeResultDto`) |
| Repository | `Church.DAL/Repository/Implementations/StockItemRepository.cs` |
| Entity | `Church.DAL/Models/OptionalModules/StockItem.cs` |
| Configuration | `Church.DAL/Configurations/OptionalModuleConfiguration.cs` (check constraint `Amount >= 0`) |
| Tenant filter | `ProgramContext.ApplyTenantQueryFilters` (church + church-wide or current meeting) |
| Tests | `Church.Tests/StockItemManagerTests.cs` |

### Step 0: the module must be enabled

Stock is off by default. A SuperAdmin or Admin enables it with `PUT /api/optional-modules/stock/enabled`
(policy `ManageActivation`). `OptionalModuleManager.ResolveIsEnabled` decides:

- user has a meeting → meeting-level activation if it exists, else the church-wide activation, else **disabled**;
- SuperAdmin (no meeting) → church-wide activation only.

Every stock operation starts with `EnsureStockEnabledAsync()`, which throws `UnauthorizedAccessException` (→ 401) when disabled.
The Flutter screen checks `isStockModuleEnabledProvider` first so users normally never hit that.

### Flow: list items

```mermaid
sequenceDiagram
    participant UI as StockListScreen
    participant P as stockItemsProvider(search)
    participant R as StockItemRepository (Dart)
    participant C as StockItemController
    participant M as StockItemManager
    participant OM as OptionalModuleManager
    participant DR as StockItemRepository (C#)
    participant EF as ProgramContext

    UI->>P: ref.watch(stockItemsProvider(_query))
    P->>R: getItems(search)
    R->>C: GET /api/stock-items?search=...
    Note over C: [Authorize(Policy = UseStock)]
    C->>M: GetAllAsync(search)
    M->>OM: EnsureModuleEnabledAsync("stock")
    M->>DR: GetAllAsync(search)
    DR->>EF: StockItems.AsNoTracking().Where(search)
    Note over EF: + ChurchId = tenant AND (MeetingId null OR = tenant meeting)
    EF-->>DR: rows
    DR-->>M: list of StockItem
    M-->>C: list of StockItemReadDto (ToDto)
    C-->>R: 200 JSON
    R-->>P: list of StockItemDto
    P-->>UI: data → ListView
```

### Flow: create an item

1. `stock_item_form_screen.dart` calls `StockItemRepository.createItem(...)` → `POST /api/stock-items` with JSON.
2. `StockItemController.Create` → `StockItemManager.CreateAsync`:
   - `EnsureStockEnabledAsync`, `EnsureCanManageStock`, `ValidateWrite` (name required, amount >= 0 → `ValidationException`).
   - `ChurchId = RequireChurchId()`; `MeetingId = null` for SuperAdmin (church-wide), otherwise the tenant meeting.
   - `CreatedBy = _currentUser.UserId`.
   - `_repository.AddAsync(item)` then `_repository.SaveChangesAsync()`.
3. Controller returns `201 Created` (`CreatedAtAction(nameof(GetById), ...)`).
4. The screen calls `bumpStockItems(ref)`; `stockItemsProvider` refetches.

### Flow: increase / decrease (concurrency-safe)

```csharp
// StockItemRepository.TryDecreaseAmountAsync
var rows = await _context.StockItems
    .Where(i => i.Id == id && i.Amount > 0)
    .ExecuteUpdateAsync(s => s
        .SetProperty(i => i.Amount, i => i.Amount - 1)
        .SetProperty(i => i.UpdatedAtUtc, now));
```

**Why `ExecuteUpdateAsync`:** the change happens in one SQL `UPDATE`, so two users tapping "−" at the same time cannot
lose an update or go below zero. `StockItemManagerTests.Concurrent_increments_do_not_lose_updates` proves this.
`DetachLocalStockItem` removes any tracked copy so the next read is not stale.

On the client, `StockListScreen` updates the number **optimistically** (`_optimisticAmounts`), then replaces it
with the server's value, or rolls back and shows a snackbar on error.

> Retry risk: if the decrease request times out after the server applied it, `DioRetryInterceptor` sends it again
> and the amount decreases twice (see [08](08-frontend-backend-integration.md)).

### Flow: upload an image

`POST /api/stock-items/{id}/image` (multipart field `image`):

```csharp
var key = await _fileStorage.SaveImageAsync(image, ct, "stock");          // wwwroot/uploads/stock/{guid}.ext
await _manager.UpdateImageAsync(id, key, _fileStorage.GetPublicUrl(key)); // stores key + absolute URL
```

The file is saved **before** the item is checked, so an invalid id leaves an orphan file, and the previous image
is not deleted.

### Flow: delete

`StockItemRepository.DeleteAsync` first deletes custom field values for the item (`IgnoreQueryFilters`, filtered by
`EntityName == "StockItem"` and the id), then `ExecuteDeleteAsync` on the item (tenant-filtered). The manager checks
`ExistsAsync` through the filter first, so you cannot delete another church's item.

### What makes Stock a good template

- Manager methods all start with the same guard calls.
- Manual `ToDto` mapping.
- Repository does not save on `AddAsync`; manager decides.
- Atomic updates for counters.
- Church-wide vs meeting-scoped data handled explicitly.
- Tests include cross-church isolation and concurrency.

---

## Walkthrough 2: Member creation

### Files

| Layer | File |
|-------|------|
| Screen | `lib/features/member/screens/member_add_screen.dart` (+ `widgets/member_form.dart`, `utils/member_form_controller.dart`) |
| Repository | `lib/features/member/repositories/members_repository.dart` (`create`, `createForMeeting`) |
| Providers | `lib/features/member/providers/members_providers.dart` |
| Controller | `Church.API/Controllers/MemberController.cs` |
| Manager | `Church.BLL/Manager/Implementations/MemberManager.cs` |
| DTO | `Church.BLL/DTOS/MemberAddDTO.cs` (contains `IFormFile Image`) |
| Mapping | `Church.BLL/AutoMapper/MappingProfile.cs` |
| Repository | `Church.DAL/Repository/Implementations/MemberRepository.cs` |

### Flow

```mermaid
sequenceDiagram
    participant UI as MemberAddScreen
    participant R as MembersRepository (Dart)
    participant C as MemberController
    participant M as MemberManager
    participant UM as UserManager
    participant CR as ClassroomRepository
    participant MR as MeetingRepository
    participant SR as ServantRepository
    participant DR as MemberRepository
    participant FS as Disk wwwroot/images

    UI->>R: create(classroomId, dto, image)
    R->>C: POST /api/classrooms/{id}/members (multipart, PascalCase keys)
    C->>M: AddAsync(dto, classroomId, meetingId?)
    M->>UM: FindByIdAsync(current user)
    M->>CR: GetByIdAsync(classroomId) (tenant-filtered)
    M->>M: classroom.ChurchId == user.ChurchId?
    M->>MR: GetByIdAsync(classroom.MeetingId)
    M->>M: meeting.HasClassrooms must be true
    alt Servant
        M->>SR: EnsureServantProfileAsync (may auto-create profile)
        M->>CR: IsServantAssignedAsync(servant, classroom)
    else Admin
        M->>M: classroom.MeetingId == user.MeetingId?
    end
    M->>FS: MapNewMemberAsync: validate + save image
    M->>DR: AddAsync(member) (saves)
    M->>M: invalidate member-list, dashboard, statistics cache
    M-->>C: new id
    C-->>R: 201 MemberCreatedResponseDto { id, message }
    R-->>UI: id
    UI->>UI: ref.invalidate(membersListProvider...), snackbar, context.pop()
```

For meetings **without** classrooms the client calls `POST /api/meetings/{meetingId}/members` instead, and
`AddToMeetingAsync` requires `HasClassrooms == false`.

### Problems visible in this flow

| Problem | Detail |
|---------|--------|
| Image path | `MapNewMemberAsync` writes to `Path.Combine("wwwroot", "images")` — relative to the **process working directory**, not `IWebHostEnvironment.WebRootPath`. Different from `IFileStorage`. |
| File before DB | The image is written before the database insert. If the insert fails, the file stays. |
| BLL depends on HTTP | `MemberAddDTO.Image` is an `IFormFile`. |
| Error type | Permission failures throw `UnauthorizedAccessException` (401), shown as "session expired". |
| Hidden side effect | A servant without a profile may get one auto-created (`ServantProfileOptions.AutoCreateMissingProfile`). |

These are listed in [13](13-architecture-decisions-and-technical-debt.md). When changing member code, keep the
behavior, but prefer `IFileStorage` and `ValidationException` in new code.

---

## Walkthrough 3: Attendance

### Files

| Layer | File |
|-------|------|
| Screens | `lib/features/attendance/screens/attendance_take_screen.dart`, `attendance_view_screen.dart`, `attendance_history_screen.dart`, `attendance_criteria_screen.dart` |
| Repositories (Dart) | `lib/features/attendance/repositories/attendance_repository.dart`, `attendance_criterion_repository.dart` |
| Controllers | `AttendanceSessionController` (`api/attendance-sessions`), `AttendanceCriterionController` (`api/meetings/{meetingId}/attendance-criteria`) |
| Managers | `AttendanceManager`, `AttendanceCriterionManager` |
| Repositories | `AttendanceRepository`, `AttendanceCriterionRepository` |
| Entities | `AttendanceSession`, `AttendanceRecord`, `AttendanceCriterion`, `AttendanceCriterionResult` |

### Data shape

```mermaid
erDiagram
    AttendanceSession ||--o{ AttendanceRecord : "Records"
    AttendanceRecord ||--o{ AttendanceCriterionResult : "CriterionResults"
    AttendanceCriterion ||--o{ AttendanceCriterionResult : "Results"
    Member ||--o{ AttendanceRecord : "MemberId"
```

A session is either **classroom-level** (`ClassroomId` set, meeting must have classrooms) or **meeting-level**
(`ClassroomId` null, meeting must not have classrooms). `ResolveSessionScopeAsync` enforces this.

### Flow: take attendance

`POST /api/attendance-sessions` → `AttendanceManager.TakeAttendanceAsync`:

1. `ResolveSessionScopeAsync(meetingId, classroomId)` — loads the classroom/meeting through tenant filters (a servant can
   only load assigned classrooms) and validates the `HasClassrooms` rule.
2. `EnsureDefaultsForMeetingAsync` — creates the default criteria (`AttendanceCriterionNames.HasTools` = `"has_tools"`,
   `DidHomework` = `"did_homework"`) if missing.
3. Maps the DTO; `ApplyCriterionResults` validates each criterion result (must be active, no duplicates) and stores
   display-name snapshots. Old clients that send only `HasTools`/`MadeHomeWork` are mapped onto the default criteria, and
   the legacy columns are still written.
4. `AttendanceRepository.Take`: for each non-absent record, loads the member and increments `TotalNumberOfDaysAttended`
   and updates `LastAttendanceDate`; then inserts the session and saves.
5. Invalidates `statistics`, `attendance`, `dashboard` cache segments.

### Flow: edit attendance

`PUT /api/attendance-sessions/{id}` → `EditAttendanceAsync` loads the tracked session, re-resolves scope, removes records not
in the request, updates or adds the others, then saves.

Observations (from code, not reproduced):

- A missing session throws `InvalidOperationException` → client gets **400** with a generic message, not 404.
- Editing does **not** adjust `TotalNumberOfDaysAttended` / `LastAttendanceDate` when a status changes from Present to Absent
  (or back), so these counters can drift from the real records.
- `Take` loads members one by one (N+1 queries).
- Records reference `MemberId` directly; there is no check that the member belongs to the session's classroom (the member lookup
  is tenant-filtered, so cross-church is blocked, but a member from another classroom of the same church/meeting is not explicitly rejected).

---

## Reusable workflow for a new feature

Use this checklist for any new feature (example name: `Event`).

### 1. Decide the scope

| Question | Consequence |
|----------|-------------|
| Belongs to a church? | Inherit `ChurchEntity`. (Almost always yes.) |
| Can it be church-wide **and** meeting-specific? | Add a special filter allowing `MeetingId == null` (copy `StockItem`). |
| Belongs to a classroom? | Add `ClassroomId`; the generic filter will classroom-scope it for servants. |
| Who can read / write? | Pick roles or create a policy in `Church.BLL/Authorization/`. |
| Can it be switched off? | Add it to `PredefinedModules` and call `EnsureModuleEnabledAsync`. |

### 2. Backend

```mermaid
flowchart TD
    A["Entity : ChurchEntity<br/>Church.DAL/Models"] --> B["DbSet + IEntityTypeConfiguration<br/>ProgramContext / Configurations"]
    B --> C["Special query filter if needed<br/>ApplyTenantQueryFilters"]
    C --> D["Migration<br/>dotnet ef migrations add AddEvent"]
    D --> E["IEventRepository + EventRepository<br/>register in AddRepositoryServices"]
    E --> F["DTOs + IEventManager + EventManager<br/>register in AddManagerServices"]
    F --> G["EventController<br/>[Authorize(...)]"]
    G --> H["Tests: CRUD + ChurchA_cannot_see_ChurchB"]
```

Manager template (based on `StockItemManager`):

```csharp
public async Task<EventReadDto> CreateAsync(EventCreateDto dto)
{
    EnsureAuthenticated();                 // _currentUser.IsAuthenticated
    EnsureCanManage();                     // role check
    Validate(dto);                         // throw ValidationException(dict)

    var entity = new Event
    {
        Name = dto.Name.Trim(),
        ChurchId = _tenantContext.ChurchId ?? throw new UnauthorizedAccessException("Church context is required."),
        MeetingId = _currentUser.IsInRole("SuperAdmin") ? null : _tenantContext.MeetingId
    };

    await _repository.AddAsync(entity);
    await _repository.SaveChangesAsync();
    return ToDto(entity);
}
```

### 3. Flutter

1. `lib/features/event/models/event_models.dart` — DTO with `fromJson`.
2. `lib/core/constants/app_constants.dart` — `eventsEndpoint`.
3. `lib/features/event/repositories/event_repository.dart` — methods wrapped in `apiCall`.
4. `lib/features/event/providers/event_providers.dart` — repository provider, revision counter, `FutureProvider` watching
   the counter and `authSessionEpochProvider`.
5. `lib/features/event/screens/...` — `ConsumerWidget`s; show errors with `userFriendlyMessage`.
6. Route in `AppRoutes` + `GoRoute` in `app_router.dart`.
7. Strings in `app_localizations.dart` (en + ar).
8. Role-based UI helper in `auth_role_utils.dart` if needed.

### 4. Before merging

- [ ] Tenant checklist in [06](06-multi-tenancy.md#checklist-for-every-change).
- [ ] `dotnet test Church.Tests/Church.Tests.csproj` passes.
- [ ] `flutter analyze` and `flutter test` pass.
- [ ] Migration reviewed.
- [ ] No secrets added to any file.

## What to read next

- [13 — Decisions and Technical Debt](13-architecture-decisions-and-technical-debt.md)
