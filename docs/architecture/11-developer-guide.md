# 11 — Developer Guide

Step-by-step recipes for common tasks. Commands are PowerShell from the repository root unless stated.
Each command is explained. Commands marked **(inferred)** follow standard tooling but are not scripted anywhere in the repo.

## Prerequisites

| Tool | Version | Check |
|------|---------|-------|
| .NET SDK | 10.x | `dotnet --version` |
| Flutter SDK | Dart >= 3.10 (Flutter >= 3.38) | `flutter --version` |
| SQL Server | Any reachable instance (local SQL Express/LocalDB works for development **(inferred)**) | — |
| Firebase CLI | Only for web deploys | `firebase --version` |
| Azure CLI | Only for production diagnostics | `az --version` |

---

## Task 1: Set up the backend locally

1. Restore local .NET tools (installs the pinned `dotnet-ef` 10.0.11 from `.config/dotnet-tools.json`):

   ```powershell
   dotnet tool restore
   ```

2. Restore packages for the whole solution:

   ```powershell
   dotnet restore Church.sln
   ```

3. Create your local settings file. The example only contains the connection string key:

   ```powershell
   Copy-Item Church.API/appsettings.Development.json.example Church.API/appsettings.Development.json
   ```

4. Edit `Church.API/appsettings.Development.json` and set **both**:
   - `ConnectionStrings:cs` — your SQL Server connection string.
   - `SecretKey` — any random string of at least 32 characters. **The example file does not include this key, and the API refuses to start without it.**

   This file is gitignored. Never commit it.

5. Build to confirm everything compiles:

   ```powershell
   dotnet build Church.sln
   ```

## Task 2: Run the API and open Swagger

```powershell
dotnet run --project Church.API --launch-profile http
```

- `--launch-profile http` uses `Church.API/Properties/launchSettings.json`: `ASPNETCORE_ENVIRONMENT=Development`,
  listening on `http://0.0.0.0:5000` (reachable from emulators and phones on your network).
- On start, the API listens immediately, then runs migrations, schema repair and role seeding in the background.
  Until that finishes, `/api/*` returns 503 `DATABASE_UNAVAILABLE`. Watch the console for
  `Database initialization succeeded`.
- Open `http://localhost:5000/swagger`. Call `POST /api/account/login`, copy the `token`, click **Authorize** and enter `Bearer <token>`.
- In Development, CORS allows any origin.

`Church.API/Church.http` can also be used from Visual Studio / Rider to send requests.

## Task 3: Add a database column and migration

Example: add `Notes` to `StockItem`.

1. Add the property in `Church.DAL/Models/OptionalModules/StockItem.cs`.
2. If it needs a length, index or constraint, configure it in `Church.DAL/Configurations/OptionalModuleConfiguration.cs`.
3. Create the migration:

   ```powershell
   dotnet ef migrations add AddStockItemNotes --project Church.DAL --startup-project Church.API
   ```

   - `--project Church.DAL` — where migrations live (the migrations assembly is `Church.DAL`).
   - `--startup-project Church.API` — used to load configuration. The design-time factory `ProgramContextFactory` reads
     `Church.API/appsettings.json` and `appsettings.{ASPNETCORE_ENVIRONMENT}.json`.

