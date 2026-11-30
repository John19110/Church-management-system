# 03 — Business Logic and Repository Pattern

## The pattern

```mermaid
flowchart LR
    C["Controller<br/>Church.API/Controllers"] -->|"IXxxManager"| M["Manager<br/>Church.BLL/Manager/Implementations"]
    M -->|"IXxxRepository"| R["Repository<br/>Church.DAL/Repository/Implementations"]
    M -->|"IUnitOfWork (multi-step writes)"| U["UnitOfWork"]
    M -->|"ICacheService"| CA["MemoryCacheService"]
    M -->|"ITenantContext / ICurrentUserContext"| T["Request context"]
    R --> P["ProgramContext"]
    U --> P
```

Each feature has:

| Piece | Naming | Example |
|-------|--------|---------|
| Controller | `XxxController` | `StockItemController` |
| Manager interface | `Church.BLL/Manager/Interfaces/IXxxManager.cs` | `IStockItemManager` |
| Manager | `Church.BLL/Manager/Implementations/XxxManager.cs` | `StockItemManager` |
| Repository interface | `Church.DAL/Repository/Interfaces/IXxxRepository.cs` | `IStockItemRepository` |
| Repository | `Church.DAL/Repository/Implementations/XxxRepository.cs` | `StockItemRepository` |
| DTOs | `Church.BLL/DTOS/...` | `StockItemCreateDto`, `StockItemReadDto` |

**Why managers exist:** controllers should not know business rules, and repositories should not know
who the user is. The manager is the only place where "who is calling", "is this allowed", and
"what data changes" meet.

**Why interfaces:** they let the DI container swap implementations, and they let tests replace a
repository with a mock (Moq) or a real Sqlite-backed `ProgramContext`.

There is **no CQRS and no MediatR**. Reads and writes go through the same manager.

## What a manager does

A manager method usually follows the same steps. `StockItemManager.CreateAsync` is the cleanest example:

```csharp
public async Task<StockItemReadDto> CreateAsync(StockItemCreateDto dto)
{
    await EnsureStockEnabledAsync();      // 1. feature switched on? (and authenticated)
    EnsureCanManageStock();               // 2. role allowed?
    ValidateWrite(dto.Name, dto.Amount);  // 3. input valid? -> ValidationException

    var item = new StockItem              // 4. build entity
    {
        Name = dto.Name.Trim(),
        Amount = dto.Amount,
        CreatedAtUtc = DateTime.UtcNow,
        CreatedBy = _currentUser.UserId,
        ChurchId = RequireChurchId(),                 // 5. tenant from ITenantContext
        MeetingId = ResolveCreatedMeetingId()         //    null for SuperAdmin = church-wide
    };

    await _repository.AddAsync(item);     // 6. persist
    await _repository.SaveChangesAsync();
    return ToDto(item);                   // 7. map to DTO
}
```

The common steps are:

1. **Authentication / context check.** `ICurrentUserContext.IsAuthenticated`, `ITenantContext.ChurchId`.
2. **Permission check.** Role checks (`IsInRole("Admin")`), and ownership checks such as
   `ChurchManager.EnsureCallerOwnsChurch` or `MemberManager.EnsureCallerCanAccessMeetingAsync`.
3. **Validation.** Throw `ValidationException(Dictionary<string, string[]>)` so the client gets field errors.
4. **Load / change entities** through repositories.
5. **Save.** Either the repository saves, or the manager calls `SaveChangesAsync` / `IUnitOfWork`.
6. **Invalidate cache** when data changed.
7. **Map to DTO.** AutoMapper (`MappingProfile`) in older managers, hand-written `ToDto` in newer ones.

### Managers in the codebase

