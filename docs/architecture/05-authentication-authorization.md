# 05 — Authentication and Authorization

## Summary

| Topic | How it works |
|-------|--------------|
| Identity store | ASP.NET Identity (`AddIdentityCore<ApplicationUser>`, `IdentityRole`, EF stores in `ProgramContext`) |
| Login credential | **Phone number + password** (normalized by `PhoneNumberNormalizer`) |
| Token | JWT, HS256, signed with `SecretKey` (>= 32 bytes), **7-day lifetime**, no refresh token |
| Token storage (client) | `flutter_secure_storage` via `TokenStorage` |
| Revocation | Every authenticated request re-reads the user from the database (`OnTokenValidated`) |
| Roles | `SuperAdmin`, `Admin`, `Servant` (seeded by `IdentitySeeder`) |
| Default rule | Fallback policy: **every endpoint requires an authenticated user** unless `[AllowAnonymous]` |
| Approval | Self-registered users are `Pending` until an Admin or SuperAdmin approves them |

## Roles and scopes

| Role | Typical person | Tenant scope claim | Sees |
|------|----------------|--------------------|------|
| `SuperAdmin` | Church leader / pastor | `Church` | Whole church. `MeetingId` is **not** applied to the tenant even if present. |
| `Admin` | Meeting leader | `Meeting` | One meeting (`MeetingId` claim). |
| `Servant` | Teacher | `Classroom` | Assigned classrooms only (`ClassroomIds` claim). |

Scope is computed on the server from roles (`AccountManager.ResolveScopeFromRoles`), never taken from the client:

```csharp
if (roles.Any(r => r == "SuperAdmin")) return TenantScopes.Church;
if (roles.Any(r => r == "Admin"))      return TenantScopes.Meeting;
return TenantScopes.Classroom;
```

## Login flow

```mermaid
sequenceDiagram
    participant F as Flutter LoginScreen
    participant AC as AccountController
    participant AM as AccountManager
    participant UM as UserManager
    participant SR as ServantRepository
    participant CR as ClassroomRepository
    participant TS as JwtTokenService

    F->>AC: POST /api/account/login {phoneNumber, password}
    Note over AC: [AllowAnonymous], rate limit "auth" 10/min/IP
    AC->>AM: Login(dto)
    AM->>AM: validate + PhoneNumberNormalizer.TryNormalize
    AM->>UM: find user by PhoneNumber
    AM->>UM: IsLockedOutAsync, CheckPasswordAsync
    alt wrong password
        AM->>UM: AccessFailedAsync (8 failures = 15 min lockout)
        AM-->>F: 401 AUTH_FAILED
    end
    AM->>UM: ResetAccessFailedCountAsync
    alt Rejected
        AM-->>F: 403 ACCOUNT_REJECTED
    else Pending / not approved
        AM-->>F: 403 ACCOUNT_PENDING
    end
    AM->>SR: GetProfileByApplicationUserIdAsync
    AM->>CR: GetAccessibleClassroomIdsForServantAsync
    AM->>TS: CreateAccessToken(claims) (7 days)
    AM-->>F: 200 { token }
```

Security details in `AccountManager.Login`:

- The password is checked **before** the approval state, so an attacker cannot learn whether a phone
  number is registered or pending without the password.
- Failed attempts are recorded (`AccessFailedAsync`); lockout is 8 attempts / 15 minutes
  (`IdentityServiceCollectionExtensions.cs`).
- A user without `ChurchId` cannot get a token (`AccountNotApprovedException`), because a token without
  a tenant would disable the tenant filters.

### JWT claims

Built in `AccountManager.BuildJwtClaims`:

| Claim | Value | Used by |
|-------|-------|---------|
| `sub` | `ApplicationUser.Id` | `HttpCurrentUserContext.UserId`, DB re-check |
| `ClaimTypes.Name` | Servant name | Display |
| `ClaimTypes.MobilePhone` | Phone number | Display |
| `ChurchId` | Church id (always present) | Tenant filters, DB re-check |
| `MeetingId` | Meeting id (if any) | Tenant filters (ignored for SuperAdmin) |
| `ClassroomIds` | Comma-separated ids of classrooms the servant can access | Classroom-scope filters |
| `Scope` | `Church` / `Meeting` / `Classroom` | Tenant filters |
| `ClaimTypes.Role` and `role` | Each role, written twice | `[Authorize(Roles=...)]`, Flutter role detection |

The token is created in `Church.API/Infrastructure/Auth/JwtTokenService.cs`
(`CreateAccessToken(claims, lifetime ?? 7 days)`).

## Token validation on every request

Configured in `AuthenticationServiceCollectionExtensions.cs`:

- Scheme name `jwt`; HS256 only; lifetime validated; clock skew 30 s.
- **Issuer and audience are not validated** (`ValidateIssuer = false`, `ValidateAudience = false`).
- `OnTokenValidated` runs `ValidateAccountStillAuthorizedAsync`, which loads the user with
  `IgnoreQueryFilters()` and fails the token if:
  - the user no longer exists,
  - the user is not approved anymore,
  - the user's `ChurchId` differs from the token's `ChurchId`.
- If that database query fails because of connectivity, the exception is re-thrown so the client gets
  503/500 instead of a misleading 401.
- For anonymous endpoints (login, register, deletion requests, compliance pages) an invalid leftover
  token is ignored (`NoResult`), so a stale token cannot block sign-in.

**What is *not* re-checked:** roles, `MeetingId` and `ClassroomIds` stay as they were when the token was
issued. If an Admin is demoted, or a servant is assigned a new classroom, the change takes effect only after the
user logs in again (or the 7-day token expires). See [13](13-architecture-decisions-and-technical-debt.md).

