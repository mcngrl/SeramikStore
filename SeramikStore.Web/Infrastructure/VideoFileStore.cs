#nullable enable
using SkiaSharp;

namespace SeramikStore.Web.Infrastructure
{
    /// <summary>Bir video alanının yükleme kuralları.</summary>
    public record VideoRules(string UrlPrefix, long MaxBytes, int MaxSeconds, double IdealRatio)
    {
        public const long ProductMaxBytes = 25L * 1024 * 1024;
        public const long BannerMaxBytes = 15L * 1024 * 1024;

        /// <summary>Ürün videosu: kare (1:1).</summary>
        public static readonly VideoRules Product = new("/uploads/product-videos/", ProductMaxBytes, 30, 1);

        /// <summary>Banner videosu: yatay (16:9).</summary>
        public static readonly VideoRules Banner = new("/uploads/banner-videos/", BannerMaxBytes, 15, 16d / 9);

        public int MaxMegabytes => (int)(MaxBytes / (1024 * 1024));
    }

    /// <summary>Video dosyalarını denetler, wwwroot/uploads altına kaydeder ve siler.</summary>
    public interface IVideoFileStore
    {
        /// <summary>Video uygunsa null, değilse kullanıcıya gösterilecek hata mesajı.</summary>
        string? Validate(IFormFile video, VideoRules rules);

        /// <summary>Videoyu kaydeder ve site içi yolunu döner.</summary>
        string Save(IFormFile video, VideoRules rules);

        /// <summary>Kapak karesini WebP olarak kaydeder; okunamazsa null döner.</summary>
        string? SavePoster(IFormFile? poster, VideoRules rules);

        /// <summary>Bu kuralın klasöründeki dosyayı siler; başka yollar yok sayılır.</summary>
        void Delete(string? path, VideoRules rules);
    }

    public class VideoFileStore : IVideoFileStore
    {
        private const long MaxPosterBytes = 5L * 1024 * 1024;
        private const int PosterWidth = 1080;

        // Dışa aktarılan "30 saniyelik" video birkaç kare uzun olabilir
        private const double DurationTolerance = 0.5;

        private readonly IWebHostEnvironment _env;
        private readonly ILogger<VideoFileStore> _logger;

        public VideoFileStore(IWebHostEnvironment env, ILogger<VideoFileStore> logger)
        {
            _env = env;
            _logger = logger;
        }

        public string? Validate(IFormFile video, VideoRules rules)
        {
            if (video.Length == 0)
                return "Video dosyası boş.";
            if (video.Length > rules.MaxBytes)
                return $"Video en fazla {rules.MaxMegabytes} MB olabilir.";

            Mp4Info? info;
            using (var stream = video.OpenReadStream())
                info = Mp4Inspector.Read(stream);

            if (info == null)
                return "Video okunamadı. MP4 (H.264) formatında bir dosya seçin.";
            if (!info.IsH264)
                return "Bu videonun formatı her tarayıcıda açılmaz. Videoyu MP4 (H.264) olarak dışa aktarıp yeniden seçin.";
            if (info.DurationSeconds > rules.MaxSeconds + DurationTolerance)
                return $"Video en fazla {rules.MaxSeconds} saniye olabilir.";

            return null;
        }

        public string Save(IFormFile video, VideoRules rules)
        {
            var fileName = Guid.NewGuid().ToString("N") + ".mp4";
            var path = Path.Combine(EnsureFolder(rules), fileName);
            try
            {
                using var output = File.Create(path);
                video.CopyTo(output);
            }
            catch
            {
                TryDelete(path); // yarım kalan dosya sunucuda kalmasın
                throw;
            }
            return rules.UrlPrefix + fileName;
        }

        public string? SavePoster(IFormFile? poster, VideoRules rules)
        {
            if (poster == null || poster.Length == 0 || poster.Length > MaxPosterBytes)
                return null;

            var fileName = Guid.NewGuid().ToString("N") + "_poster.webp";
            var path = Path.Combine(EnsureFolder(rules), fileName);
            try
            {
                using var stream = poster.OpenReadStream();
                using SKBitmap bitmap = ProductImageProcessor.LoadOrientedBitmap(stream);
                ProductImageProcessor.SaveWebp(bitmap, path, PosterWidth, 0, 80, false);
                return rules.UrlPrefix + fileName;
            }
            catch (Exception ex)
            {
                // Kapak zorunlu değil: yoksa ana resim gösterilir
                _logger.LogWarning(ex, "Video poster could not be processed");
                TryDelete(path);
                return null;
            }
        }

        public void Delete(string? path, VideoRules rules)
        {
            if (string.IsNullOrEmpty(path) || !path.StartsWith(rules.UrlPrefix, StringComparison.OrdinalIgnoreCase))
                return;

            // Sadece dosya adı kullanılır: yol içinde ".." ile klasör dışına çıkılamaz
            TryDelete(Path.Combine(Folder(rules), Path.GetFileName(path)));
        }

        private string Folder(VideoRules rules) =>
            Path.Combine(_env.WebRootPath, rules.UrlPrefix.Trim('/').Replace('/', Path.DirectorySeparatorChar));

        private string EnsureFolder(VideoRules rules) => Directory.CreateDirectory(Folder(rules)).FullName;

        private void TryDelete(string path)
        {
            try
            {
                if (File.Exists(path))
                    File.Delete(path);
            }
            catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
            {
                // Dosya o anda izleniyor olabilir; artık dosya sunucuda kalır
                _logger.LogWarning(ex, "Video file could not be deleted: {Path}", path);
            }
        }
    }
}
