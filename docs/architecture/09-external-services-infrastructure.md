# 09 — External Services and Infrastructure

> This document lists **names** of settings and services only. It never contains passwords, keys, connection
> strings or tokens. Keep it that way.

## Infrastructure map

```mermaid
flowchart TB
    subgraph GitHub
        GH["Repository (main branch)"]
        GA["GitHub Actions<br/>deploy-api.yml"]
        GP["GitHub Pages (deploy-docs.yml)<br/>architecture docs site, privacy, account deletion"]
    end

    subgraph Azure
        AS["App Service mychurchwebapp<br/>Linux, .NET 10, port 8080<br/>resource group mychurchwebapp_group"]
        MI["Managed identity mychurchwebapp-deploy<br/>(OIDC federated credential)"]
        DISK["App Service disk<br/>wwwroot/uploads, wwwroot/images"]
    end

    subgraph Firebase["Firebase project my-church-e838a"]
        FH["Hosting: Flutter Web build/web"]
        FCM["Cloud Messaging"]
    end

    SQL[("SQL Server<br/>MonsterASP / databaseasp.net")]
    SMTP["SMTP server (optional)"]
    STORES["Google Play / App Store<br/>(Unverified)"]

    GH --> GA
    GA -->|"OIDC login"| MI
    MI -->|"zip deploy"| AS
    AS --> SQL
    AS --> DISK
    AS --> SMTP
    FH -->|"HTTPS + CORS"| AS
    GP -->|"HTTPS + CORS (account deletion form)"| AS
    FCM -.-> STORES
```

## Azure App Service (API)

| Item | Value | Source |
|------|-------|--------|
| App name | `mychurchwebapp` | `.github/workflows/deploy-api.yml` |
| Resource group | `mychurchwebapp_group` | same |
| Region | Germany West Central (from the hostname) | same |
| OS / runtime | Linux, .NET 10 | same (`DOTNET_VERSION: "10.x"`) |
| Startup command | `dotnet Church.API.dll` | set by the workflow |
| Listening | `ASPNETCORE_URLS=http://0.0.0.0:8080`, `WEBSITES_PORT=8080` | set by the workflow; `Program.ConfigureAppServiceListening` also honors `PORT` |
| Old app | `mychurch` (UAE North) is still running as a fallback but **receives no deploys** | workflow header comment |

### App settings

The workflow **sets** these (non-secret) settings on every deploy:

| Setting | Purpose |
|---------|---------|
| `ASPNETCORE_ENVIRONMENT` | `Production` |
| `ASPNETCORE_URLS`, `WEBSITES_PORT` | Port 8080 |
| `Cors__AllowedOrigins__0`, `__1`, `__2` | Firebase Hosting domains (`*.web.app`, `*.firebaseapp.com`) and the GitHub Pages origin |
| `AccountDeletion__PublicBaseUrl` | Public URL used in deletion confirmation links |

These must be set **manually** in the Azure portal (the workflow never touches them):

| Setting | Purpose |
|---------|---------|
| `ConnectionStrings__cs` | SQL Server connection |
| `SecretKey` | JWT signing key (>= 32 bytes, or the API refuses to start) |
| `Smtp__*` | Only if deletion emails should really be sent (**Unverified** whether set) |
| `Swagger__EnableInProduction` | Optional; off by default |

`appsettings.Production.json` is gitignored and the workflow fails if it appears in the publish output.

## CI/CD: `.github/workflows/deploy-api.yml`

Triggers: push to `main`, or manual run (`workflow_dispatch`).

```mermaid
flowchart TD
    A["push to main"] --> B["Build job (ubuntu)"]
    B --> B1["dotnet restore API + Tests"]
    B1 --> B2["dotnet build Release"]
    B2 --> B3["dotnet test Church.Tests (must pass)"]
    B3 --> B4["dotnet publish Church.API ONLY"]
    B4 --> B5["Verify: exactly one runtimeconfig.json,<br/>no appsettings.Production.json"]
    B5 --> B6["zip + upload artifact"]
    B6 --> C["Deploy job"]
    C --> C1["Azure login (OIDC, no stored password)"]
    C1 --> C2["Set startup command + app settings"]
    C2 --> C3["Enable filesystem logging"]
    C3 --> C4["az webapp deploy --type zip --clean true --restart true"]
    C4 --> C5["Smoke test: GET / = 204/200 (30 tries x 10s)"]
    C5 --> C6["GET /account-deletion = 200"]
    C6 --> C7["CORS preflight on /api/account/login"]
```

**Why "publish Church.API only":** publishing the whole solution produced several `*.runtimeconfig.json` files, and Azure
started the wrong DLL. The verification step guards against that regression.

**Why OIDC:** no publish profile or password is stored in GitHub. The identity has "Website Contributor" on this one app only.

> **Potential risk — uploaded files and `--clean true`:** uploaded images are written inside the deployed folder
> (`wwwroot/uploads`, `wwwroot/images` under the content root). `az webapp deploy --clean true` cleans the target directory
> before deploying. If the target is the same folder, **every deploy may delete user-uploaded photos**.
> **Unverified** — check on the App Service (Kudu / SSH) whether images survive a deploy.

