using Church.API.Infrastructure.Database;
using Church.API.Infrastructure.Tenant;
using Church.API.Middlewares;
using Church.BLL.Utilities;
using Church.DAL.DBcontext;
using Church.DAL.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.StaticFiles;
using Microsoft.Extensions.FileProviders;

namespace Church.API.Infrastructure.DependencyInjection
{
    public static class WebApplicationExtensions
    {
        public static async Task<WebApplication> InitializeDatabaseAsync(this WebApplication app)
        {
            app.Logger.LogInformation("Starting database migrate + schema repair…");
            await DatabaseBootstrap.ApplyMigrationsAndRepairSchemaAsync(app.Services, app.Logger);
            app.Logger.LogInformation("Database migrate + schema repair completed.");
            return app;
        }

        /// <summary>
        /// Seeds roles/users when possible. Continues startup on failure so a shared hosting
        /// seed glitch does not take the whole API offline after migrations already applied.
        /// </summary>
        public static async Task<WebApplication> SeedIdentityAsync(this WebApplication app)
        {
            try
            {
                using var scope = app.Services.CreateScope();
                var services = scope.ServiceProvider;

                var roleManager = services.GetRequiredService<RoleManager<IdentityRole>>();

                await IdentitySeeder.SeedIdentityAsync(roleManager);
            }
            catch (Exception ex)
            {
                app.Logger.LogError(ex, "Identity seeding failed; continuing startup.");
            }

            return app;
        }

        public static WebApplication UseApplicationMiddleware(this WebApplication app)
        {
            // Must be first so it catches exceptions from all middleware/controllers.
            app.UseMiddleware<GlobalExceptionMiddleware>();

            // While EF migrate/repair is retrying (e.g. Azure→SQL timeout), fail API calls fast
            // with 503 instead of letting every request hang on ConnectTimeout × EF retries.
            // Static compliance pages and GET / stay available for platform probes.
            app.Use(async (context, next) =>
            {
                var gate = context.RequestServices.GetRequiredService<DatabaseStartupGate>();
                if (!gate.IsReady && context.Request.Path.StartsWithSegments("/api"))
                {
                    const int serviceUnavailable = 503;
                    context.Response.StatusCode = serviceUnavailable;
                    context.Response.ContentType = "application/problem+json; charset=utf-8";
                    await context.Response.WriteAsJsonAsync(new Dictionary<string, object?>
                    {
                        ["type"] = "DATABASE_UNAVAILABLE",
                        ["title"] = "A database error occurred. Please try again later or contact support.",
                        ["status"] = serviceUnavailable,
                        ["detail"] = "A database error occurred. Please try again later or contact support.",
                        ["databaseStatus"] = gate.Status
                    });
                    return;
                }

                await next();
            });

            // CSP is intentionally omitted here: the API also serves static privacy/deletion
            // pages, and a wrong policy would break them. CSP belongs on the Flutter Web host.
            app.Use(async (context, next) =>
            {
                var headers = context.Response.Headers;
                headers["X-Content-Type-Options"] = "nosniff";
                headers["X-Frame-Options"] = "DENY";
                headers["Referrer-Policy"] = "no-referrer";
                headers["Cross-Origin-Resource-Policy"] = "cross-origin";
                await next();
            });

            if (!app.Environment.IsProduction())
            {
                app.UseHsts();
            }

            // Swagger publishes the full API surface; keep it off in Production unless opted in.
            if (app.IsSwaggerEnabled())
            {
                app.UseSwagger();
                app.UseSwaggerUI();
            }

            // App Service terminates TLS at the front end and forwards plain HTTP to the
            // container. HTTPS redirection here breaks Linux platform health probes (they
            // ping http://127.0.0.1:<port>/) and surfaces as "worker process failed to start".
            var runningOnAppService = !string.IsNullOrEmpty(
                Environment.GetEnvironmentVariable("WEBSITE_SITE_NAME"));
            if (!runningOnAppService)
            {
                app.UseHttpsRedirection();
            }

            // Rewrite compliance directory URLs to index.html before UseStaticFiles so
            // GET/HEAD /account-deletion and /privacy-policy are served anonymously without
            // hitting the JWT fallback policy (static files short-circuit before auth).
            app.Use(async (context, next) =>
            {
                var path = context.Request.Path;
                if (path.Equals("/account-deletion", StringComparison.OrdinalIgnoreCase)
                    || path.Equals("/account-deletion/", StringComparison.OrdinalIgnoreCase))
                {
                    context.Request.Path = "/account-deletion/index.html";
                }
                else if (path.Equals("/privacy-policy", StringComparison.OrdinalIgnoreCase)
                    || path.Equals("/privacy-policy/", StringComparison.OrdinalIgnoreCase))
                {
                    context.Request.Path = "/privacy-policy/index.html";
                }

                await next();
            });

            // Persistent uploads (outside the deploy folder) must be registered before the
            // wwwroot provider. A missing file falls through, so legacy wwwroot/uploads
            // files are still served by the middleware below.
            UsePersistentUploadFiles(app);

            app.UseStaticFiles(new StaticFileOptions
            {
                OnPrepareResponse = PreparePublicAssetHeaders
            });

            // Before authentication so OPTIONS preflight succeeds without a JWT.
            app.UseCors(CorsServiceCollectionExtensions.FlutterWebPolicyName);

            app.UseRateLimiter();
            app.UseAuthentication();
            app.UseAuthorization();

            // After auth so JWT claims are available when populating tenant scope.
            app.UseMiddleware<TenantContextPopulationMiddleware>();

            return app;
        }