4. **Open the generated file in `Church.DAL/Migrations/` and read it.** Because the snapshot has drifted before
   (see [04](04-database-architecture.md#migrations)), it may contain unrelated operations. Remove anything you did not intend.
5. Apply it locally:

   ```powershell
   $env:ASPNETCORE_ENVIRONMENT = "Development"
   dotnet ef database update --project Church.DAL --startup-project Church.API
   ```

   Or just run the API: migrations are applied automatically at startup.
6. Update DTOs, manager mapping and the Flutter model (see Task 12).

## Task 4: Apply migrations when you cannot reach the database

The hosted SQL server often blocks home IPs (error 10060). Options from `Church.DAL/Scripts/README-Migrations.md`:

- **A.** Generate an idempotent SQL script and run it in the hosting panel **(inferred command)**:

  ```powershell
  dotnet ef migrations script --idempotent --project Church.DAL --startup-project Church.API -o migration.sql
  ```

  `--idempotent` makes the script safe to run on a database that already has some migrations.
  Do not commit `migration.sql` unless it belongs in `Church.DAL/Scripts/`.
- **B.** Deploy the API; it migrates on startup.
- **C.** Run `dotnet ef database update` only if your IP is allowed.

## Task 5: Add an endpoint to an existing feature

Example: `GET /api/stock-items/low?threshold=5`.

1. **Repository** — add to `IStockItemRepository` and `StockItemRepository`:

   ```csharp
   public async Task<IReadOnlyList<StockItem>> GetLowAsync(int threshold) =>
       await _context.StockItems.AsNoTracking()
           .Where(i => i.Amount <= threshold)
           .OrderBy(i => i.Amount)
           .ToListAsync();
   ```

   No `ChurchId` condition: the tenant filter adds it.
2. **Manager** — add to `IStockItemManager` and `StockItemManager`, starting with `await EnsureStockEnabledAsync();`,
   validating `threshold`, and mapping with `ToDto`.
3. **Controller** — add to `StockItemController`:

   ```csharp
   [HttpGet("low")]
   public async Task<ActionResult<IReadOnlyList<StockItemReadDto>>> GetLow([FromQuery] int threshold = 5)
       => Ok(await _manager.GetLowAsync(threshold));
   ```

   The class-level `[Authorize(Policy = OptionalModulePolicies.UseStock)]` already applies.
4. Run the API and test in Swagger.
5. Add a test in `Church.Tests/StockItemManagerTests.cs` (Task 9).

## Task 6: Add a new tenant-owned feature (backend)

Follow [12 — New feature workflow](12-feature-walkthroughs.md#reusable-workflow-for-a-new-feature). Short version:

1. Entity in `Church.DAL/Models/...` inheriting `ChurchEntity`.
2. `DbSet<T>` in `ProgramContext`; configuration class in `Church.DAL/Configurations`.
3. If rows can be church-wide (`MeetingId = null`), add an explicit `HasQueryFilter` **after** the generic loop in `ApplyTenantQueryFilters` (copy the `StockItem` one).
4. Migration (Task 3).
5. `IXxxRepository` + `XxxRepository`, register in `AddRepositoryServices`.
6. DTOs in `Church.BLL/DTOS/...`; `IXxxManager` + `XxxManager`, register in `AddManagerServices`.
7. `XxxController` in `Church.API/Controllers`.
8. Tests, including a cross-church isolation test.

Registration happens in `Church.API/Infrastructure/DependencyInjection/ApplicationServiceCollectionExtensions.cs`:

```csharp
services.AddScoped<IXxxRepository, XxxRepository>();   // in AddRepositoryServices
services.AddScoped<IXxxManager, XxxManager>();         // in AddManagerServices
```

## Task 7: Add a permission

- **Role check on an endpoint:** `[Authorize(Roles = "Admin,SuperAdmin")]` on the action.
- **Reusable policy:** add a constant in `Church.BLL/Authorization/` (like `OptionalModulePolicies`), register it in
  `AuthorizationServiceCollectionExtensions.cs` with `options.AddPolicy(...)`, and use `[Authorize(Policy = ...)]`.
- **Ownership check:** in the manager (for example "this classroom belongs to the caller's meeting").
  Prefer throwing an exception that maps to **403** if you introduce one; today the code uses `UnauthorizedAccessException` (401) — see [13](13-architecture-decisions-and-technical-debt.md).
- **UI:** add a helper in `lib/features/auth/utils/auth_role_utils.dart` to hide buttons. This is cosmetic only.

## Task 8: Add a cached read safely

1. Only cache when it is measurably needed.
2. Get the context; skip the cache if it is missing:

   ```csharp
   var ctx = _cacheContext.TryGet();
   if (ctx is null || string.IsNullOrWhiteSpace(ctx.Role))
       return await LoadAsync();
   ```

3. Build a key that includes **every** dimension the result depends on. For scoped data include the meeting
   (as `ServantManager` does) and, for servants, the user id:

   ```csharp
   var meetingKey = _tenantContext.MeetingId is int mid && mid > 0 ? (object)mid : "all";
   var key = _cacheKeys.TenantRole(ctx.Role!, "my-segment", ("meetingId", meetingKey));
   ```

4. Pick a TTL from `CacheTtls`.
5. On every write, call `await _cache.RemoveTenantSegmentAsync("my-segment", ctx);`.

## Task 9: Write a backend test

1. Add a class in `Church.Tests/` (namespace `Church.Tests`).
2. Copy the Sqlite setup from `ProgramContextTenantFilterTests.CreateAsync` or `StockItemManagerTests`.
3. Seed two churches. Act as church A by setting `tenant.ChurchId = 1`. Assert church B data is invisible.
4. Mock `ICurrentUserContext` with Moq for role checks.
5. Run:

   ```powershell
   dotnet test Church.Tests/Church.Tests.csproj
   dotnet test Church.Tests/Church.Tests.csproj --filter "FullyQualifiedName~StockItemManagerTests"
   ```

   `--filter` runs only matching tests.
6. Optional coverage:

   ```powershell
   dotnet test Church.Tests/Church.Tests.csproj --collect:"XPlat Code Coverage"
   ```

## Task 10: Run the Flutter app against your local API

```powershell
cd Church.Mobile/moble_flutter
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000
```

- `flutter pub get` downloads Dart packages from `pubspec.yaml` / `pubspec.lock`.
- `--dart-define=API_BASE_URL=...` overrides `AppConstants.baseUrl` at compile time. `10.0.2.2` is the host PC as seen from the Android emulator.
  Use `http://127.0.0.1:5000` for the iOS simulator, and your PC's LAN IP for a physical phone.
- Without `--dart-define`, the app talks to **production**.
- For web: `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5000` **(inferred)**.
- VS Code: `.vscode/launch.json` has "Flutter (church_app)" and "— Chrome" configurations (they do not set `API_BASE_URL`).

## Task 11: Add a Flutter screen and route

1. Create `lib/features/<feature>/screens/<name>_screen.dart` as a `ConsumerWidget` or `ConsumerStatefulWidget`.
2. Add a path constant in `AppRoutes` (`lib/core/routing/app_router.dart`).
3. Add a `GoRoute(path: AppRoutes.x, builder: (_, __) => const XScreen())` in `routerProvider`'s `routes` list.
4. Navigate with `context.go(AppRoutes.x)` (replace) or `context.push(AppRoutes.x)` (stack).
5. Protected routes need nothing extra: the global redirect sends users without a token to `/login`.

## Task 12: Add an API call in Flutter

1. Add the path to `lib/core/constants/app_constants.dart`.
2. Add/extend the model in `lib/features/<feature>/models/` with `fromJson` (camelCase keys).
3. Add a repository method wrapped in `apiCall`:

   ```dart
   Future<List<StockItemDto>> getLow(int threshold) => apiCall(() async {
     final res = await _dio.get('${AppConstants.stockItemsEndpoint}/low',
         queryParameters: {'threshold': threshold});
     return (res.data as List).map((e) => StockItemDto.fromJson(e)).toList();
   });
   ```

4. Add a provider that watches the revision counter and `authSessionEpochProvider`.
5. In the screen, `ref.watch(provider).when(data:..., loading:..., error:...)` and show errors with `userFriendlyMessage`.

## Task 13: Add a localized string

1. Open `lib/core/l10n/app_localizations.dart`.
2. Add a getter next to similar ones: `String get lowStock => _t('lowStock');`
3. Add the key to **both** maps inside `_translations`: the `'en'` map (for example `'appTitle': 'My Church'`) and the
   `'ar'` map (`'appTitle': 'كنيستي'`). `_t` falls back to English, then to the key itself, so a missing Arabic entry
   shows English instead of crashing.
4. Use it in widgets: `AppLocalizations.of(context).lowStock`.
5. Run `flutter analyze` to catch typos.

There is no ARB/codegen step; the file is edited by hand.

## Task 14: Upload an image end to end

Server: use `IFileStorage` in the controller (like `StockItemController.UploadImage`):

```csharp
var key = await _fileStorage.SaveImageAsync(image, ct, "stock");
await _manager.UpdateImageAsync(id, key, _fileStorage.GetPublicUrl(key));
```

Client: pick with `image_picker` → `PickedImage` → `FormData.fromMap({'image': picked.toMultipartFile()})` → POST.
Display with `resolveApiImageUrl(dto.imageUrl)`.

Prefer `IFileStorage` for new code; do not copy the direct `wwwroot/images` write in `MemberManager`.

## Task 15: Deploy the API

1. Make sure tests pass locally: `dotnet test Church.Tests/Church.Tests.csproj`.
2. Merge/push to `main`. `.github/workflows/deploy-api.yml` builds, tests, publishes **only** `Church.API`, deploys to
   `mychurchwebapp` and runs smoke tests. You can also start it manually (`workflow_dispatch`) in GitHub Actions.
3. Watch the run in GitHub → Actions. A failing test stops the deploy.
4. If you added a new **secret** setting, add it in Azure Portal → App Service → Environment variables **before** deploying.
   Use `__` for nesting (for example `Smtp__Host`).
5. Check startup logs if the smoke test fails **(inferred command)**:

   ```powershell
   az webapp log tail -g mychurchwebapp_group -n mychurchwebapp
   ```

## Task 16: Build and deploy the Flutter apps

Web **(inferred; no script in the repo)**:

```powershell
cd Church.Mobile/moble_flutter
flutter build web --release
firebase deploy --only hosting
```

- `flutter build web` writes to `build/web`, which `firebase.json` serves.
- `firebase deploy --only hosting` uploads it to project `my-church-e838a` (from `.firebaserc`).
- The production `baseUrl` is the default, so no `--dart-define` is needed.

Android **(inferred)**:

```powershell
flutter build appbundle --release
```

Produces an `.aab` for Google Play. Signing configuration is in `android/` and is not documented here. Bump `version:` in `pubspec.yaml` before each store release.

---

## Troubleshooting

| Symptom | Likely cause | Where to look |
|---------|--------------|---------------|
| API exits at startup: "Missing required configuration value 'SecretKey'" | No `SecretKey` | `appsettings.Development.json` / App Service settings |
| API exits: "Missing required configuration 'Cors:AllowedOrigins'" | Non-Development environment without origins | App settings `Cors__AllowedOrigins__0` |
| `/api/*` returns 503 `DATABASE_UNAVAILABLE` | Database still initializing or unreachable | Console logs: "Database initialization attempt ..." ; SQL firewall |
| `dotnet ef` times out (10060) | Your IP is blocked by the SQL host | Task 4 |
| Flutter Web: every call is a "network error" | CORS origin not allowed | Browser DevTools → Network → OPTIONS request |
| App says "session expired" while logged in | Server threw `UnauthorizedAccessException` (permission or module disabled), or the 7-day token expired | Server logs; log out and in |
| Servant cannot see a newly assigned classroom | `ClassroomIds` are frozen in the JWT | Log out and in |
| Generic "invalid operation" error with no detail | Manager threw `InvalidOperationException`; message is hidden | Server logs |
| Tests do not start on Windows | Smart App Control blocking unsigned DLLs | `TEST_COVERAGE_REPORT.md` |

## What to read next

- [12 — Feature Walkthroughs](12-feature-walkthroughs.md)
