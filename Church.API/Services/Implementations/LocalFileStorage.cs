using Church.API.Services.Interfaces;
using Church.BLL.Services;
using Church.BLL.Utilities;

namespace Church.API.Services.Implementations
{
    public class LocalFileStorage : IFileStorage
    {
        private readonly IWebHostEnvironment _env;

        public LocalFileStorage(IWebHostEnvironment env)
        {
            _env = env;
        }

        public async Task<string> SaveImageAsync(IFormFile file, CancellationToken ct = default, string foldername = default)
        {
            var ext = await ImageUploadValidator.ValidateAndGetExtensionAsync(file);

            var uploads = Path.Combine(UploadsRoot, foldername);
            Directory.CreateDirectory(uploads);

            var fileName = $"{Guid.NewGuid()}{ext}";
            var fullPath = Path.Combine(uploads, fileName);

            await using var stream = File.Create(fullPath);
            await file.CopyToAsync(stream, ct);

            // key saved in DB: "{folder}/{guid}.ext"
            return $"{foldername}/{fileName}";
        }

        public string GetPublicUrl(string key)
        {
            // Relative path, same contract as servant uploads. Clients join this to the
            // active API host. An absolute URL built from Request.Scheme/Host is http
            // behind Azure TLS termination and points at the wrong host after a move.
            var normalized = (key ?? string.Empty).Replace('\\', '/').TrimStart('/');
            return $"/uploads/{normalized}";
        }

        public Task DeleteAsync(string key, CancellationToken ct = default)
        {
            if (string.IsNullOrWhiteSpace(key))
                return Task.CompletedTask;

            TryDeleteUnder(UploadsRoot, key);

            var legacy = Path.Combine(LegacyWebRoot, "uploads");
            if (!PathsEqual(legacy, UploadsRoot))
                TryDeleteUnder(legacy, key);

            return Task.CompletedTask;
        }

        private string UploadsRoot =>
            UploadStorageLocation.ResolveRoot(_env.WebRootPath, _env.ContentRootPath);

        private string LegacyWebRoot =>
            _env.WebRootPath ?? Path.Combine(_env.ContentRootPath, "wwwroot");

        private static void TryDeleteUnder(string uploadsRoot, string key)
        {
            var root = Path.GetFullPath(uploadsRoot);
            var fullPath = Path.GetFullPath(
                Path.Combine(root, key.Replace("/", Path.DirectorySeparatorChar.ToString()).Replace("\\", Path.DirectorySeparatorChar.ToString())));

            // Containment check: a key holding "../" segments would otherwise delete arbitrary
            // files outside the uploads directory.
            var prefix = root.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar)
                + Path.DirectorySeparatorChar;
            if (!fullPath.StartsWith(prefix, StringComparison.Ordinal))
                return;

            if (File.Exists(fullPath))
                File.Delete(fullPath);
        }

        private static bool PathsEqual(string left, string right) =>
            string.Equals(
                Path.GetFullPath(left).TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar),
                Path.GetFullPath(right).TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar),
                StringComparison.OrdinalIgnoreCase);
    }
}
