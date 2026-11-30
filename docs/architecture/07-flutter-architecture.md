# 07 — Flutter Architecture

All paths in this document are relative to `Church.Mobile/moble_flutter/`.

## Overview

| Item | Value |
|------|-------|
| Package name | `church_app` (`pubspec.yaml`, version `1.0.1+12`) |
| Dart SDK | `>=3.10.0 <4.0.0` |
| Targets | Android, iOS, Web (Firebase Hosting) |
| State management | Riverpod 2 (`flutter_riverpod ^2.6.1`). No code generation is used (no `@riverpod` annotations), even though `riverpod_annotation` is listed. |
| Routing | `go_router ^17.3.0` |
| HTTP | `dio ^5.4.0` |
| Secure storage | `flutter_secure_storage` (JWT) |
| Local cache | `hive` / `hive_flutter` (JSON with TTL) |
| Preferences | `shared_preferences` (theme, locale) |
| Push | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` |
| Media | `image_picker` (+ Android Photo Picker), `permission_handler`, `image`, `file_picker`, `flutter_contacts` |
| Lints | `flutter_lints` (`analysis_options.yaml`) |

## Folder structure

```
lib/
├── main.dart                 # bootstrap + ChurchApp widget
├── firebase_options.dart     # generated, gitignored
├── core/                     # cross-feature infrastructure
│   ├── api/                  # dio_client.dart, dio_retry_interceptor.dart, select_api.dart, selection_service.dart
│   ├── cache/                # cache_manager.dart, local_cache_service.dart, tenant_cache_sync.dart
│   ├── constants/            # app_constants.dart (base URL, all endpoint paths)
│   ├── error/                # app_exception.dart (exception types + API error parsing)
│   ├── l10n/                 # app_localizations.dart (hand-written en/ar strings) + helpers
│   ├── media/                # picked_image.dart, photo picker / camera permission helpers
│   ├── notifications/        # notification_service.dart, fcm_token_registrar.dart, inbox store, listener
│   ├── providers/            # locale, theme, shared_preferences, cache providers
│   ├── routing/              # app_router.dart (AppRoutes + GoRouter)
│   ├── startup/              # splash + deferred startup helpers
│   ├── storage/              # token_storage.dart
│   ├── theme/                # colors, dimensions, AppTheme
│   └── utils/                # api_image_url.dart, member_image_url.dart
├── features/                 # one folder per business feature
│   └── <feature>/
│       ├── models/           # DTO classes with fromJson / toJson
│       ├── providers/        # Riverpod providers
│       ├── repositories/     # API calls through Dio
│       ├── screens/          # pages (routes)
│       ├── widgets/          # feature-specific widgets
│       └── utils/            # feature helpers
└── shared/widgets/           # reusable UI widgets (21 files)
```

Feature folders (Dart file count): `admin` (7), `attendance` (9), `auth` (14), `church` (1), `classroom` (7),
`custom_feature` (16), `custom_field` (17), `dashboard` (1), `landing` (3), `meeting` (6), `member` (29),
`notifications` (3), `optional_module` (7), `servant` (14), `settings` (8), `super_admin` (6), `unified_form` (14).

**Why feature-first folders:** each feature can be read and changed in one place. `core/` holds things every feature needs.

## Layers inside a feature

```mermaid
flowchart LR
    S["Screen<br/>ConsumerWidget / ConsumerStatefulWidget"] -->|"ref.watch"| P["Providers<br/>FutureProvider, StateProvider"]
    S -->|"ref.read(...).create()"| R["Repository<br/>features/x/repositories"]
    P --> R
    R -->|"apiCall + Dio"| D["dioProvider<br/>core/api/dio_client.dart"]
    R --> C["CacheManager / Hive<br/>(some features)"]
    D --> API["Church.API"]
```

| Layer | Responsibility | Example |
|-------|----------------|---------|
| Screen | Layout, user input, navigation, showing loading/error | `features/optional_module/screens/stock_list_screen.dart` |
| Provider | Holds async data, refetches when dependencies change | `stockItemsProvider` in `optional_module_providers.dart` |
| Repository | One method per API call, JSON ↔ model, error mapping | `StockItemRepository` in `optional_module_repository.dart` |
| Model | Typed DTO with `fromJson` | `StockItemDto` in `optional_module_models.dart` |

## Startup (`lib/main.dart`)

```mermaid
sequenceDiagram
    participant M as main()
    participant TS as TokenStorage
    participant NS as NotificationService
    participant APP as ChurchApp

    M->>M: configureAndroidPhotoPicker()
    M->>M: path URL strategy (web only)
    M->>M: SharedPreferences.getInstance()
    M->>TS: warmCache() (read JWT into memory)
    M->>NS: bootstrap() (Firebase, local notifications)
    M->>APP: runApp(ProviderScope(overrides: sharedPreferencesProvider))
    APP->>APP: restore session, set authStateProvider
    APP->>APP: MaterialApp.router(routerProvider), RTL for Arabic
```

If startup throws, `_StartupErrorApp` is shown instead of a blank screen.

**Why `warmCache`:** the router redirect and the Dio auth interceptor need the token synchronously on every
navigation/request. Reading secure storage each time is slow, so the token is cached in memory.

## State management patterns

The app uses plain Riverpod providers (no generated code):

| Provider type | Used for | Example |
|---------------|----------|---------|
| `Provider` | Singletons (Dio, repositories, router) | `dioProvider`, `authRepositoryProvider`, `routerProvider` |
| `FutureProvider` / `FutureProvider.family` | Loading API data | `currentUserRoleProvider`, `stockItemsProvider(search)` |
| `StateProvider<int>` "revision" / "epoch" counters | Forcing a refetch | `stockItemsRevisionProvider`, `authSessionEpochProvider` |
| `StreamProvider` | Cache-first data streams | members lists (`cacheFirstStream`) |
| `StateNotifierProvider` | Theme and locale (3 uses) | `theme_provider.dart`, `locale_provider.dart` |

### The "revision counter" pattern

Instead of `ref.invalidate`, many features keep an integer that providers watch:

```dart
final stockItemsRevisionProvider = StateProvider<int>((ref) => 0);