There is **no CI** for the Flutter app (no build, test or Firebase deploy workflow in the repository).

## Database host

| Item | Value | Source |
|------|-------|--------|
| Provider | MonsterASP / databaseasp.net shared SQL Server | root `README.md`, `Church.DAL/Scripts/README-Migrations.md`, comment in `Program.cs` |
| Network | Public internet from Azure. The SQL host firewall must allow the App Service outbound IPs. | root `README.md` |
| Local access | Often blocked from home PCs (error 10060). Use the hosting panel to run scripts from `Church.DAL/Scripts/`. | `README-Migrations.md` |

Resilience built for this host: long connect timeout (120 s), EF retry on failure, the startup `DatabaseStartupGate`
and retry loop, and 503 `DATABASE_UNAVAILABLE` responses. A comment in `lib/core/api/dio_client.dart` mentions
"Azure SQL Serverless"; this does not match the documented MonsterASP host and looks outdated.

## File storage

Files are stored on the App Service local disk (`wwwroot/uploads/...` and `wwwroot/images/...`) and served by `UseStaticFiles`.

Consequences:

- Files are public to anyone who knows the URL (random GUID names).
- Scaling out to more than one instance would break file consistency (each instance has its own view unless the disk is shared).
- Backups of uploaded images are **Unknown**.
- See the `--clean true` risk above.

`IFileStorage` (`Church.API/Services/Interfaces/IFileStorage.cs`) is the abstraction to swap in cloud storage later (**Recommendation**: Azure Blob Storage).

## Firebase

Configuration: `Church.Mobile/moble_flutter/firebase.json`, `.firebaserc`, `android/app/google-services.json`,
and the gitignored `lib/firebase_options.dart`.

| Service | Status |
|---------|--------|
| **Hosting** | Serves `build/web`. Rewrites `/` and `/landing` to `/landing/index.html` (static marketing page), and everything else to `index.html` (Flutter). `index.html`, `main.dart.js`, `flutter_bootstrap.js`, `flutter_service_worker.js` are served with `no-cache`. Deployment is manual (`firebase deploy`), **Unverified** — no script in the repo. |
| **Cloud Messaging** | Client receives messages (foreground, background, tap navigation). The device token is **not** registered with the backend (`AppConstants.deviceTokenEndpoint = ''`). The backend has **no** Firebase code. So pushes can only be sent from the Firebase console, not per user. |
| Auth, Firestore, Storage | Not used. |

## Email (SMTP)

`Church.API/Infrastructure/Email/SmtpEmailSender.cs` (singleton), options `SmtpEmailOptions` (section `Smtp`).
Only used for account deletion confirmation emails.

If `Smtp:Host` (and the rest) are not configured, the sender logs a warning **and logs the full email body**, which
contains the confirmation link. Anyone with access to the logs could then confirm a deletion.
Make sure SMTP is configured in production, or change this behavior (see [13](13-architecture-decisions-and-technical-debt.md)).

## Static public pages

- `Church.API/wwwroot/account-deletion` and `privacy-policy`, served anonymously by the API (the deploy smoke test checks `/account-deletion`).
- `docs/privacy-policy.html`, `docs/privacy-policy/`, `docs/account-deletion/`, `docs/images/` for GitHub Pages
  (origin allowed in CORS).

## Documentation website (GitHub Pages)

GitHub Pages is deployed by `.github/workflows/deploy-docs.yml` (Pages source: **GitHub Actions**).
The workflow runs `node docs-site/scripts/build.mjs --site _site`, which:

1. Converts every `docs/architecture/*.md` file into a static HTML page (`docs-site/index.html` and `docs-site/pages/`).
2. Copies the whole `docs/` folder into `_site/` so the privacy policy, account deletion page and images keep their URLs.
3. Adds the documentation website on top, so the site root shows the docs.

It runs on pushes to `main` that touch `docs/**`, `docs-site/**` or the workflow file, and on manual runs.
Note that `deploy-api.yml` has no path filter, so any push to `main` (even docs-only) also redeploys the API.
- `Church.Mobile/moble_flutter/web/landing` (served by Firebase Hosting at `/`).

## Logging and monitoring

- ASP.NET logging to console / App Service filesystem logs (enabled by the workflow).
- `DatabaseDiagnostics.LogConnectionTarget` logs only the server and database name, never credentials.
- `MemoryCacheService` logs cache events at Information level.
- **No** Application Insights or other APM is configured in code (**Unverified** whether enabled in the portal).

## Proxy-related settings (Unverified)

There is no `UseForwardedHeaders` in the API. Two features depend on the real client address/scheme:

- **Rate limiting** partitions by `Connection.RemoteIpAddress`. The code comment in
  `RateLimitingServiceCollectionExtensions.cs` warns that behind a proxy all users may share one bucket
  (then 10 logins/minute for *everyone*).
- `LocalFileStorage.GetPublicUrl` builds `{Request.Scheme}://{Request.Host}/uploads/...`. Behind TLS termination the scheme may be `http`.
  The Flutter app rebases these URLs onto its `baseUrl`, so this is hidden on the client.

Whether Azure App Service Linux forwards these automatically for this app is **Unverified**.

## What to read next

- [10 — Testing and Quality](10-testing-and-quality.md)
