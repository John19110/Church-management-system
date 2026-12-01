namespace Church.BLL.Utilities;

/// <summary>
/// Resolves the directory where <c>IFileStorage</c> writes public uploads.
/// </summary>
public static class UploadStorageLocation
{
    /// <summary>
    /// Local development keeps files under <c>wwwroot/uploads</c>, which
    /// <c>UseStaticFiles</c> already serves.
    /// On Azure App Service, <c>az webapp deploy --clean true</c> replaces
    /// <c>/home/site/wwwroot</c> (and that folder is read-only when the app runs
    /// from a package). <c>/home</c> survives deploys and restarts, so new
    /// uploads go to <c>/home/data/church-uploads</c>.
    /// Override with <c>CHURCH_UPLOADS_ROOT</c>.
    /// </summary>
    public static string ResolveRoot(
        string? webRootPath,
        string? contentRootPath,
        string? configuredRoot = null,
        bool? runningOnAppService = null,
        string? homeDirectory = null)
    {
        var configured = configuredRoot ?? Environment.GetEnvironmentVariable("CHURCH_UPLOADS_ROOT");
        if (!string.IsNullOrWhiteSpace(configured))
            return Path.GetFullPath(configured);

        var onAppService = runningOnAppService
            ?? !string.IsNullOrEmpty(Environment.GetEnvironmentVariable("WEBSITE_SITE_NAME"));
        if (onAppService)
        {
            var home = homeDirectory ?? Environment.GetEnvironmentVariable("HOME");
            if (string.IsNullOrWhiteSpace(home))
                home = "/home";
            return Path.GetFullPath(Path.Combine(home, "data", "church-uploads"));
        }

        var webRoot = !string.IsNullOrWhiteSpace(webRootPath)
            ? webRootPath
            : Path.Combine(
                string.IsNullOrWhiteSpace(contentRootPath)
                    ? Directory.GetCurrentDirectory()
                    : contentRootPath,
                "wwwroot");
        return Path.GetFullPath(Path.Combine(webRoot, "uploads"));
    }
}
