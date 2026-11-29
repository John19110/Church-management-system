using Church.API.Infrastructure.DependencyInjection;

var builder = WebApplication.CreateBuilder(args);

ConfigureAppServiceListening(builder);

builder.Services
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
// platform probes and GET / succeed; migrations still run before the process is considered ready
// for real traffic that needs the schema.
await app.StartAsync();

app.Logger.LogInformation(
    "HTTP server started. ASPNETCORE_URLS={AspNetCoreUrls}, PORT={Port}, WEBSITE_SITE_NAME={SiteName}",
    Environment.GetEnvironmentVariable("ASPNETCORE_URLS") ?? "(unset)",
    Environment.GetEnvironmentVariable("PORT")
        ?? Environment.GetEnvironmentVariable("WEBSITES_PORT")
        ?? "(unset)",
    Environment.GetEnvironmentVariable("WEBSITE_SITE_NAME") ?? "(local)");

try
{
    await app.InitializeDatabaseAsync();
    await app.SeedIdentityAsync();
}
catch (Exception ex)
{
    app.Logger.LogCritical(
        ex,
        "Database initialization failed after the HTTP server started. Stopping the host.");
    await app.StopAsync();
    throw;
}

await app.WaitForShutdownAsync();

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