| Manager | Responsibility |
|---------|----------------|
| `AccountManager` | Login, all registration flows, JWT claims, language preferences |
| `AdminManager` | Meeting admin approvals (pending servants/users, classroom assignment) |
| `SuperAdminManager` | Church-level approvals (pending admins/users) |
| `ChurchManager` | Church settings, languages, pastor |
| `MeetingManager` | Meetings CRUD, visible meetings, meeting servants |
| `ClassroomManager` | Classrooms CRUD, visible classrooms, servant assignments |
| `MemberManager` | Members CRUD, meeting/classroom member lists, images |
| `ServantManager` | Servants CRUD, own profile |
| `AttendanceManager` | Attendance sessions and records |
| `AttendanceCriterionManager` | Configurable attendance criteria per meeting |
| `CustomFieldManager` | Custom field definitions and values |
| `CustomFeatureManager` | Custom features, entities, fields, permissions, records |
| `OptionalModuleManager` | Enable/disable optional modules |
| `StockItemManager` | Stock (inventory) module |
| `UnifiedEntityFormManager` | Schema-driven forms for built-in entities + custom fields |
| `FileManager` | Saves uploaded images to `wwwroot/{folder}` (older file helper) |
| `MemberExcelService` (in `Church.Excel`) | Excel template, preview, import, export |

Other BLL services (in `Church.BLL/Services`): `AccountDeletionService`, `PublicIdResolver`
(+ church/meeting public id services), `UserRegistrationApprovalService`, `CustomFieldValidator`,
`CustomFieldHelper`, `PhoneNumberNormalizer`, `ImageUploadValidator`, `ServantProfileService`
(in `Church.BLL/Application/Servants`).

## What a repository does

Repositories wrap `ProgramContext` queries. They are thin on purpose: no role checks, no HTTP.

`StockItemRepository` shows the typical shapes:

```csharp
public async Task<IReadOnlyList<StockItem>> GetAllAsync(string? search = null)
{
    var query = _context.StockItems.AsNoTracking().AsQueryable();   // read-only: no tracking
    // ... optional search filter ...
    return await query.OrderBy(i => i.Name).ToListAsync();
}

public async Task<int?> TryIncreaseAmountAsync(int id)
{
    var rows = await _context.StockItems
        .Where(i => i.Id == id)
        .ExecuteUpdateAsync(s => s.SetProperty(i => i.Amount, i => i.Amount + 1)); // atomic in SQL
    // ...
}
```

Things to know about repositories:

- **Tenant filters apply automatically.** A repository does not add `Where(x => x.ChurchId == ...)`;
  `ProgramContext` does it (see [06](06-multi-tenancy.md)). `ExecuteUpdateAsync` / `ExecuteDeleteAsync`
  are also filtered.
- **`IgnoreQueryFilters()` is used on purpose** in a few methods: anonymous flows (login, registration by
  PublicId), cascade cleanup (`MemberRepository.DeleteWithDependenciesAsync`, `StockItemRepository.DeleteAsync`),
  and special views (`MemberRepository.GetAllByMeetingForTenantAsync`, `GetByIdIgnoringFiltersAsync`).
  Every one of these must re-check `ChurchId` manually.
- **`AsNoTracking()`** is used for reads that are not modified. Methods that return entities for editing
  (for example `AttendanceRepository.Get`) stay tracked.

### Who calls `SaveChanges`? (inconsistent)

There are two styles in the codebase:

| Style | Examples | Effect |
|-------|----------|--------|
| Repository saves inside the method | `ChurchRepository.AddAsync`, `MemberRepository.AddAsync`, `AttendanceRepository.Take`, `ServantRepository.EnsureServantProfileAsync` | Simple, but several calls in one operation are separate commits unless wrapped in a transaction. |
| Manager saves explicitly | `StockItemRepository.AddAsync` + `_repository.SaveChangesAsync()`, `IUnitOfWork.SaveChangesAsync()` | The manager controls when data is committed. |

Before changing a repository, check which style it uses. Do not assume `AddAsync` saves.

## Unit of Work and transactions

`Church.DAL/Repository/Implementations/UnitOfWork.cs` (in the global namespace) implements `IUnitOfWork`:

```csharp
public Task ExecuteInTransactionAsync(Func<Task> operation)
{
    var strategy = _context.Database.CreateExecutionStrategy();
    return strategy.ExecuteAsync(async () =>
    {
        await ClearTransactionAsync();
        _transaction = await _context.Database.BeginTransactionAsync();
        try
        {
            await operation();
            if (_transaction != null)
                await CommitAsync();
        }
        catch
        {
            await RollbackAsync();
            throw;
        }
    });
}
```

**Why the execution strategy:** SQL Server retry-on-failure is enabled. EF Core does not allow a
user-started transaction outside an execution strategy when retries are on. Wrapping the whole
operation lets EF retry the entire unit if the connection drops.

