#nullable enable

namespace SeramikStore.Web.Infrastructure
{
    public enum BannerImageKind
    {
        /// <summary>Masaüstü: en fazla 1920px genişlik.</summary>
        Desktop,

        /// <summary>Mobil: en fazla 800px genişlik.</summary>
        Mobile
    }

    /// <summary>
    /// Ana sayfa banner resimlerini wwwroot/uploads/banners altına WebP olarak kaydeder ve siler.
    /// Kırpma yapılmaz; carousel resmi ekranda object-fit: cover ile gösterir.
    /// </summary>
    public interface IBannerImageProcessor
    {
        bool IsAcceptable(IFormFile? image);

        /// <summary>Resmi kaydeder ve site içi yolunu döner (ör. /uploads/banners/abc.webp).</summary>
        string Save(IFormFile image, BannerImageKind kind);

        /// <summary>
        /// Yüklenmiş banner dosyasını siler. Sadece /uploads/banners altındakiler silinir;
        /// /images/banner altındaki ilk (seed) resimlere dokunulmaz.
        /// </summary>
        void Delete(string? imagePath);
    }

    public class BannerImageProcessor : IBannerImageProcessor
    {
        public const long MaxFileBytes = 20L * 1024 * 1024;

        /// <summary>Masaüstü resmi, mobil resim ve video birlikte yüklenebilir.</summary>
        public const long MaxRequestBytes = 2 * MaxFileBytes + VideoRules.BannerMaxBytes + 1024 * 1024;

        private const string UploadUrlPrefix = "/uploads/banners/";

        private readonly IWebHostEnvironment _env;
        private readonly ILogger<BannerImageProcessor> _logger;

        public BannerImageProcessor(IWebHostEnvironment env, ILogger<BannerImageProcessor> logger)
        {
            _env = env;
            _logger = logger;
        }

        private string UploadFolder => Path.Combine(_env.WebRootPath, "uploads", "banners");

        public bool IsAcceptable(IFormFile? image) =>
            image != null
            && image.Length > 0
            && image.Length <= MaxFileBytes
            && (image.ContentType?.StartsWith("image/", StringComparison.OrdinalIgnoreCase) ?? false);

        public string Save(IFormFile image, BannerImageKind kind)
        {
            Directory.CreateDirectory(UploadFolder);

            var suffix = kind == BannerImageKind.Mobile ? "_mobile" : "";
            var fileName = Guid.NewGuid().ToString("N") + suffix + ".webp";
            var maxWidth = kind == BannerImageKind.Mobile ? 800 : 1920;

            using var stream = image.OpenReadStream();
            using var bitmap = ProductImageProcessor.LoadOrientedBitmap(stream);

            ProductImageProcessor.SaveWebp(bitmap, Path.Combine(UploadFolder, fileName), maxWidth, 0, 82, false);

            return UploadUrlPrefix + fileName;
        }

        public void Delete(string? imagePath)
        {
            if (string.IsNullOrEmpty(imagePath)
                || !imagePath.StartsWith(UploadUrlPrefix, StringComparison.OrdinalIgnoreCase))
                return;

            // Sadece dosya adı kullanılır: yol içinde ".." ile klasör dışına çıkılamaz
            var path = Path.Combine(UploadFolder, Path.GetFileName(imagePath));
            try
            {
                if (File.Exists(path))
                    File.Delete(path);
            }
            catch (IOException ex)
            {
                _logger.LogWarning(ex, "Banner image file could not be deleted: {Path}", path);
            }
        }
    }
}
