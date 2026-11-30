# 08 — Frontend and Backend Integration

This document describes the contract between the Flutter app and `Church.API`: URLs, headers, payloads, errors and files.

## Base URL

`lib/core/constants/app_constants.dart`:

```dart
static const String baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: productionBaseUrl,   // the Azure App Service host
);
```

| Situation | How to set it |
|-----------|---------------|
| Production build | Nothing; the default is the production host |
| Android emulator → local API | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000` |
| iOS simulator → local API | `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:5000` |
| Physical device → local API | `--dart-define=API_BASE_URL=http://<your-PC-LAN-IP>:5000` (the `http` launch profile binds `0.0.0.0:5000`) |

All endpoint paths are constants in the same file (for example `loginEndpoint = '/api/account/login'`,
`stockItemsEndpoint = '/api/stock-items'`). **When you add an API endpoint, add its path here** rather than hard-coding it in a repository.

## The HTTP client (`lib/core/api/dio_client.dart`)

```mermaid
flowchart LR
    R["Repository method"] -->|"apiCall(() => dio.get(...))"| A["_AuthInterceptor<br/>adds Bearer token<br/>(removed for anonymous auth paths)"]
    A --> RT["DioRetryInterceptor<br/>2 retries on timeout / connection error"]
    RT --> L["_ApiErrorLogger, _FullUrlLogger,<br/>LogInterceptor (debug only)"]
    L --> NET["Network → Church.API"]
    NET -->|"error"| M["mapDioException → AppException"]
```

| Setting | Value | Why |
|---------|-------|-----|
| `connectTimeout` | 30 s | Remote database / cold starts can be slow |
| `sendTimeout` | 30 s | Image uploads |
| `receiveTimeout` | 90 s | First request after the API starts may wait for SQL |
| Retries | 2, delay 800 ms × attempt | Flaky mobile networks |

`apiCall<T>()` wraps every call and converts `DioException` into the app's own exception types.

> **Risk:** `DioRetryInterceptor` retries **every HTTP method**, including `POST`, on `receiveTimeout`. If the server
> already processed the request, a retry can create a duplicate (for example a second attendance session). Also,
> Dio `FormData` cannot be re-sent once finalized, so retried multipart uploads may fail. **Unverified at runtime.**

## Authentication header

- After login, `AuthRepository.login` saves the token with `TokenStorage.saveToken`.
- `_AuthInterceptor` adds `Authorization: Bearer <token>` to every request, except paths for which
  `AppConstants.isAnonymousAuthPath(path)` is true: login, `/api/account/register-*` and organization languages.
  The server's `IsAnonymousRequest` list covers the same paths plus deletion requests and the compliance pages,
  so a leftover expired token never blocks login.
- The client never refreshes tokens. A token lasts 7 days.

## JSON conventions

| Direction | Convention |
|-----------|------------|
| Server → client | camelCase properties, enums as strings, `TimeOnly` as `"HH:mm:ss"`, dates ISO 8601 |
| Client → server (JSON) | camelCase (ASP.NET binding is case-insensitive, so PascalCase also works) |
| Client → server (multipart) | PascalCase field names matching DTO properties (`Name1`, `DateOfBirth`, `Image`) |
| Collections in multipart | Indexed keys: `PhoneNumbers[0].Relation`, `PhoneNumbers[0].PhoneNumber` |

Some models accept both casings defensively (for example `MemberReadDto.fromJson` reads `id` or `Id`).

## Multipart uploads

Used for: registration with photo, member create/update with image, stock image, Excel import.

Example from `features/member/repositories/members_repository.dart` (simplified; the real code builds the path from
`AppConstants.classroomMembersBasePath` and wraps the call in `apiCall`):

```dart
final map = <String, dynamic>{
  if (dto.name1 != null) 'Name1': dto.name1,
  if (dto.dateOfBirth != null) 'DateOfBirth': dto.dateOfBirth,
  if (image != null) 'Image': image.toMultipartFile(),
};
_appendCollections(map, dto);   // PhoneNumbers[i].Relation, ...
await _dio.post('/api/classrooms/$classroomId/members',
    queryParameters: {if (meetingId != null) 'meetingId': meetingId},
    data: FormData.fromMap(map));
```

Server-side limits: 8 MB request body; images `.jpg/.jpeg/.png/.webp`, max 5 MB, content checked by magic bytes
(`ImageUploadValidator`). `PickedImage` (`lib/core/media/picked_image.dart`) keeps images as bytes so the same code works on web and mobile.

## Images

The server stores images in three different ways (see [13](13-architecture-decisions-and-technical-debt.md)):

