using Church.API.Services.Implementations;
using Church.BLL.Utilities;
using Microsoft.AspNetCore.Hosting;
using Microsoft.Extensions.FileProviders;
using Moq;

namespace Church.Tests;

public sealed class ImageStorageTests
{
    [Theory]
    [InlineData("http://127.0.0.1:5000/uploads/stock/a.jpg", "stock/a.jpg", "/uploads/stock/a.jpg")]
    [InlineData("https://example.test/uploads/stock/a.jpg", null, "/uploads/stock/a.jpg")]
    [InlineData(null, "stock/a.jpg", "/uploads/stock/a.jpg")]
    [InlineData("stock/a.jpg", null, "/uploads/stock/a.jpg")]
    [InlineData(null, "members/a.jpg", "/uploads/members/a.jpg")]
    [InlineData(null, "servants/a.jpg", "/uploads/servants/a.jpg")]
    [InlineData(null, "photo.jpg", "/images/photo.jpg")]
    [InlineData(null, null, null)]
    public void Normalizer_maps_stock_keys_to_uploads(string? imageUrl, string? fileName, string? expected)
    {
        Assert.Equal(expected, ImageUrlNormalizer.ToPublicRelativePath(imageUrl, fileName));
    }

    [Fact]
    public void Local_root_stays_under_wwwroot_uploads()
    {
        var root = UploadStorageLocation.ResolveRoot(
            webRootPath: Path.Combine("C:", "app", "wwwroot"),
            contentRootPath: Path.Combine("C:", "app"),
            configuredRoot: "",
            runningOnAppService: false);

        Assert.EndsWith(
            Path.Combine("wwwroot", "uploads"),
            root,
            StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public void App_service_root_is_outside_the_deploy_folder()
    {
        var root = UploadStorageLocation.ResolveRoot(
            webRootPath: "/home/site/wwwroot/wwwroot",
            contentRootPath: "/home/site/wwwroot",
            configuredRoot: " ",
            runningOnAppService: true,
            homeDirectory: "/home");

        Assert.DoesNotContain(
            $"{Path.DirectorySeparatorChar}wwwroot{Path.DirectorySeparatorChar}",
            root,
            StringComparison.OrdinalIgnoreCase);
        Assert.EndsWith(
            Path.Combine("data", "church-uploads"),
            root,
            StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public void Configured_root_wins()
    {
        var configured = Path.Combine(Path.GetTempPath(), "church-uploads-config");
        var root = UploadStorageLocation.ResolveRoot(
            webRootPath: Path.Combine("C:", "app", "wwwroot"),
            contentRootPath: null,
            configuredRoot: configured,
            runningOnAppService: true,
            homeDirectory: "/home");

        Assert.Equal(Path.GetFullPath(configured), root);
    }

    [Fact]
    public void Public_url_is_a_relative_uploads_path()
    {
        var env = new Mock<IWebHostEnvironment>();
        env.SetupGet(e => e.WebRootPath).Returns(Path.Combine("C:", "app", "wwwroot"));
        env.SetupGet(e => e.ContentRootPath).Returns(Path.Combine("C:", "app"));
        env.SetupGet(e => e.WebRootFileProvider).Returns(new NullFileProvider());

        var storage = new LocalFileStorage(env.Object);

        Assert.Equal("/uploads/stock/abc.jpg", storage.GetPublicUrl("stock/abc.jpg"));
        Assert.Equal("/uploads/stock/abc.jpg", storage.GetPublicUrl("\\stock\\abc.jpg"));
    }
}
