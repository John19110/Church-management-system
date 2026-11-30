using Church.API.Infrastructure.Database;
using Church.API.Infrastructure.DependencyInjection;
using Church.DAL.Infrastructure;
using Microsoft.Data.SqlClient;

var builder = WebApplication.CreateBuilder(args);

ConfigureAppServiceListening(builder);

builder.Services
    .AddSingleton<DatabaseStartupGate>()
    .AddApiServices()
    .AddApplicationServices(builder.Configuration)
    .AddDatabaseServices(builder.Configuration)
    .AddIdentityServices()
    .AddAuthenticationServices(builder.Configuration)
    .AddAuthorizationServices()
    .AddCorsServices(builder.Configuration, builder.Environment)
    .AddRateLimitingServices()
    .AddSwaggerServices();

var app = builder.Build();

app.UseApplicationMiddleware();
app.MapApplicationEndpoints();

// Azure Linux App Service HTTP-pings the container as soon as the process starts. Database
// migrate/repair can take minutes (ConnectTimeout ≥ 120s + EF retries). Listening first lets
// platform probes and GET / succeed while SQL connectivity is established.
await app.StartAsync();

app.Logger.LogInformation(
    "HTTP server started. ASPNETCORE_URLS={AspNetCoreUrls}, PORT={Port}, WEBSITE_SITE_NAME={SiteName}",
    Environment.GetEnvironmentVariable("ASPNETCORE_URLS") ?? "(unset)",
    Environment.GetEnvironmentVariable("PORT")
        ?? Environment.GetEnvironmentVariable("WEBSITES_PORT")
        ?? "(unset)",
    Environment.GetEnvironmentVariable("WEBSITE_SITE_NAME") ?? "(local)");

var lifetime = app.Services.GetRequiredService<IHostApplicationLifetime>();
await InitializeDatabaseWithRetriesAsync(app, lifetime.ApplicationStopping);

await app.WaitForShutdownAsync();

static async Task InitializeDatabaseWithRetriesAsync(
    WebApplication app,
    CancellationToken cancellationToken)
{
    var gate = app.Services.GetRequiredService<DatabaseStartupGate>();
    const int maxAttempts = 12;
    var delay = TimeSpan.FromSeconds(5);

    for (var attempt = 1; attempt <= maxAttempts; attempt++)
    {
        cancellationToken.ThrowIfCancellationRequested();

        try
        {
            await app.InitializeDatabaseAsync();
            await app.SeedIdentityAsync();
            gate.MarkReady();
            app.Logger.LogInformation(
                "Database initialization succeeded on attempt {Attempt}.",
                attempt);
            return;
        }
        catch (Exception ex) when (IsTransientStartupFailure(ex) && attempt < maxAttempts)
        {
            var category = DatabaseDiagnostics.DescribeDatabaseFailure(ex);
            gate.MarkRetrying(category);
            app.Logger.LogCritical(
                ex,
                "Database initialization attempt {Attempt}/{MaxAttempts} failed ({FailureCategory}). " +
                "Keeping the host running and retrying in {DelaySeconds}s. " +
                "If this persists, allowlist App Service outbound IPs on the SQL host firewall.",
                attempt,
                maxAttempts,
                category,
                delay.TotalSeconds);

            try
            {
                await Task.Delay(delay, cancellationToken);
            }
            catch (OperationCanceledException)
            {
                throw;
            }

            // Cap backoff so a prolonged MonsterASP outage still recovers within a reasonable window.
            delay = TimeSpan.FromSeconds(Math.Min(60, delay.TotalSeconds * 2));
        }
        catch (Exception ex)
        {
            var category = DatabaseDiagnostics.DescribeDatabaseFailure(ex);
            gate.MarkFailed(category);
            app.Logger.LogCritical(
                ex,
                "Database initialization failed permanently ({FailureCategory}). " +
                "API routes that need SQL will return 503 until the process is restarted after the cause is fixed.",
                category);
            return;
        }
    }
}

static bool IsTransientStartupFailure(Exception exception)
{
    for (var ex = exception; ex != null; ex = ex.InnerException!)
    {
        if (ex is SqlException sql &&
            sql.Errors.Cast<SqlError>().Any(e => SqlServerResilience.IsTransientSqlError(e.Number)))
        {
            return true;
        }

        if (ex is TimeoutException)
            return true;

        if (ex is InvalidOperationException invalidOp &&
            invalidOp.Message.Contains("transient failure", StringComparison.OrdinalIgnoreCase))
        {
            return true;
        }
    }

    // DNS / network path errors from SqlClient often surface with these numbers via Win32Exception.
    for (var ex = exception; ex != null; ex = ex.InnerException!)
    {
        if (ex is System.ComponentModel.Win32Exception win32 &&
            (win32.NativeErrorCode == 10060 // WSAETIMEDOUT
             || win32.NativeErrorCode == 10061 // WSAECONNREFUSED
             || win32.Message.Contains("timed out", StringComparison.OrdinalIgnoreCase)))
        {
            return true;
        }
    }

    return false;
}

// On Azure App Service Linux, a custom startup command (`dotnet Church.API.dll`) does not
// inherit Oryx's default URL wiring. Bind explicitly to PORT / WEBSITES_PORT (typically 8080)
// so platform health probes can reach Kestrel.
static void ConfigureAppServiceListening(WebApplicationBuilder builder)
{
    if (!string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("ASPNETCORE_URLS")))
        return;

    var port = Environment.GetEnvironmentVariable("PORT")
        ?? Environment.GetEnvironmentVariable("WEBSITES_PORT");
    if (!string.IsNullOrWhiteSpace(port))
    {
        builder.WebHost.UseUrls($"http://0.0.0.0:{port}");
    }
}