**Who uses it:** the registration flows in `AccountManager` (create church + user + servant + meeting in one
transaction). Because all repositories share the same scoped `ProgramContext`, the repositories'
internal `SaveChangesAsync` calls happen inside the open transaction.

> Rule: if one user action writes more than one aggregate (for example a church *and* a user),
> use `_unitOfWork.ExecuteInTransactionAsync`.

## Caching

The server cache is in-process memory, shared by all requests on one App Service instance.

| Piece | File | Role |
|-------|------|------|
| `ICacheService` | `Church.BLL/Abstractions/Caching/ICacheService.cs` | `GetOrCreateAsync`, `TryGetAsync`, `SetAsync`, `RemoveAsync`, `RemoveTenantSegmentAsync` |
| `MemoryCacheService` | `Church.API/Infrastructure/Caching/MemoryCacheService.cs` | Singleton. Uses `IMemoryCache`, one in-flight factory per key (stampede protection), tracks keys per tenant for invalidation. |
| `ICacheKeyBuilder` / `TenantAwareCacheKeyBuilder` | `Church.API/Infrastructure/Caching/TenantAwareCacheKeyBuilder.cs` | Builds `tenant:{churchId}[:role:{role}][:user:{userId}]:{segment}:k=v` |
| `ICacheContextAccessor` / `HttpCacheContextAccessor` | `Church.API/Infrastructure/Caching/HttpCacheContextAccessor.cs` | Gives the current tenant/role/user. Returns `null` when there is no `ChurchId`; managers then skip the cache. |
| `CacheTtls` | `Church.BLL/Abstractions/Caching/CacheTtls.cs` | Settings 30 min, Dashboard 5 min, Ministries 15 min, Statistics 2 min, ... |

Typical use (`ChurchManager.GetByIdAsync`):

```csharp
var ctx = _cacheContext.TryGet();
if (ctx is null)
    return await LoadChurchAsync(id);          // never cache without a tenant

var key = _cacheKeys.Tenant("settings", ("churchId", id));
return await _cache.GetOrCreateAsync(key, new CacheEntryOptions(CacheTtls.Settings), ctx,
    _ => LoadChurchAsync(id));
```

Invalidation after writes is by **segment, for the whole church**:

```csharp
await _cache.RemoveTenantSegmentAsync("member-list", ctx);
await _cache.RemoveTenantSegmentAsync("dashboard", ctx);
await _cache.RemoveTenantSegmentAsync("statistics", ctx);
```

`RemoveTenantSegmentAsync` removes every key of that church whose text contains `":" + segment`.

> **Important risk:** most list keys use `Tenant(...)` or `TenantRole(...)` and do **not** include the
> meeting, classroom or user. Two users with the same role but different meetings/classrooms in the
> same church can share a cache entry for up to its TTL. Details and fix in
> [06](06-multi-tenancy.md#cache-and-tenant-isolation) and [13](13-architecture-decisions-and-technical-debt.md).

`StockItemManager` does not cache at all. When adding a new feature, prefer **no cache** unless you
have a measured performance need, and then include every scope dimension in the key.

## AutoMapper vs manual mapping

- `Church.BLL/AutoMapper/MappingProfile.cs` holds maps for older entities (Member, Servant, Classroom, Attendance, ...).
- Newer code (Stock, Church read DTO, custom features) maps by hand. Manual mapping is easier to read
  and does not hide missing fields, so it is the recommended style for new features (**Recommendation**).

## Exceptions as control flow

Managers report problems by throwing. The middleware converts them (full table in [02](02-api-request-lifecycle.md#error-responses)).

| You want the client to see | Throw |
|----------------------------|-------|
| Field validation errors | `ValidationException(new Dictionary<string,string[]>{ ["Field"] = new[]{"msg"} })` |
| "Not found" | `NotFoundException("...")` |
| "Not allowed" | Today the code throws `UnauthorizedAccessException` (becomes **401**). See [13](13-architecture-decisions-and-technical-debt.md) for why this is a problem. |
| Anything with a user-visible message | **Do not** use `InvalidOperationException` or `ArgumentException`; their messages are hidden. |

## What to read next

- [04 — Database Architecture](04-database-architecture.md)
- [06 — Multi-Tenant Architecture](06-multi-tenancy.md)
