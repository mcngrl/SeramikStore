#nullable enable
using SeramikStore.Entities;
using SeramikStore.Services;
using SkiaSharp;

namespace SeramikStore.Web.Infrastructure
{
    public class ProductImageUploadResult
    {
        public int Uploaded { get; init; }
        public int Skipped { get; init; }

        /// <summary>Yüklenen dosyanın listedeki sırası → oluşan resim Id'si.</summary>
        public Dictionary<int, int> InsertedIds { get; init; } = new();
    }

    public class ProductImageUpdateResult
    {
        public int Deleted { get; init; }
        public int Uploaded { get; init; }
        public int Skipped { get; init; }
    }

    /// <summary>
    /// Ürün resmini wwwroot/uploads/products altına üç boyutta WebP olarak kaydeder
    /// (tam: 1200px, orta: 450x560, küçük: 200x200 kırpılmış) ve ürüne bağlar.
    /// </summary>
    public interface IProductImageProcessor
    {
        /// <summary>Resmi kaydeder ve tam boyutun site içi yolunu döner (ör. /uploads/products/abc.webp).</summary>
        string Save(IFormFile image);

        /// <summary>Dosya resim olarak kabul edilebilir mi (tür ve boyut).</summary>
        bool IsAcceptable(IFormFile image);

        /// <summary>
        /// Resimleri sırayla kaydedip ürüne ekler. mainIndex verilirse o sıradaki resim ana resim olur
        /// (o dosya yüklenemezse ilk yüklenen). Okunamayan ya da uygun olmayan dosyalar atlanır.
        /// </summary>
        ProductImageUploadResult AddImages(int productId, IList<IFormFile>? images, int? mainIndex, int startDisplayOrder = 0);

        /// <summary>Resmin dosyalarını (tam, orta, küçük) ve kaydını siler.</summary>
        void DeleteImage(ProductImage image);

        /// <summary>
        /// Düzenleme ekranındaki tüm resim değişikliklerini tek seferde uygular:
        /// silinecekleri siler, kalanları verilen sıraya dizer, yenileri sona ekler ve ana resmi ayarlar.
        /// mainKey: "e:{resimId}" mevcut resim, "n:{sıra}" yeni yüklenen resim. Ana resim silindiyse ilk resim ana olur.
        /// </summary>
        ProductImageUpdateResult UpdateImages(int productId, IList<int>? deleteIds, IList<int>? order,
            IList<IFormFile>? newImages, string? mainKey);
    }

    public class ProductImageProcessor : IProductImageProcessor
    {
        public const long MaxFileBytes = 20L * 1024 * 1024;

        private readonly IWebHostEnvironment _env;
        private readonly IProductImageService _productImageService;
        private readonly ILogger<ProductImageProcessor> _logger;

        public ProductImageProcessor(IWebHostEnvironment env, IProductImageService productImageService, ILogger<ProductImageProcessor> logger)
        {
            _env = env;
            _productImageService = productImageService;
            _logger = logger;
        }

        public ProductImageUploadResult AddImages(int productId, IList<IFormFile>? images, int? mainIndex, int startDisplayOrder = 0)
        {
            if (images == null || images.Count == 0)
                return new ProductImageUploadResult();

            int skipped = 0;
            var inserted = new Dictionary<int, int>();

            for (int i = 0; i < images.Count; i++)
            {
                var image = images[i];
                if (!IsAcceptable(image))
                {
                    skipped++;
                    continue;
                }

                string path;
                try
                {
                    path = Save(image);
                }
                catch (Exception ex)
                {
                    _logger.LogWarning(ex, "Product image could not be processed: {FileName}", image.FileName);
                    skipped++;
                    continue;
                }

                inserted[i] = _productImageService.Insert(new ProductImage
                {
                    ProductId = productId,
                    ImagePath = path,
                    IsMain = false,
                    DisplayOrder = startDisplayOrder + i
                });
            }

            // Ana resim: seçilen yüklenemediyse ilk yüklenen (SP diğerlerinin işaretini kaldırır)
            if (mainIndex.HasValue && inserted.Count > 0)
            {
                var mainId = inserted.TryGetValue(mainIndex.Value, out var id) ? id : inserted.OrderBy(x => x.Key).First().Value;
                _productImageService.SetMainImage(productId, mainId);
            }

            return new ProductImageUploadResult { Uploaded = inserted.Count, Skipped = skipped, InsertedIds = inserted };
        }

