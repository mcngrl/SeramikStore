using Microsoft.AspNetCore.Mvc;
using SeramikStore.Entities;
using SeramikStore.Services;
using SeramikStore.Web.Filters;
using SeramikStore.Web.Infrastructure;

[RoleAuthorize("Admin")]
public class ProductImageController : Controller
{
    private readonly IProductImageService _productImageService;
    private readonly IProductImageProcessor _imageProcessor;
    private readonly IWebHostEnvironment _env;

    public ProductImageController(
        IProductImageService productImageService,
        IProductImageProcessor imageProcessor,
        IWebHostEnvironment env)
    {
        _productImageService = productImageService;
        _imageProcessor = imageProcessor;
        _env = env;
    }

    // Ürüne ait resimler
    public IActionResult Index(int productId)
    {
        ViewBag.ProductId = productId;

        var images = _productImageService.GetByProductId(productId);

        return View(images);
    }

    // Resim yükleme
    [HttpPost]
    [ValidateAntiForgeryToken]
    [RequestSizeLimit(ProductImageLimits.MaxRequestBytes)]
    [RequestFormLimits(MultipartBodyLengthLimit = ProductImageLimits.MaxRequestBytes)]
    public IActionResult Upload(
        int productId,
        List<IFormFile> images,
        bool isMain = false)
    {
        if (images == null || images.Count == 0)
        {
            TempData["Error"] = "Lütfen en az bir resim seçiniz.";
            return RedirectToAction("Index", new { productId });
        }

        var result = _imageProcessor.AddImages(productId, images, isMain ? 0 : null);

        TempData["Success"] = result.Skipped > 0
            ? $"{result.Uploaded} resim yüklendi, {result.Skipped} dosya resim olarak okunamadığı veya 20 MB'tan büyük olduğu için atlandı."
            : $"{result.Uploaded} resim başarıyla yüklendi.";

        return RedirectToAction("Index", new { productId });
    }

    // Ana resim belirleme
    public IActionResult SetMain(int productId, int imageId)
    {
        _productImageService.SetMainImage(productId, imageId);

        return RedirectToAction("Index", new { productId });
    }

    // Sıra güncelle
    [HttpPost]
    public IActionResult UpdateOrder(
        int id,
        int displayOrder,
        int productId)
    {
        var image = new ProductImage
        {
            Id = id,
            DisplayOrder = displayOrder
        };

        _productImageService.Update(image);

        return RedirectToAction("Index", new { productId });
    }

    // Tek resim silme
    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult Delete(int id, int productId)
    {
        var image = _productImageService.GetById(id);

        if (image != null)
        {
            _imageProcessor.DeleteImage(image);
        }

        TempData["Success"] = "Resim silindi.";

        return RedirectToAction("Index", new { productId });
    }

    // Çoklu resim silme
    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult DeleteMultiple(
        List<int> imageIds,
        int productId)
    {
        if (imageIds == null || !imageIds.Any())
        {
            TempData["Error"] =
                "Lütfen en az bir resim seçiniz.";

            return RedirectToAction("Index", new { productId });
        }

        int deletedCount = 0;

        foreach (var id in imageIds)
        {
            var image = _productImageService.GetById(id);

            if (image == null)
                continue;

            _imageProcessor.DeleteImage(image);

            deletedCount++;
        }

        TempData["Success"] =
            $"{deletedCount} resim silindi.";

        return RedirectToAction("Index", new { productId });
    }
}
