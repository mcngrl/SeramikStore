#nullable enable
using SeramikStore.Entities;
using SeramikStore.Services;

namespace SeramikStore.Web.Infrastructure
{
    /// <summary>Ürün videosunun dosyalarını ve kaydını birlikte yönetir.</summary>
    public interface IProductVideoProcessor
    {
        ProductVideo? Get(int productId);

        /// <summary>Video uygunsa (ya da seçilmemişse) null, değilse hata mesajı.</summary>
        string? Validate(IFormFile? video);

        /// <summary>Videoyu kaydedip ürüne bağlar, varsa eskisini siler. Kaydedilemezse false döner.</summary>
        bool Save(int productId, IFormFile video, IFormFile? poster);

        /// <summary>Ürünün videosunu (kayıt ve dosyalar) kaldırır; kaldırılacak video yoksa false döner.</summary>
        bool Remove(int productId);

        /// <summary>Yalnızca dosyaları siler (kayıt ürünle birlikte silindiğinde).</summary>
        void DeleteFiles(ProductVideo? video);
    }

    public class ProductVideoProcessor : IProductVideoProcessor
    {
        private readonly IProductVideoService _videoService;
        private readonly IVideoFileStore _store;
        private readonly ILogger<ProductVideoProcessor> _logger;

        public ProductVideoProcessor(IProductVideoService videoService, IVideoFileStore store, ILogger<ProductVideoProcessor> logger)
        {
            _videoService = videoService;
            _store = store;
            _logger = logger;
        }

        public ProductVideo? Get(int productId) => _videoService.GetByProductId(productId);

        public string? Validate(IFormFile? video) =>
            video == null ? null : _store.Validate(video, VideoRules.Product);

        public bool Save(int productId, IFormFile video, IFormFile? poster)
        {
            var saved = new ProductVideo { ProductId = productId };
            ProductVideo? previous;
            try
            {
                previous = _videoService.GetByProductId(productId);
                saved.VideoPath = _store.Save(video, VideoRules.Product);
                saved.PosterPath = _store.SavePoster(poster, VideoRules.Product);
                _videoService.Save(saved);
            }
            catch (Exception ex)
            {
                // Ürünün kendisi kaydedildi; video yüzünden hata sayfası gösterilmez
                _logger.LogError(ex, "Product video could not be saved: {ProductId}", productId);
                DeleteFiles(saved);
                return false;
            }

            DeleteFiles(previous);
            return true;
        }

        public bool Remove(int productId)
        {
            var video = _videoService.GetByProductId(productId);
            if (video == null)
                return false;

            _videoService.Delete(productId);
            DeleteFiles(video);
            return true;
        }

        public void DeleteFiles(ProductVideo? video)
        {
            if (video == null)
                return;
            _store.Delete(video.VideoPath, VideoRules.Product);
            _store.Delete(video.PosterPath, VideoRules.Product);
        }
    }
}
