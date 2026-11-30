# 13 — Architecture Decisions and Technical Debt

This document has four parts:

1. **Decisions** — choices visible in the code, with the likely reason. Reasons are inferred from code and comments.
2. **Confirmed issues** — problems you can see by reading the code. Each has a file reference.
3. **Potential risks** — problems that follow from the code but were **not reproduced** at runtime.
4. **Recommendations** — suggested changes, in priority order. None of them exist yet.

---

## 1. Architecture decisions

| # | Decision | Why (inferred) | Trade-off |
|---|----------|----------------|-----------|
| D1 | Layered Controller → Manager → Repository → `ProgramContext`, no CQRS/MediatR | Simple to learn; one place per rule | Managers grow large (`AccountManager` ~930 lines, `MemberManager` ~740) |
| D2 | Shared database, tenant column (`ChurchId`) + EF global query filters | One database for all churches is cheap on shared hosting | Isolation depends on every query going through filters |
| D3 | Tenant from JWT claims only, written to scoped `TenantContextState` | Client cannot choose a tenant; DAL stays independent of `HttpContext` | Claims are frozen for the token lifetime |
| D4 | Fail-closed filters (`CurrentChurchId.HasValue && ...`) | A bug that loses the tenant shows nothing instead of everything | Anonymous flows must explicitly `IgnoreQueryFilters` |
| D5 | Re-check the user in the DB on every authenticated request | Deleted/unapproved users and church moves take effect immediately | One extra query per request; roles/classrooms still not re-checked |
| D6 | 7-day JWT, no refresh token | Simple mobile UX on unreliable networks | Long window for stale roles; no server logout |
| D7 | Login by phone number, user names not unique | Target users identify by phone | Custom `ApplicationUserValidator` needed |
| D8 | Start Kestrel before migrations; DB startup gate returns 503 | Azure health probes vs slow remote SQL | API is "up" but unusable for a while after start |
| D9 | Migrations + schema repair at startup | No separate migration pipeline; IP-blocked SQL host | Startup is slower; repair code must stay idempotent; snapshot drift is tolerated (`PendingModelChangesWarning` ignored) |
| D10 | EAV custom fields + JSON custom feature records | Each church customizes without schema changes | Weaker integrity (no FK from `EntityId`), harder reporting |
| D11 | In-memory cache (`MemoryCacheService`) behind `ICacheService` | Cheap; abstraction allows Redis later | Single instance only; key design must carry scope (see R1) |
| D12 | Local disk file storage behind `IFileStorage` | No extra cloud service | Not shared across instances; deploy cleaning risk (R5) |
| D13 | Hand-written localization map | No codegen step | 2,850-line file; no compile-time check of missing keys |
| D14 | Riverpod without codegen, "revision counter" refresh pattern | Avoids build_runner | Repetitive boilerplate |
| D15 | Publish only `Church.API` and verify the package in CI | A previous multi-runtimeconfig package started the wrong DLL | — |

---

## 2. Confirmed issues (from reading the code)

### Security / correctness

| # | Issue | Where | Impact |
|---|-------|-------|--------|
| C1 | Many cache keys omit meeting / classroom / user. `MeetingManager.GetVisibleMeetings` and `GetMeetingsForSelection` load the **caller's** meeting but cache under `TenantRole(role, "events", ...)`. `MemberManager.GetAllAsync` uses `("scope","all")`; `MemberManager.GetByIdAsync` uses `Tenant("members", id)` for all roles. `ClassroomManager.GetVisibleClassrooms` keys only by role + meeting id parameter. | `Church.BLL/Manager/Implementations/MeetingManager.cs`, `MemberManager.cs`, `ClassroomManager.cs`, `AttendanceManager.cs` | Users of the same role in the same church can be served each other's results until the TTL expires. `ServantManager` already fixed this pattern (comment in the file). |
| C2 | `UseHsts()` is inside `if (!app.Environment.IsProduction())` | `Church.API/Infrastructure/DependencyInjection/WebApplicationExtensions.cs` | HSTS is sent in development but **not** in production. Looks inverted. |
| C3 | Roles, `MeetingId`, `ClassroomIds` are not re-validated after login | `AuthenticationServiceCollectionExtensions.ValidateAccountStillAuthorizedAsync` (checks only existence, approval, ChurchId) | Demotion or classroom reassignment takes up to 7 days to apply (until re-login). The code comment mentions "demotion" but the code does not check it. |
| C4 | When SMTP is not configured, the full email body (with the deletion confirmation link) is logged | `Church.API/Infrastructure/Email/SmtpEmailSender.cs` | Anyone with log access could confirm an account deletion. |
| C5 | Static files under `/uploads` and `/images` are public with `Access-Control-Allow-Origin: *` | `WebApplicationExtensions.cs` | Member photos (children) are reachable by anyone with the URL. GUID names make guessing hard, but there is no access control. |
| C6 | JWT issuer and audience are not validated | `AuthenticationServiceCollectionExtensions.cs` | Acceptable with a unique secret; becomes a risk if the same `SecretKey` is reused elsewhere. |

