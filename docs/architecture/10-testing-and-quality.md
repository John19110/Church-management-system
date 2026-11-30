# 10 — Testing and Quality

## Current state (measured 2026-11-30)

Command run:

```powershell
dotnet test Church.Tests/Church.Tests.csproj --collect:"XPlat Code Coverage"
```

| Metric | Result |
|--------|--------|
| Test methods (`[Fact]` / `[Theory]`) | 92 |
| Test cases executed (theories expand) | **106** |
| Passed / failed | **106 / 0** |
| Duration | about 57 s |
| Line coverage, all assemblies | **21.8 %** |
| Branch coverage, all assemblies | 21.8 % |

Coverage per assembly (coverlet, Cobertura):

| Assembly | Line | Branch |
|----------|------|--------|
| `Church.API` | 7.2 % | 5.4 % |
| `Church.BLL` | 28.4 % | 21.4 % |
| `Church.DAL` | 19.1 % | 32.9 % (includes generated migrations, which lowers the line number) |
| `Church.Excel` | 65.6 % | 46.3 % |

The Flutter tests were **not run** for this documentation.

> `TEST_COVERAGE_REPORT.md` (2026-10-03) says tests could not run on that machine because Windows Smart App Control
> blocked unsigned `Church.*.dll` files. On 2026-11-30 they ran successfully on this machine. If you see tests
> hanging or failing to load assemblies on Windows, check Smart App Control first.

## Backend test project

`Church.Tests/Church.Tests.csproj` — xUnit 2.9, Moq 4.20, `Microsoft.EntityFrameworkCore.Sqlite`,
`Microsoft.AspNetCore.Mvc.Testing`, coverlet. References `Church.API`, `Church.BLL`, `Church.Excel`.

### Test style

Most tests build a **real `ProgramContext` on in-memory Sqlite** with a hand-made tenant:

```csharp
var tenant = new TenantContextState { ChurchId = 1 };
var connection = new SqliteConnection("Data Source=:memory:");
await connection.OpenAsync();
var options = new DbContextOptionsBuilder<ProgramContext>().UseSqlite(connection).Options;
var db = new ProgramContext(options, tenant);
await db.Database.EnsureCreatedAsync();
```

**Why Sqlite and not the EF InMemory provider:** Sqlite runs real SQL, so global query filters, unique indexes,
`ExecuteUpdateAsync` and constraints behave much closer to SQL Server.

**Limits:** Sqlite is not SQL Server. SQL Server-specific behavior (filtered index syntax, retry strategy, collation,
`EnableRetryOnFailure` + transactions) is not tested. Migrations are not executed in tests (`EnsureCreated` builds from the model).

### What is covered

| Test file | Tests | Area |
|-----------|-------|------|
| `ProgramContextTenantFilterTests.cs` | 4 | **Tenant filters**: church A cannot see church B, meeting/classroom scope |
| `TenantContextPopulationMiddlewareTests.cs` | 2 | Claims → `TenantContextState` |
| `StockItemManagerTests.cs` | 5 | Stock: tenant isolation, concurrent increments, validation |
| `CustomFieldManagerTests.cs` | 18 | Custom field definitions/values, isolation, type changes. One test name, `Church_entity_value_save_is_broken_EntityExists_gap`, documents a known gap. |
| `CustomFieldValidatorTests.cs` | 8 | Value validation per data type |
| `CustomFeatureManagerTests.cs` | 18 | Custom features lifecycle, permissions, references, limits |
| `MemberExcelServiceTests.cs` | 14 | Excel template, preview, import, export |
| `MemberViewModeQueryTests.cs` | 4 | Meeting "all members" view mode |
| `MeetingAllMembersViewerTests.cs` | 1 | Viewer list |
| `AccountDeletionServiceTests.cs` | 5 | Deletion request / confirm flow |
| `AccountDeletionControllerTests.cs` | 4 | Deletion endpoints |
| `OrganizationLanguagesTests.cs` | 3 | Supported languages parsing |
| `GlobalExceptionMiddlewareTests.cs` | 1 | Error mapping |
| `LoginDtoReflectionTests.cs` | 3 | Login DTO shape |
| `ModelSnapshotSyncTests.cs` | 2 | Documents migration snapshot drift |

### What is **not** covered

High-risk areas without tests:

| Area | Why it matters |
|------|----------------|
| `AccountManager` login and registration | Entry point for every user; claims decide tenant scope |
| JWT `OnTokenValidated` re-check | Revocation of deleted/unapproved users |
| `MemberManager` | Most-used feature, many permission branches |
| `AttendanceManager` | Counters (`TotalNumberOfDaysAttended`) and criteria logic |
| `ClassroomManager`, `MeetingManager`, `ServantManager`, `AdminManager`, `SuperAdminManager` | Approvals and assignments |
| Caching (`MemoryCacheService`, key builder, manager cache keys) | See the cross-meeting cache risk in [06](06-multi-tenancy.md#cache-and-tenant-isolation) |
| Controllers / full HTTP pipeline | `Mvc.Testing` is referenced but no test uses `WebApplicationFactory`. `AccountDeletionControllerTests` tests the controller class directly. |
| Schema repair classes | Run on every production start |

## Flutter tests

12 files in `Church.Mobile/moble_flutter/test/`:

`account_deletion_test.dart`, `api_error_mapping_test.dart`, `app_keyboard_aware_test.dart`, `app_text_field_test.dart`,
`custom_feature_labels_test.dart`, `organization_languages_test.dart`, `picked_image_test.dart`, `settings_ia_test.dart`,
`translated_name_fields_test.dart`, `translated_name_fields_widget_test.dart`, `web_contact_picker_test.dart`, `widget_test.dart`.

They cover error mapping, image handling, some widgets and localization helpers. There are no repository tests with a
mocked Dio, no provider tests, and no routing/redirect tests.

## Quality tools

| Tool | Where | Status |
|------|-------|--------|
| C# nullable reference types | `<Nullable>enable</Nullable>` in all five projects | Warnings only, not errors |
| Dart lints | `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml` | Run `flutter analyze` |
| CI tests | `deploy-api.yml` runs `dotnet test` before every deploy; a failing test blocks the deploy | Active |
| Flutter CI | None | — |
| Code formatting / analyzers in CI | None | — |

## Recommended next tests (Recommendation)

In order of risk:

1. **Cache isolation test:** two Admins of different meetings in the same church call `MeetingManager.GetVisibleMeetings`
   and `MemberManager.GetAllAsync`; assert each sees only their meeting. Expected to fail today.
2. `AccountManager.Login` claims: SuperAdmin has no tenant `MeetingId`, Servant gets `ClassroomIds` and `Scope=Classroom`.
3. `MemberManager.AddToClassroomAsync`: servant not assigned → rejected; admin of another meeting → rejected.
4. `AttendanceManager.EditAttendanceAsync`: status change keeps `TotalNumberOfDaysAttended` correct (documents current behavior).
5. Flutter: `mapDioException` cases for 401 non-`AUTH_FAILED`; router redirect without a token.

How to write them: see [11 — Developer Guide, Task 9](11-developer-guide.md#task-9-write-a-backend-test).

## What to read next

- [11 — Developer Guide](11-developer-guide.md)