| Writer | Disk location | Stored value |
|--------|---------------|--------------|
| `LocalFileStorage` (`Church.API/Services/Implementations`) | `wwwroot/uploads/{folder}/{guid}.ext` | Key `folder/file`; URL is absolute `{scheme}://{host}/uploads/...` |
| `FileManager` (`Church.BLL/Manager/Implementations`) | `{webRoot}/{folder}/{guid}.ext` | Relative `/{folder}/{file}` |
| `MemberManager.MapNewMemberAsync` | `wwwroot/images/{guid}.ext` (relative to the working directory) | `/images/{file}` |

The client hides this with `resolveApiImageUrl` (`lib/core/utils/api_image_url.dart`):

- Absolute URLs under `/uploads/` or `/images/` are **rebased onto the current `baseUrl`** (so URLs saved by a dev host still work).
- Relative paths are joined to `baseUrl`.
- Bare file names are treated as `/images/{name}`.
- No `Authorization` header is sent for images (they are public static files; on web a custom header would trigger CORS).

## Error contract

The server returns ProblemDetails with the error code in `type` (see [02](02-api-request-lifecycle.md#error-responses)),
or `{ success, errorCode, message, errors }` for model-binding errors. `parseApiError` reads `errorCode ?? type`, the
message (preferring specific `message`/`detail` over generic titles), and the `errors` dictionary.

`mapDioException` (`lib/core/error/app_exception.dart`) then decides the exception type:

| Condition | Client exception | What the user sees |
|-----------|------------------|--------------------|
| Connect/send/receive timeout | `ApiTimeoutException` | Timeout message |
| Connection error / no response | `NetworkException` | Network message (on web, often a CORS problem) |
| 403 + `ACCOUNT_REJECTED` | `ApiException(errorCode: ACCOUNT_REJECTED)` | Rejected message |
| 403 + `ACCOUNT_PENDING` | `ApiException(errorCode: ACCOUNT_PENDING)` | Pending approval message |
| 403 on an anonymous auth path | `ApiException(errorCode: AUTH_FAILED or code)` | Login failed |
| Other 403 | `ForbiddenException` | "No permission" |
| 401 + `AUTH_FAILED` | `ApiException(errorCode: AUTH_FAILED)` | Wrong phone/password |
| Other 401 | `UnauthorizedException` | "Session expired" |
| Anything with a parsed message/code/errors | `ApiException` (with `fieldErrors`) | Server message / field errors |
| 5xx without details | `ApiException(SERVER_ERROR)` | Generic server error |

`userFriendlyMessage` turns these into localized text.

### Two integration problems to know

1. **401 is overloaded.** The server returns 401 `UNAUTHORIZED` for *any* `UnauthorizedAccessException`, including
   "this classroom is not assigned to you" and "stock module is disabled". The client shows "session expired" for all of them.
2. **No global 401 handling.** Nothing logs the user out or redirects to `/login` on 401. The router only checks that a token exists.
   After 7 days the user sees errors until they log out manually.

Both are listed with fixes in [13](13-architecture-decisions-and-technical-debt.md).

## CORS (Flutter Web)

- Policy `FlutterWeb` allows the origins in `Cors:AllowedOrigins` (set by the deploy workflow as `Cors__AllowedOrigins__0..2`).
  Outside Development, an empty list stops the API at startup.
- Static images under `/uploads` and `/images` send `Access-Control-Allow-Origin: *` separately.
- If you host Flutter Web on a new domain, add that origin to the App Service settings, or the browser will block every call
  (the app shows a network error).

## Cache-first reads

Some repositories (members, meetings, classrooms, servants) expose `Stream`s built with `CacheManager.cacheFirstStream`:

```mermaid
sequenceDiagram
    participant S as Screen
    participant P as StreamProvider
    participant C as CacheManager / Hive
    participant A as API

    S->>P: watch
    P->>C: read tenant_{churchId}_key
    C-->>P: cached JSON (if not expired)
    P-->>S: show cached data
    P->>A: GET fresh data
    A-->>P: JSON
    P->>C: save with TTL
    P-->>S: show fresh data
```

## Contract change checklist

- [ ] Server DTO changed → update the Dart model `fromJson` / `toJson` (and multipart keys if used).
- [ ] New endpoint → add the path to `AppConstants`.
- [ ] New anonymous endpoint → add it to the server `IsAnonymousRequest` list **and** `AppConstants.isAnonymousAuthPath`.
- [ ] New error code the UI should react to → handle it in `mapDioException` / `userFriendlyMessage`.
- [ ] Use `ValidationException` on the server for messages the user must read.

## What to read next

- [09 — External Services and Infrastructure](09-external-services-infrastructure.md)