        public ProductImageUpdateResult UpdateImages(int productId, IList<int>? deleteIds, IList<int>? order,
            IList<IFormFile>? newImages, string? mainKey)
        {
            var existing = _productImageService.GetByProductId(productId);

            // Sadece bu ürüne ait resimler silinebilir
            var toDelete = existing.Where(x => deleteIds?.Contains(x.Id) == true).ToList();
            foreach (var image in toDelete)
                DeleteImage(image);

            // Kalanlar: ekranda gösterilen sıraya göre; sırada olmayanlar mevcut sıralarıyla sona
            var remaining = existing.Except(toDelete)
                .Select((img, idx) => new { img, idx })
                .OrderBy(x => order?.IndexOf(x.img.Id) is int p && p >= 0 ? p : int.MaxValue)
                .ThenBy(x => x.idx)
                .Select(x => x.img)
                .ToList();

            for (int i = 0; i < remaining.Count; i++)
            {
                if (remaining[i].DisplayOrder == i)
                    continue;
                remaining[i].DisplayOrder = i;
                _productImageService.Update(remaining[i]); // IsMain mevcut değeriyle korunur
            }

            var upload = AddImages(productId, newImages, mainIndex: null, startDisplayOrder: remaining.Count);

            // Ana resim
            int? mainId = null;
            if (mainKey?.StartsWith("e:") == true && int.TryParse(mainKey[2..], out var eid) && remaining.Any(x => x.Id == eid))
                mainId = eid;
            else if (mainKey?.StartsWith("n:") == true && int.TryParse(mainKey[2..], out var nIdx) && upload.InsertedIds.TryGetValue(nIdx, out var nid))
                mainId = nid;

            if (mainId == null && !remaining.Any(x => x.IsMain))
            {
                // Ana resim silindi ya da hiç yoktu: sıradaki ilk resim ana olur
                mainId = remaining.FirstOrDefault()?.Id
                         ?? (upload.InsertedIds.Count > 0 ? upload.InsertedIds.OrderBy(x => x.Key).First().Value : null);
            }

            if (mainId.HasValue)
                _productImageService.SetMainImage(productId, mainId.Value);

            return new ProductImageUpdateResult { Deleted = toDelete.Count, Uploaded = upload.Uploaded, Skipped = upload.Skipped };
        }

        public void DeleteImage(ProductImage image)
        {
            var uploadFolder = Path.Combine(_env.WebRootPath, "uploads", "products");
            var baseName = Path.GetFileNameWithoutExtension(Path.GetFileName(image.ImagePath));

            foreach (var file in new[] { baseName + ".webp", baseName + "_medium.webp", baseName + "_thumb.webp" })
            {
                var path = Path.Combine(uploadFolder, file);
                try
                {
                    if (File.Exists(path))
                        File.Delete(path);
                }
                catch (IOException ex)
                {
                    // Dosya kilitliyse kayıt yine silinir; artık dosya sunucuda kalır
                    _logger.LogWarning(ex, "Product image file could not be deleted: {Path}", path);
                }
            }

            _productImageService.Delete(image.Id);
        }

        public bool IsAcceptable(IFormFile image) =>
            image != null
            && image.Length > 0
            && image.Length <= MaxFileBytes
            && (image.ContentType?.StartsWith("image/", StringComparison.OrdinalIgnoreCase) ?? false);

        public string Save(IFormFile image)
        {
            var uploadFolder = Path.Combine(_env.WebRootPath, "uploads", "products");
            Directory.CreateDirectory(uploadFolder);

            var baseName = Guid.NewGuid().ToString("N");
            var fullFileName = baseName + ".webp";

            using var stream = image.OpenReadStream();
            using var originalBitmap = LoadOrientedBitmap(stream);

            // Ana fotoğraf: Maksimum 1200px genişlik
            SaveWebp(originalBitmap, Path.Combine(uploadFolder, fullFileName), 1200, 0, 82, false);

            // Orta fotoğraf: 450x560 sınırları içerisinde
            SaveWebp(originalBitmap, Path.Combine(uploadFolder, baseName + "_medium.webp"), 450, 560, 75, false);

            // Thumbnail: 200x200 kırpılmış
            SaveWebp(originalBitmap, Path.Combine(uploadFolder, baseName + "_thumb.webp"), 200, 200, 70, true);

            return $"/uploads/products/{fullFileName}";
        }

