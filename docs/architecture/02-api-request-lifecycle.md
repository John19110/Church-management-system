# 02 — API and Request Lifecycle

This document follows one HTTP request from the moment it reaches Kestrel until the JSON response
leaves the server.

## Middleware pipeline (exact order)

Configured in `UseApplicationMiddleware()` in
`Church.API/Infrastructure/DependencyInjection/WebApplicationExtensions.cs`. Order matters: each
step only sees requests that the previous steps let through.

```mermaid
flowchart TD
    A["Request"] --> B["1. GlobalExceptionMiddleware<br/>catches every exception below"]
    B --> C{"2. Database gate<br/>path starts with /api<br/>and DB not ready?"}
    C -- yes --> C1["503 DATABASE_UNAVAILABLE"]
    C -- no --> D["3. Security headers"]
    D --> E["4. UseHsts (only when NOT Production)"]
    E --> F["5. Swagger (non-Production, or Swagger:EnableInProduction)"]
    F --> G["6. UseHttpsRedirection (skipped on Azure App Service)"]
    G --> H["7. Rewrite /account-deletion and /privacy-policy"]
    H --> I["8. UseStaticFiles (wwwroot)"]
    I --> J["9. UseCors FlutterWeb"]
    J --> K["10. UseRateLimiter"]
    K --> L["11. UseAuthentication (JWT scheme jwt)"]
    L --> M["12. UseAuthorization"]
    M --> N["13. TenantContextPopulationMiddleware"]
    N --> O["Endpoint: controller action"]
```

| # | Step | Why it is there |
|---|------|-----------------|
| 1 | `GlobalExceptionMiddleware` | First, so that it can catch exceptions from every later step and return a consistent ProblemDetails body. |
| 2 | Database gate (inline lambda using `DatabaseStartupGate`) | The server starts before migrations finish. Until the gate is ready, `/api/*` returns 503 instead of failing randomly. `GET /` and static pages still work, so Azure health probes pass. |
| 3 | Security headers | Adds `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Cross-Origin-Resource-Policy: cross-origin`. |
| 4 | `UseHsts` | Wrapped in `if (!app.Environment.IsProduction())`. This looks inverted; see [13](13-architecture-decisions-and-technical-debt.md). |
| 5 | Swagger | Interactive API docs at `/swagger`. |
| 6 | `UseHttpsRedirection` | Skipped when `WEBSITE_SITE_NAME` is set (Azure terminates TLS and pings the container over HTTP). |
| 7 | Compliance page rewrite | Maps `/account-deletion` and `/privacy-policy` to static files. |
| 8 | `UseStaticFiles` | Serves uploaded images. Adds `Access-Control-Allow-Origin: *` for `/uploads`, `/images` and the compliance pages, so Flutter Web can load images from another origin. |
| 9 | `UseCors("FlutterWeb")` | Allows the configured browser origins (Flutter Web, GitHub Pages). |
| 10 | `UseRateLimiter` | Global 300 requests/minute per IP; endpoints with `[EnableRateLimiting("auth")]` get 10/minute per IP. Rejections return 429. |
| 11 | `UseAuthentication` | Validates the JWT and re-checks the user in the database (see [05](05-authentication-authorization.md)). |
| 12 | `UseAuthorization` | Applies `[Authorize]`, roles, policies and the fallback policy (all endpoints require login unless `[AllowAnonymous]`). |
| 13 | `TenantContextPopulationMiddleware` | Copies `ChurchId`, `MeetingId`, `Scope`, `ClassroomIds` claims into the scoped `TenantContextState`. Must run **after** authentication, otherwise there are no claims. |

### Endpoints mapped outside controllers

`MapApplicationEndpoints()` maps:

- `MapControllers()`.
- `GET`/`HEAD /account-deletion` and `/privacy-policy` (anonymous static pages).
- `GET /`: redirects to Swagger when Swagger is enabled, otherwise returns `204 No Content`.
  The deploy workflow uses this as a smoke test.

## Controllers

Every controller lives in `Church.API/Controllers/`, uses `[ApiController]`, and calls managers through
interfaces. Main route prefixes:

| Controller | Route prefix | Who can call it |
|------------|--------------|-----------------|
| `AccountController` | `api/account` | Anonymous for login/register (rate limited `auth`), logged-in for the rest |
| `AdminController` | `api/admin` | Admin / SuperAdmin (some endpoints Admin only) |
| `SuperAdminController` | `api/super-admin` | SuperAdmin |
| `ChurchController` | `api/churches` | Logged-in; updates need SuperAdmin or Admin |
| `MeetingController` | `api/meetings` | Logged-in; create/delete SuperAdmin |
| `ClassroomController` | `api/classrooms` | Servant, Admin, SuperAdmin |
| `MemberController` | `api/members` plus `api/classrooms/{id}/members`, `api/meetings/{id}/members` | Servant, Admin, SuperAdmin |
| `MemberExcelController` | `api/meetings/{id}/members/excel/*`, `api/church/members/excel/*` | Servant, Admin, SuperAdmin; church-wide import/export is restricted to SuperAdmin inside `MemberExcelService` |
| `ServantController` | `api/servants` | Logged-in |
| `AttendanceSessionController` | `api/attendance-sessions` | Servant, Admin, SuperAdmin |
| `AttendanceCriterionController` | `api/meetings/{meetingId}/attendance-criteria` | Read: all roles; changes: Admin, SuperAdmin |
| `CustomFieldController` | `api/custom-fields` | Policies `CustomFieldPolicies.*` |
| `CustomFeatureController`, `CustomEntityController` | `api/custom-features`, `api/custom-entities` | Policies `CustomFeaturePolicies.*` |
| `OptionalModuleController` | `api/optional-modules` | Logged-in; changes need `OptionalModulePolicies.ManageActivation` |
| `StockItemController` | `api/stock-items` | Policy `OptionalModulePolicies.UseStock` |

Swagger (in Development) is the most reliable full list of endpoints.

### A typical controller action

From `Church.API/Controllers/ChurchController.cs`:

```csharp
[Route("api/churches")]
[ApiController]
[Authorize]
public class ChurchController : ControllerBase
{
    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetById(int id)
    {
        var dto = await _churchManager.GetByIdAsync(id);
        return Ok(dto);
    }
}
```

The controller does not catch exceptions. If the manager throws `NotFoundException` or
`UnauthorizedAccessException`, `GlobalExceptionMiddleware` turns it into the right HTTP response.

## End-to-end example: `GET /api/churches/5`

```mermaid
sequenceDiagram
    participant F as Flutter (Dio)
    participant MW as Middleware
    participant C as ChurchController
    participant M as ChurchManager
    participant Cache as MemoryCacheService
    participant R as ChurchRepository
    participant EF as ProgramContext

    F->>MW: GET /api/churches/5 + Bearer JWT
    MW->>MW: JWT valid, user still approved, tenant ChurchId=5
    MW->>C: GetById(5)
    C->>M: GetByIdAsync(5)
    M->>M: EnsureCallerOwnsChurch(5)
    M->>Cache: GetOrCreateAsync("tenant:5:settings:churchId=5")
    alt cache miss
        Cache->>M: run factory
        M->>R: GetByIdAsync(5)
        R->>EF: Churches.Include(...).FirstOrDefaultAsync
        EF-->>R: Church row (filter: Id == tenant ChurchId)
        R-->>M: ChurchModel
        M-->>Cache: ChurchReadDTO (TTL 30 min)
    end
    M-->>C: ChurchReadDTO
    C-->>F: 200 JSON
```

Two independent tenant checks happen here: `ChurchManager.EnsureCallerOwnsChurch` compares the route id
with the tenant `ChurchId`, and the EF filter on `Church` only returns `Id == CurrentChurchId`.
This "defense in depth" is the general pattern (see [06](06-multi-tenancy.md)).

## Model binding and validation

Configured in `ApiServiceCollectionExtensions.cs`:

- JSON uses **camelCase** property names, enums as strings, `ReferenceHandler.IgnoreCycles`, and
  `TimeOnly` as `"HH:mm:ss"` (`Church.API/Json/TimeOnlyJsonConverter.cs`).
- Invalid model state does **not** use the default ASP.NET format. `InvalidModelStateResponseFactory`
  returns:

  ```json
  { "success": false, "errorCode": "MODEL_BINDING_ERROR", "message": "...", "errors": { "Field": ["..."] } }
  ```