**Logout** (`POST /api/account/logout`) returns 204 and does nothing on the server. The client deletes its token.

## Registration flows

All registration endpoints are `[AllowAnonymous]` and rate limited. They run inside
`IUnitOfWork.ExecuteInTransactionAsync`.

| Endpoint | Creates | Status after |
|----------|---------|--------------|
| `POST /api/account/register-church-superadmin` (multipart) | Church (new `PublicId`), user with role `SuperAdmin`, Servant profile set as Pastor, optional image | Approved → returns `{ token }` |
| `POST /api/account/register-meeting-admin-new-church` | Church, Meeting, default attendance criteria, user with role `Admin`, Servant set as meeting leader | Approved → returns `{ token }` |
| `POST /api/account/register-servant` | User only (no role, no Servant yet). Joins by church or meeting `PublicId`. `RequestedRole` = `Servant`, `MeetingAdmin` or `ChurchAdmin` | **Pending** → returns `{ registered: true }` |

```mermaid
stateDiagram-v2
    [*] --> Pending: register-servant
    Pending --> Approved: Admin or SuperAdmin approves
    Pending --> Rejected: Admin or SuperAdmin rejects
    Approved --> [*]: can log in
    Rejected --> [*]: login returns ACCOUNT_REJECTED
```

Approval is implemented in `Church.BLL/Services/UserRegistrationApprovalService.cs`, called by
`AdminManager` and `SuperAdminManager`:

- `RequestedRole` maps to an Identity role: `Servant` → `Servant`, `MeetingAdmin` → `Admin`, `ChurchAdmin` → `SuperAdmin`.
- A meeting Admin can only approve users who registered with **their** meeting id.
- On approval a `Servant` profile is created if missing.

Approval endpoints:

| Endpoint | Role |
|----------|------|
| `GET /api/admin/pending-servants`, `POST /api/admin/servants/{userId}/approve`, `/reject`, `PUT /api/admin/servants/{servantId}/classroom` | Admin, SuperAdmin |
| `GET /api/admin/pending-users`, `POST /api/admin/users/{userId}/approve`, `/reject` | Admin only |
| `GET /api/super-admin/pending-admins`, `POST /api/super-admin/admins/{userId}/approve`, `/reject` | SuperAdmin |
| `GET /api/super-admin/pending-users`, `POST /api/super-admin/users/{userId}/approve`, `/reject` | SuperAdmin |

## Authorization layers

Authorization happens in **three** places. All three matter.

```mermaid
flowchart TD
    R["Request with valid JWT"] --> A{"1. Attribute / policy<br/>[Authorize(Roles)] or [Authorize(Policy)]"}
    A -- denied --> X1["403 Forbidden (empty body)"]
    A -- allowed --> B{"2. Manager checks<br/>role + ownership"}
    B -- denied --> X2["401 UNAUTHORIZED (UnauthorizedAccessException)"]
    B -- allowed --> C{"3. EF tenant filters<br/>ProgramContext"}
    C -- row not in scope --> X3["Looks like 'not found'"]
    C -- in scope --> OK["Data returned"]
```

1. **Attributes and policies.** Controller or action attributes. Custom policies are registered in
   `AuthorizationServiceCollectionExtensions.cs` from constants in `Church.BLL/Authorization/`:

   | Policy constant | Roles |
   |-----------------|-------|
   | `CustomFieldPolicies.ManageDefinitions` | SuperAdmin, Admin |
   | `CustomFieldPolicies.ReadDefinitions` | Any authenticated user |
   | `CustomFieldPolicies.WriteValues` | SuperAdmin, Admin, Servant |
   | `CustomFeaturePolicies.ManageMetadata` | SuperAdmin, Admin |
   | `CustomFeaturePolicies.UseRecords` | SuperAdmin, Admin, Servant |
   | `OptionalModulePolicies.ManageActivation` | SuperAdmin, Admin |
   | `OptionalModulePolicies.UseStock` | SuperAdmin, Admin, Servant |

2. **Manager checks.** For example `MemberManager.AddToClassroomAsync` verifies that a Servant is assigned to the
   classroom (`IsServantAssignedAsync`) and that an Admin's meeting owns the classroom. Custom features also check
   per-entity permissions (`CustomEntityPermission`).
3. **Tenant filters** hide rows outside the user's church/meeting/classroom (see [06](06-multi-tenancy.md)).

## Password and user rules

From `IdentityServiceCollectionExtensions.cs`:

- Minimum 8 characters, must contain a digit and a lowercase letter.
- Arabic letters are allowed in user names.
- `ApplicationUserValidator` (`Church.BLL/Identity/ApplicationUserValidator.cs`) replaces the default user validator,
  because user names are not unique (login is by phone number).

## Account deletion

Required by app stores. Implemented in `Church.BLL/Services/AccountDeletion/AccountDeletionService.cs`.

| Endpoint | Who | What happens |
|----------|-----|--------------|
| `DELETE /api/account` | Logged-in user | Deletes the Identity account and personal profile data. Shared church records are kept with user references cleared or anonymized. |
| `POST /api/account/deletion-requests` | Anonymous (web form at `/account-deletion`) | Finds the account by email/phone; if it matches, stores a hashed token and emails a confirmation link. Always returns the same generic message (no account enumeration). |
| `POST /api/account/deletion-requests/confirm` | Anonymous (link from email) | Validates the token and deletes the account. |

Email is sent through `IEmailSender` → `SmtpEmailSender`. If SMTP is not configured, the email (including its body)
is **written to the log** instead. Whether SMTP is configured in production is **Unverified**.

## What to read next

- [06 — Multi-Tenant Architecture](06-multi-tenancy.md)
- [08 — Frontend and Backend Integration](08-frontend-backend-integration.md)