        // EXIF yön bilgisini düzelt
        internal static SKBitmap LoadOrientedBitmap(Stream stream)
        {
            using var memory = new MemoryStream();
            stream.CopyTo(memory);
    
            using var data = SKData.CreateCopy(memory.ToArray());
            using var codec = SKCodec.Create(data);
    
            var bitmap = SKBitmap.Decode(data);
    
            if (bitmap == null)
                throw new InvalidOperationException("Görsel okunamadı.");
    
            if (codec == null)
                return bitmap;
    
            var origin = codec.EncodedOrigin;
    
            if (origin == SKEncodedOrigin.TopLeft)
                return bitmap;
    
            int width = bitmap.Width;
            int height = bitmap.Height;
    
            bool swapDimensions =
                origin == SKEncodedOrigin.LeftTop ||
                origin == SKEncodedOrigin.RightTop ||
                origin == SKEncodedOrigin.RightBottom ||
                origin == SKEncodedOrigin.LeftBottom;
    
            int outputWidth = swapDimensions ? height : width;
            int outputHeight = swapDimensions ? width : height;
    
            var orientedBitmap = new SKBitmap(
                new SKImageInfo(outputWidth, outputHeight)
            );
    
            using (var canvas = new SKCanvas(orientedBitmap))
            {
                var matrix = new SKMatrix
                {
                    ScaleX = 1,
                    ScaleY = 1,
                    SkewX = 0,
                    SkewY = 0,
                    TransX = 0,
                    TransY = 0,
                    Persp0 = 0,
                    Persp1 = 0,
                    Persp2 = 1
                };
    
                switch (origin)
                {
                    case SKEncodedOrigin.TopRight:
                        matrix.ScaleX = -1;
                        matrix.TransX = width;
                        break;
    
                    case SKEncodedOrigin.BottomRight:
                        matrix.ScaleX = -1;
                        matrix.TransX = width;
                        matrix.ScaleY = -1;
                        matrix.TransY = height;
                        break;
    
                    case SKEncodedOrigin.BottomLeft:
                        matrix.ScaleY = -1;
                        matrix.TransY = height;
                        break;
    
                    case SKEncodedOrigin.LeftTop:
                        matrix.ScaleX = 0;
                        matrix.SkewX = 1;
                        matrix.SkewY = 1;
                        matrix.ScaleY = 0;
                        break;
    
                    case SKEncodedOrigin.RightTop:
                        matrix.ScaleX = 0;
                        matrix.SkewX = -1;
                        matrix.TransX = height;
                        matrix.SkewY = 1;
                        matrix.ScaleY = 0;
                        break;
    
                    case SKEncodedOrigin.RightBottom:
                        matrix.ScaleX = 0;
                        matrix.SkewX = -1;
                        matrix.TransX = height;
                        matrix.SkewY = -1;
                        matrix.ScaleY = 0;
                        matrix.TransY = width;
                        break;
    
                    case SKEncodedOrigin.LeftBottom:
                        matrix.ScaleX = 0;
                        matrix.SkewX = 1;
                        matrix.SkewY = -1;
                        matrix.ScaleY = 0;
                        matrix.TransY = width;
                        break;
                }
    
                canvas.SetMatrix(matrix);
                canvas.DrawBitmap(bitmap, 0, 0);
                canvas.Flush();
            }
    
            bitmap.Dispose();
    
            return orientedBitmap;
        }
    
        // WebP dönüştürme ve kaydetme
        internal static void SaveWebp(
            SKBitmap source,
            string filePath,
            int targetWidth,
            int targetHeight,
            int quality,
            bool cropToFill)
        {
            int outputWidth;
            int outputHeight;
    
            SKRect sourceRect;
            SKRect destinationRect;
    
            if (cropToFill)
            {
                outputWidth = targetWidth;
                outputHeight = targetHeight;
    
                float sourceRatio =
                    (float)source.Width / source.Height;
    
                float targetRatio =
                    (float)targetWidth / targetHeight;
    
                if (sourceRatio > targetRatio)
                {
                    float cropWidth = source.Height * targetRatio;
                    float left = (source.Width - cropWidth) / 2f;
    
                    sourceRect = new SKRect(
                        left, 0,
                        left + cropWidth,
                        source.Height
                    );
                }
                else
                {
                    float cropHeight = source.Width / targetRatio;
                    float top = (source.Height - cropHeight) / 2f;
    
                    sourceRect = new SKRect(
                        0, top,
                        source.Width,
                        top + cropHeight
                    );
                }
    
                destinationRect = new SKRect(
                    0, 0, outputWidth, outputHeight
                );
            }
            else
            {
                float scale = targetHeight <= 0
                    ? (float)targetWidth / source.Width
                    : Math.Min(
                        (float)targetWidth / source.Width,
                        (float)targetHeight / source.Height
                    );
    
                scale = Math.Min(1f, scale);
    
                outputWidth = Math.Max(
                    1, (int)Math.Round(source.Width * scale)
                );
    
                outputHeight = Math.Max(
                    1, (int)Math.Round(source.Height * scale)
                );
    
                sourceRect = new SKRect(
                    0, 0, source.Width, source.Height
                );
    
                destinationRect = new SKRect(
                    0, 0, outputWidth, outputHeight
                );
            }
    
            var info = new SKImageInfo(outputWidth, outputHeight);
    
            using var surface = SKSurface.Create(info);
    
            surface.Canvas.Clear(SKColors.Transparent);
    
            surface.Canvas.DrawBitmap(
                source,
                sourceRect,
                destinationRect,
                new SKSamplingOptions(
                    SKFilterMode.Linear,
                    SKMipmapMode.Linear
                )
            );
    
            using var result = surface.Snapshot();
    
            using var encoded = result.Encode(
                SKEncodedImageFormat.Webp,
                quality
            );
    
            if (encoded == null)
                throw new InvalidOperationException(
                    "WebP dönüştürme başarısız."
                );
    
            using var output = System.IO.File.Create(filePath);
    
            encoded.SaveTo(output);
        }
    }
}

namespace SeramikStore.Web.Infrastructure
{
    public static class ProductImageLimits
    {
        /// <summary>Tek istekte yüklenebilecek toplam boyut (birden fazla telefon fotoğrafı için).</summary>
        public const long MaxRequestBytes = 200L * 1024 * 1024;

        public const int MaxFilesPerRequest = 20;
    }
}