- Multipart bodies are limited to 8 MB (`FormOptions` and Kestrel `MaxRequestBodySize`).
- Image uploads are further limited by `ImageUploadValidator` (`.jpg`, `.jpeg`, `.png`, `.webp`, max 5 MB, magic-byte check).

## Error responses

`Church.API/Middlewares/GlobalExceptionMiddleware.cs` maps exceptions to a ProblemDetails body with
content type `application/problem+json`:

```json
{
  "type": "NOT_FOUND",
  "title": "Church with id 5 not found.",
  "status": 404,
  "detail": "Church with id 5 not found."
}
```

The `type` field carries the **error code**. The Flutter client reads it (see [08](08-frontend-backend-integration.md)).

| Exception | HTTP | `type` (error code) | Message sent to client |
|-----------|------|---------------------|------------------------|
| `ValidationException` | 400 | `VALIDATION_ERROR` | Joined messages; `errors` dictionary in extensions |
| `PassordsMissMatchException` | 400 | `VALIDATION_ERROR` | Message; `errors.ConfirmPassword` |
| `ChurchAlreadyExistsException` | 400 | `VALIDATION_ERROR` | Message; `errors.ChurchName` |
| `UserAlreadyExistsException` | 400 | `VALIDATION_ERROR` | Message |
| `ArgumentException` | 400 | `BAD_REQUEST` | **Generic** message (real message only in server log) |
| `InvalidOperationException` | 400 | `INVALID_OPERATION` | **Generic** message (real message only in server log) |
| `UnauthorizedAccessException` | 401 | `UNAUTHORIZED` | "Unauthorized" |
| `InvalidCredentialsException` | 401 | `AUTH_FAILED` | Message |
| `ServantProfileMissingException` | 403 | `FORBIDDEN` | Message |
| `AccountNotApprovedException` | 403 | `ACCOUNT_PENDING` | Message |
| `AccountRejectedException` | 403 | `ACCOUNT_REJECTED` | Message |
| `NotFoundException` | 404 | `NOT_FOUND` | Message |
| Transient `SqlException` (per `SqlServerResilience.IsTransientSqlError`) | 503 | `DATABASE_UNAVAILABLE` | Generic |
| `DbUpdateException` / other SQL error | 500 | `DATABASE_ERROR` | Generic |
| Anything else | 500 | `SERVER_ERROR` | Generic |

Things to know:

- `ArgumentException` and `InvalidOperationException` messages are hidden on purpose, because EF Core
  and Identity also throw them with internal details. The side effect: business messages thrown with
  these types never reach the user. Use `ValidationException` or `NotFoundException` when the user must see the message.
- `UnauthorizedAccessException` returns **401**, even when the user *is* logged in but is not allowed.
  The Flutter app treats most 401s as "session expired" (see [13](13-architecture-decisions-and-technical-debt.md)).
- Unused exceptions exist (`MeetingAlreadyExistsException`, `ProfileNotCompletedException`, `ServantAlreayAssigned`).
  If someone throws them, they become 500 `SERVER_ERROR` because they are not mapped.

### `FormDataExceptionFilter`

Registered globally as an MVC filter. For `form-data` paths it can include the stack trace in the
response, but only when the environment is Development, `DetailedErrors` is true, or the environment
variable `SUN_DAYSCHOOLS_DETAILED_ERRORS` is set. Never enable these in production.

## Response shapes

There is no single response envelope. Common shapes:

| Case | Shape | Example |
|------|-------|---------|
| Read | DTO or list of DTOs | `ChurchReadDTO` |
| Create | `201 Created` with `{ id, message }` or `CreatedAtAction` with the DTO | `MemberController`, `StockItemController` |
| Update / delete | `204 No Content` or `200 { message }` | `ChurchController.Update`, `SaveFormData` |
| Login / register | `{ token }` or `{ registered: true }` | `AuthResponseHelper` |
| Error | ProblemDetails, or the model-binding shape above | — |

## What to read next

- [03 — Business Logic and Repositories](03-business-logic-and-repositories.md)
- [05 — Authentication and Authorization](05-authentication-authorization.md)