### Error handling / integration

| # | Issue | Where | Impact |
|---|-------|-------|--------|
| C7 | Permission denials use `UnauthorizedAccessException` → **401** | Managers (`MemberManager`, `StockItemManager`, `OptionalModuleManager.EnsureModuleEnabledAsync`, ...) + `GlobalExceptionMiddleware` | Flutter shows "session expired" for "not allowed" and "module disabled". Should be 403. |
| C8 | `InvalidOperationException` / `ArgumentException` messages are replaced by a generic message | `GlobalExceptionMiddleware.MapException` | Business messages thrown with these types never reach the user. |
| C9 | `EditAttendanceAsync` throws `InvalidOperationException` for a missing session | `AttendanceManager.cs` | Client gets 400 generic instead of 404. |
| C10 | No global 401 handling in Flutter; router only checks that a token exists | `lib/core/api/dio_client.dart`, `lib/core/routing/app_router.dart` | Expired sessions are not sent back to login. |
| C11 | Unmapped custom exceptions: `MeetingAlreadyExistsException`, `ProfileNotCompletedException`, `ServantAlreayAssigned` | `Church.BLL/Exceptions/` | If ever thrown → 500. Currently unused. |

### Data / consistency

| # | Issue | Where | Impact |
|---|-------|-------|--------|
| C12 | Three different image storage mechanisms | `LocalFileStorage` (`uploads/`, absolute URL from request host), `FileManager` (`{webRoot}/{folder}`, relative URL), `MemberManager.MapNewMemberAsync` (relative path `wwwroot/images`) | Confusing; `MemberManager`'s path depends on the process working directory. |
| C13 | Files written before the DB operation; old images not deleted | `MemberManager.MapNewMemberAsync`, `StockItemController.UploadImage` | Orphan files accumulate. |
| C14 | Attendance edits don't recompute `TotalNumberOfDaysAttended` / `LastAttendanceDate` | `AttendanceManager.UpdateAttendanceRecords`, `AttendanceRepository.Take` | Counters drift from records. |
| C15 | Inconsistent save responsibility (some repositories save in `AddAsync`, some don't) | e.g. `ChurchRepository.AddAsync` vs `StockItemRepository.AddAsync` | Easy to double-save or forget to save. |
| C16 | `ChurchRepository.GetByIdAsync` includes `Members`, `Servants`, `Meetings` to read church settings | `Church.DAL/Repository/Implementations/ChurchRepository.cs` | Loads the whole church's people just to show a name; slow as churches grow. |
| C17 | Migration snapshot drift; `PendingModelChangesWarning` suppressed; startup schema repair compensates | `DatabaseServiceCollectionExtensions.cs`, `Infrastructure/Database/*SchemaRepair.cs`, `ModelSnapshotSyncTests.cs` | New migrations can contain surprises; schema truth is split between migrations and repair code. |
| C18 | `CustomFieldValue.EntityId` has no foreign key | `CustomFieldConfiguration.cs` | Orphan values if a delete path forgets cleanup. |

### Layering / code health

| # | Issue | Where |
|---|-------|-------|
| C19 | BLL depends on ASP.NET HTTP types (`IFormFile`) | `MemberAddDTO`, `MemberUpdateDTO`, `ServantAddDTO`, register DTOs, `ImageUploadValidator`, `FileManager` |
| C20 | BLL uses `ProgramContext` directly | `Church.BLL/Services/AccountDeletion/AccountDeletionService.cs` |
| C21 | Dead code | `Church.API/Middlewares/ChurchMiddleware.cs`, `MeetingMiddleware.cs` (not registered); `Church.API/Infrastructure/Caching/CacheDurations.cs` (duplicate of `CacheTtls`); commented-out block in `AccountManager`; role names `Pastor`, `Secretary`, `Member` in `HttpCacheContextAccessor` that do not exist; unused entities `SpiritualCurriculum`, `Tool` |
| C22 | Naming / typos | `PassordsMissMatchException`, `ServantAlreayAssigned`, `NotFoundException..cs`, `ClassroomServant .cs` (space in file name), `RegisterServamtinAddAdmin`, `DateOFthecall`, `NumberOfDisplineMembers`, namespace `ClsssroomDtos`, folder `moble_flutter`, env var `SUN_DAYSCHOOLS_DETAILED_ERRORS` |
| C23 | Mixed namespaces | `Church.Domain` (Member, Servant, Classroom), `Church.DAL.Models`, global namespace (`UnitOfWork`, `FileManager`, `MemberContact`, `ClassroomServant`); `Church.Excel` uses root namespace `Church.BLL.Manager.Implementations` |
| C24 | `appsettings.Development.json.example` lacks `SecretKey` | `Church.API/appsettings.Development.json.example` — new developers' API fails to start |
| C25 | Outdated docs/comments | Root `README.md` says edit `baseUrl` (app uses `--dart-define`) and that cache keys include user segments; `dio_client.dart` comment mentions "Azure SQL Serverless" |
| C26 | FCM half-wired | `AppConstants.deviceTokenEndpoint = ''`; backend has no device-token endpoint or Firebase code |

---

## 3. Potential risks (not reproduced)

| # | Risk | Reasoning | How to verify |
|---|------|-----------|---------------|
| R1 | **Cross-meeting / cross-classroom data exposure through the cache** (C1) | Same key for different scopes | Two Admins of different meetings in one church: call `GET /api/meetings/visible` (or the members list) with A, then B, within 5 min |
| R2 | Editing church-wide rows moves them into a meeting | `ProgramContext.ApplyMeetingId` stamps `MeetingId` on **Modified** `ChurchEntity` rows when it is null. An Admin editing a SuperAdmin-created (church-wide) stock item / custom feature would set its `MeetingId` | Create a stock item as SuperAdmin, edit it as Admin, check `MeetingId` in the DB |
| R3 | Duplicate writes from client retries | `DioRetryInterceptor` retries POST/PUT on `receiveTimeout` | Slow the server (breakpoint) during "take attendance" or stock "−" |
| R4 | Rate limiting shared by all users | Partition by `RemoteIpAddress`, no `UseForwardedHeaders`; behind Azure's front end all clients may share an address | Log `RemoteIpAddress` in production |
| R5 | Deploys delete uploaded images | Uploads live inside the deployed folder; workflow uses `az webapp deploy --clean true` | Upload an image, deploy, check if the URL still works |
| R6 | Attendance records for members outside the session's classroom | `TakeAttendanceAsync` does not check member ↔ classroom; tenant filters only limit to church/meeting(/classroom for servants on reads) | Post a record with a member id from another classroom of the same meeting as an Admin |
| R7 | Classroom-scoped servants and entities without `ClassroomId` | Generic filter scopes only entities that have `ClassroomId`; e.g. `Servant`, `Exam`, custom entities are visible meeting-wide to servants | Review per entity whether meeting-wide visibility is intended |
| R8 | Scale-out breaks cache and files | In-memory cache and local disk are per instance | Only if the App Service plan scales to >1 instance |
| R9 | Startup repair failure on schema changes | Repair classes run raw SQL each start | Test repair classes against a copy of production |

---

## 4. Recommendations (priority order)

### Priority 1 — security and data isolation

1. **Fix cache keys (C1/R1).** Include `MeetingId` (or `"all"`), and for classroom-scoped users the user id or classroom ids,
   in every scoped key — follow `ServantManager`. Or remove caching from scoped lists. Add the cache isolation test from [10](10-testing-and-quality.md#recommended-next-tests-recommendation).
2. **Fix HSTS (C2):** call `UseHsts()` in Production (keep it off in Development).
3. **Stop logging email bodies (C4)** when SMTP is off; log only the recipient domain.
4. **Verify R5** (uploads vs `--clean true`); if confirmed, move uploads outside the deploy folder (for example `/home/data`) or to Blob Storage via `IFileStorage`.
5. **Verify R2**; if confirmed, restrict `ApplyMeetingId` to `Added` entries.

### Priority 2 — correct error semantics

6. Introduce a `ForbiddenException` (→ 403 `FORBIDDEN`) and use it for permission/module denials instead of `UnauthorizedAccessException` (C7).
7. Replace business `InvalidOperationException`s with `ValidationException` / `NotFoundException` (C8, C9).
8. Flutter: on `UnauthorizedException`, clear the token and go to `/login` (C10).
9. Flutter: limit `DioRetryInterceptor` to `GET` (and other idempotent requests) (R3).
10. Re-check roles (or a "security stamp") in `OnTokenValidated`, or shorten token lifetime (C3).

### Priority 3 — consistency

11. Use `IFileStorage` everywhere; remove the direct write in `MemberManager` and retire `FileManager` (C12, C13).
12. Make repositories never save; managers call `SaveChangesAsync` / `IUnitOfWork` (C15).
13. Recompute attendance counters on edit (C14).
14. Add `UseForwardedHeaders` configured for App Service if R4 is confirmed.
15. Add `SecretKey` (placeholder) to `appsettings.Development.json.example` (C24) and update root `README.md` (C25).

### Priority 4 — code health

16. Delete dead code (C21) and fix names (C22) in small, separate PRs.
17. Move `IFormFile` out of BLL DTOs (pass a stream + file name) (C19).
18. Add a CI workflow for Flutter (`flutter analyze`, `flutter test`).
19. Either finish FCM (device-token endpoint + server sender) or remove the registrar stub (C26).
20. Bring the migration snapshot back in sync, then stop suppressing `PendingModelChangesWarning` (C17).

## Undocumented or lightly documented areas

These exist in the code but are only summarized in this documentation set. Read the code directly before changing them:

| Area | Main files |
|------|------------|
| Unified forms (schema-driven forms for built-in + custom fields) | `Church.BLL/Manager/Implementations/UnifiedEntityFormManager.cs`, `Church.BLL/Services/UnifiedForms/*` (`EntityFormSchemaRegistry`, `EntityDefaultFieldProvisioner`, `EntityColumnSyncRegistry`, ...), `lib/features/unified_form/` |
| Custom features internals (field types, permissions, references) | `CustomFeatureManager.cs`, `Church.BLL/Services/CustomFeatures/`, `lib/features/custom_feature/` |
| Custom field validation and provisioning | `CustomFieldManager.cs`, `Church.BLL/Services/CustomFields/`, `CustomFieldValidator` |
| Excel import/export | `Church.Excel/MemberExcelService.cs`, `MemberExcelController.cs`, `lib/features/member/screens/member_excel_screen.dart` |
| Account deletion details | `AccountDeletionService.cs` (~530 lines) |
| Public IDs (join codes) | `PublicIdResolver`, church/meeting public id services, `PublicIdSchemaRepair` |
| Schema repair classes | `Church.API/Infrastructure/Database/*SchemaRepair.cs` |
| Servant profile service | `Church.BLL/Application/Servants/ServantProfileService.cs` |
| Notifications inbox (client) | `lib/core/notifications/notification_inbox_store.dart`, `lib/features/notifications/` |