        public static WebApplication MapApplicationEndpoints(this WebApplication app)
        {
            app.MapControllers();

            // Belt-and-suspenders: if static rewrite/file serving is unavailable, still expose
            // the compliance pages anonymously for GET and HEAD (store crawlers use both).
            MapAnonymousHtmlFile(app, "/account-deletion", "account-deletion", "index.html");
            MapAnonymousHtmlFile(app, "/privacy-policy", "privacy-policy", "index.html");

            var swaggerEnabled = app.IsSwaggerEnabled();
            app.MapMethods(
                    "/",
                    new[] { "GET", "HEAD" },
                    () => swaggerEnabled ? Results.Redirect("/swagger") : Results.NoContent())
                .AllowAnonymous();

            return app;
        }

        /// <summary>
        /// Serves <c>/uploads</c> from the deploy-safe directory when that directory is
        /// not already <c>wwwroot/uploads</c>. Missing files call the next middleware.
        /// </summary>
        private static void UsePersistentUploadFiles(WebApplication app)
        {
            var webRoot = app.Environment.WebRootPath
                ?? Path.Combine(app.Environment.ContentRootPath, "wwwroot");
            string uploadsRoot;
            try
            {
                uploadsRoot = UploadStorageLocation.ResolveRoot(webRoot, app.Environment.ContentRootPath);
                Directory.CreateDirectory(uploadsRoot);
            }
            catch (Exception ex)
            {
                app.Logger.LogError(
                    ex,
                    "Upload directory could not be created. Newly uploaded images will not be saved.");
                return;
            }

            var legacyUploads = Path.GetFullPath(Path.Combine(webRoot, "uploads"));
            var persistent = Path.GetFullPath(uploadsRoot);
            if (string.Equals(
                    persistent.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar),
                    legacyUploads.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar),
                    StringComparison.OrdinalIgnoreCase))
            {
                return;
            }

            app.UseStaticFiles(new StaticFileOptions
            {
                FileProvider = new PhysicalFileProvider(persistent),
                RequestPath = "/uploads",
                OnPrepareResponse = PreparePublicAssetHeaders
            });
        }

        private static void PreparePublicAssetHeaders(StaticFileResponseContext ctx)
        {
            // UseStaticFiles short-circuits before UseCors. Flutter Web loads member/
            // servant/stock images cross-origin from this API host, so public asset paths need
            // an ACAO header here. These paths are intentionally public read-only files.
            var path = ctx.Context.Request.Path.Value ?? string.Empty;
            if (path.StartsWith("/uploads", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("/images", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("/account-deletion", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("/privacy-policy", StringComparison.OrdinalIgnoreCase))
            {
                ctx.Context.Response.Headers["Access-Control-Allow-Origin"] = "*";
                ctx.Context.Response.Headers["Access-Control-Allow-Headers"] = "*";
                ctx.Context.Response.Headers["Access-Control-Allow-Methods"] = "GET, HEAD, OPTIONS";
            }
        }

        private static void MapAnonymousHtmlFile(
            WebApplication app,
            string route,
            string folder,
            string fileName)
        {
            app.MapMethods(
                    route,
                    new[] { "GET", "HEAD" },
                    (IWebHostEnvironment environment) =>
                    {
                        var webRoot = environment.WebRootPath
                            ?? Path.Combine(environment.ContentRootPath, "wwwroot");
                        var fullPath = Path.Combine(webRoot, folder, fileName);
                        return Results.File(fullPath, "text/html; charset=utf-8");
                    })
                .AllowAnonymous();
        }
    }
}