void bumpStockItems(WidgetRef ref) {
  ref.read(stockItemsRevisionProvider.notifier).state++;
}

final stockItemsProvider =
    FutureProvider.family<List<StockItemDto>, String>((ref, search) async {
  ref.watch(stockItemsRevisionProvider);
  ref.watch(authSessionEpochProvider);   // refetch after login/logout
  return ref.read(stockItemRepositoryProvider).getItems(search: search);
});
```

After a create/update/delete, the screen calls `bumpStockItems(ref)` and every list refetches. Some older
features (for example members) use `ref.invalidate(...)` instead. Both work.

### `authSessionEpochProvider`

Incremented on login, logout and register. Providers that depend on "who is logged in" watch it, so data from the
previous account is never shown after switching users on the same device.

## Authentication on the client

Files: `features/auth/` and `core/storage/token_storage.dart`.

| Piece | File | Role |
|-------|------|------|
| `AuthRepository` | `features/auth/repositories/auth_repository.dart` | `login` (JSON) saves the token; register calls (multipart `FormData`, PascalCase keys); `logout`; `deleteAccount` |
| `TokenStorage` | `core/storage/token_storage.dart` | JWT in `FlutterSecureStorage` under key `jwt_token`, plus an in-memory copy |
| `AuthRoleUtils` | `features/auth/utils/auth_role_utils.dart` | Decodes the JWT payload **on the device** to read role, `ChurchId`, user id; `routeForRole`; UI permission helpers (`canManageCustomFields`, `canDeleteMeeting`, ...) |
| Auth providers | `features/auth/providers/auth_providers.dart` | `dioProvider`, `authStateProvider`, `authSessionEpochProvider`, `currentUserRoleProvider`, `currentChurchIdProvider`, `currentUserIdProvider`, `whenAuthenticated` |
| `logoutSession` | `features/auth/utils/auth_session.dart` | Clears token and data, bumps the epoch |
| `AccountDataCleaner` | `features/auth/utils/account_data_cleaner.dart` | Clears local data on logout/account deletion |

The client-side permission helpers only hide buttons. **The server is the real authority.**

## Routing (`core/routing/app_router.dart`)

- `AppRoutes` holds every path constant (`/login`, `/super-admin-home`, `/admin-home`, `/classrooms-home`, `/stock`, ...).
- `routerProvider` builds a `GoRouter`. On web, the initial location follows the browser URL; on mobile it is `/login`.
- The global `redirect`:

```dart
if (!hasToken && !onAuthPage) return AppRoutes.login;

if (hasToken) {
  if (NotificationService.instance.takeNotificationsNavigationRequest()) {
    if (loc != AppRoutes.notifications) return AppRoutes.notifications;
  }
  if (onAuthPage) {
    final role = AuthRoleUtils.extractPrimaryRole(token);
    return AuthRoleUtils.routeForRole(role);   // superadmin / admin / servant / dashboard
  }
}
return null;
```

The redirect checks only that a token **exists**, not that it is still valid. An expired token keeps the user inside
the app until an API call fails with 401 (see [08](08-frontend-backend-integration.md)).

## Local cache (Hive)

| Piece | File | Role |
|-------|------|------|
| `LocalCacheService` | `core/cache/local_cache_service.dart` | Hive box `local_cache_v1`; stores JSON with an expiry timestamp; `clearTenant` |
| `CacheManager` | `core/cache/cache_manager.dart` | `cacheFirstStream`: emit cached data immediately, then fetch from the API and emit again; tenant key helpers `tenant_{id}_...` |
| `tenant_cache_sync.dart` | `core/cache/tenant_cache_sync.dart` | Clears the old church's cache when `ChurchId` changes |

**Why cache-first:** church halls often have poor connectivity. Showing the last known list immediately makes the app usable offline for reading.
Writes are **not** queued offline.

## Localization

- `core/l10n/app_localizations.dart` is a **hand-written** map of English and Arabic strings accessed through getters
  (about 2,850 lines). It does not use ARB files or `flutter gen-l10n`.
- Locale is stored in SharedPreferences under `app_locale` (default Arabic). Arabic switches the whole app to RTL.
- Organization languages (`core/l10n/organization_languages.dart`) mirror the church's `SupportedLanguages` on the server, used for bilingual names (`Name` / `NameAr`).

## Theme

`core/theme/` defines colors, dimensions and `AppTheme`. Theme mode is stored under `app_theme_mode` (default light).

## Notifications

`core/notifications/notification_service.dart` sets up Firebase Messaging (including a background handler), local notifications,
and token refresh. `NotificationNavigationListener` opens the Notifications screen when a notification is tapped.

The device token is **not sent to the backend**: `AppConstants.deviceTokenEndpoint` is an empty string and
`fcm_token_registrar.dart` does nothing. So the server cannot target a user with a push today. See [09](09-external-services-infrastructure.md).

## Tests

12 files in `test/` (listed in [10](10-testing-and-quality.md)). They cover error mapping, picked images, some widgets and localization helpers.
There are no tests for repositories against a fake server, or for routing.

## What to read next

- [08 — Frontend and Backend Integration](08-frontend-backend-integration.md)
