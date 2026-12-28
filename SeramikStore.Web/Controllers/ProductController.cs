using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using SeramikStore.Entities;
using SeramikStore.Services;
using SeramikStore.Services.DTOs;
using SeramikStore.Web.Filters;
using SeramikStore.Web.Infrastructure;
using SeramikStore.Web.ViewModels;
using System.Collections.Generic;
using System.Globalization;

[RoleAuthorize("Admin")]
public class ProductController : Controller
{
    private readonly IProductService _productService;
    private readonly ICurrencyService _currencyService;
    private readonly IProductImageService _productImageService;
    private readonly ICategoryService _categoryService;
    private readonly IFcmService _fcmService;
    private readonly ICartService _cartService;
    private readonly IOrderService _orderService;
    private readonly IProductImageProcessor _imageProcessor;
    private readonly IProductVideoProcessor _videoProcessor;

    public ProductController(IProductService productService, ICurrencyService currencyService,
        IProductImageService productImageService, ICategoryService categoryService, IFcmService fcmService, ICartService cartService, IOrderService orderService,
        IProductImageProcessor imageProcessor, IProductVideoProcessor videoProcessor)
    {
        _imageProcessor = imageProcessor;
        _videoProcessor = videoProcessor;
        _productService = productService;
        _currencyService = currencyService;
        _productImageService = productImageService;
        _categoryService = categoryService;
        _fcmService = fcmService;
        _cartService = cartService;
        _orderService = orderService;
    }

    [RoleAuthorize("Admin")]
    public IActionResult Index(int? highlight)
    {
        // Yeni eklenen / düzenlenen ürünün satırına odaklanmak için
        ViewBag.HighlightId = highlight;
        return View(_productService.ProductListForAdmin());
    }

    /// <summary>Ürün sıralama ekranı. categoryId = 0: "Tüm Ürünler" sırası.</summary>
    [HttpGet]
    public IActionResult Sort(int categoryId = 0)
    {
        var categories = _categoryService.List();
        if (categoryId != 0 && categories.All(c => c.Id != categoryId))
            return RedirectToAction(nameof(Sort), new { categoryId = 0 });

        return View(new ProductSortViewModel
        {
            CategoryId = categoryId,
            Categories = categories
                .Select(c => new SelectListItem { Value = c.Id.ToString(), Text = c.Name })
                .ToList(),
            Products = _productService.ProductListForSort(categoryId)
        });
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult SaveSort([FromBody] ProductSortSaveViewModel model)
    {
        if (!ModelState.IsValid)
            return BadRequest(ModelState);

        _productService.SaveSort(model.CategoryId, model.ProductIds);
        return Json(new { success = true });
    }

    [HttpPost]
    [RoleAuthorize("Admin")]
    public IActionResult SaveFcmToken([FromBody] FcmTokenDto dto)
    {
        if (string.IsNullOrEmpty(dto.Token))
            return BadRequest();


        var email = HttpContext.Session.GetString("session_Email");

        _fcmService.SaveToken(dto.Token, dto.UserAgent, dto.DeviceName, email);

        return Ok();
    }

    [HttpGet]
    public IActionResult Create()
    {
        var model = new ProductCreateViewModel
        {
            // Product = new Product(),
            Currencies = _currencyService.CurrencyList()
                        .Select(x => new SelectListItem
                        {
                            Value = x.Id.ToString(),
                            Text = $"{x.Code} - {x.Name}"
                        }).ToList(),

            Categories = _categoryService.List()
                        .Select(x => new SelectListItem
                        {
                            Value = x.Id.ToString(),
                            Text = x.Name.ToString()
                        }).ToList(),
        };

        return View(model);
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    [RequestSizeLimit(ProductImageLimits.MaxRequestBytes)]
    [RequestFormLimits(MultipartBodyLengthLimit = ProductImageLimits.MaxRequestBytes)]
    public IActionResult Create(ProductCreateViewModel model)
    {
        if (model.Images != null && model.Images.Count > ProductImageLimits.MaxFilesPerRequest)
            ModelState.AddModelError(nameof(model.Images), $"Tek seferde en fazla {ProductImageLimits.MaxFilesPerRequest} resim yükleyebilirsiniz.");

        if (_videoProcessor.Validate(model.Video) is string videoError)
            ModelState.AddModelError(nameof(model.Video), videoError);

        if (!ModelState.IsValid)
        {
            if (model.Images is { Count: > 0 })
                ModelState.AddModelError(nameof(model.Images), "Güvenlik nedeniyle tarayıcı seçtiğiniz resimleri tekrar gösteremez; lütfen resimleri yeniden seçin.");

            if (model.Video != null)
                ModelState.AddModelError(nameof(model.Video), "Güvenlik nedeniyle tarayıcı seçtiğiniz videoyu tekrar gösteremez; lütfen videoyu yeniden seçin.");

            model.Currencies = _currencyService.CurrencyList()
                .Select(x => new SelectListItem
                {
                    Value = x.Id.ToString(),
                    Text = $"{x.Code} - {x.Name}"
                }).ToList();

            model.Categories = _categoryService.List()
            .Select(x => new SelectListItem
            {
                Value = x.Id.ToString(),
                Text = x.Name.ToString()
            }).ToList();

            return View(model);
        }

    
        var unitPrice = decimal.Parse(
            model.UnitPrice.Replace(".", "").Replace(",", "."),
            CultureInfo.InvariantCulture);



        var product = new Product
        {
            ProductCode = model.ProductCode,
            ProductName = model.ProductName,
            ProductDesc = model.ProductDesc,
            UnitPrice = unitPrice,
            CurrencyId = model.CurrencyId,
            AvailableForSale = model.AvailableForSale,
            StockAmount = model.StockAmount,
            IsReproducible = model.IsReproducible,
            MaxMadeToOrderQty = model.MaxMadeToOrderQty,
        };

        int newProductId = _productService.InsertProduct(product);

        _productService.SaveProductCategories(newProductId, model.SelectedCategoryIds);

        // Resimler: seçilen ana resim yoksa ilk resim ana resim olur
        var imageCount = model.Images?.Count ?? 0;
        var mainIndex = model.MainImageIndex is int m && m >= 0 && m < imageCount ? m : 0;
        var upload = _imageProcessor.AddImages(newProductId, model.Images, imageCount > 0 ? mainIndex : null);

        TempData["Success"] = upload.Skipped > 0
            ? $"Ürün kaydedildi. {upload.Uploaded} resim yüklendi, {upload.Skipped} dosya resim olarak okunamadığı veya 20 MB'tan büyük olduğu için atlandı."
            : upload.Uploaded > 0
                ? $"Ürün {upload.Uploaded} resimle birlikte kaydedildi."
                : "Ürün kaydedildi.";

        if (model.Video != null)
            TempData["Success"] += " " + SaveVideo(newProductId, model.Video, model.VideoPoster);

        return RedirectToAction(nameof(Index), new { highlight = newProductId });
    }


    /// <summary>Videoyu kaydeder ve sonuç mesajını döner. Video önceden doğrulanmış olmalıdır.</summary>
    private string SaveVideo(int productId, IFormFile video, IFormFile? poster) =>
        _videoProcessor.Save(productId, video, poster)
            ? "Video yüklendi."
            : "Video kaydedilemedi; ürünü düzenleyip videoyu yeniden yükleyin.";

    [HttpGet]
    public IActionResult Edit(int id)
    {
        var product = _productService.ProductGetById(id);

        if (product == null)
        {
            return NotFound(); // veya RedirectToAction("Index")
        }

        var video = _videoProcessor.Get(product.Id);

        var model = new ProductEditViewModel
        {
            Id = product.Id,
            ProductCode = product.ProductCode,
            ProductName = product.ProductName,
            ProductDesc = product.ProductDesc,
            UnitPrice = product.UnitPrice.ToString("N2", new CultureInfo("tr-TR")),
            CurrencyId = product.CurrencyId,
            AvailableForSale = product.AvailableForSale,
            StockAmount = product.StockAmount,
            IsReproducible = product.IsReproducible,
            MaxMadeToOrderQty = product.MaxMadeToOrderQty,

            Currencies = _currencyService.CurrencyList()
                .Select(x => new SelectListItem
                {
                    Value = x.Id.ToString(),
                    Text = $"{x.Code} - {x.Name}"
                })
                .ToList(),

            Categories = _categoryService.List()
                        .Select(x => new SelectListItem
                        {
                            Value = x.Id.ToString(),
                            Text = x.Name.ToString()
                        }).ToList(),

            SelectedCategoryIds = product.SelectedCategoryIds,
            ExistingImages = LoadImageItems(product.Id),
            CurrentVideoPath = video?.VideoPath,
            CurrentVideoPosterPath = video?.PosterPath
        };
        return View(model);
    }

    private List<ProductImageItemViewModel> LoadImageItems(int productId) =>
        _productImageService.GetByProductId(productId)
            .Select(x => new ProductImageItemViewModel
            {
                Id = x.Id,
                ImagePath = x.ImagePath,
                ThumbPath = x.ThumbPath,
                IsMain = x.IsMain
            }).ToList();

    [HttpPost]
    [ValidateAntiForgeryToken]
    [RequestSizeLimit(ProductImageLimits.MaxRequestBytes)]
    [RequestFormLimits(MultipartBodyLengthLimit = ProductImageLimits.MaxRequestBytes)]
    public IActionResult Edit(ProductEditViewModel model)
    {
        if (model.Images != null && model.Images.Count > ProductImageLimits.MaxFilesPerRequest)
            ModelState.AddModelError(nameof(model.Images), $"Tek seferde en fazla {ProductImageLimits.MaxFilesPerRequest} resim yükleyebilirsiniz.");

        if (_videoProcessor.Validate(model.Video) is string videoError)
            ModelState.AddModelError(nameof(model.Video), videoError);

        if (!ModelState.IsValid)
        {
            if (model.Images is { Count: > 0 })
                ModelState.AddModelError(nameof(model.Images), "Güvenlik nedeniyle tarayıcı seçtiğiniz yeni resimleri tekrar gösteremez; lütfen yeni resimleri yeniden seçin.");

            if (model.Video != null)
                ModelState.AddModelError(nameof(model.Video), "Güvenlik nedeniyle tarayıcı seçtiğiniz videoyu tekrar gösteremez; lütfen videoyu yeniden seçin.");

            // Mevcut resimler veritabanından yeniden okunur (silme işaretleri sıfırlanır)
            model.ExistingImages = LoadImageItems(model.Id);

            var currentVideo = _videoProcessor.Get(model.Id);
            model.CurrentVideoPath = currentVideo?.VideoPath;
            model.CurrentVideoPosterPath = currentVideo?.PosterPath;

            model.Currencies = _currencyService.CurrencyList()
                .Select(x => new SelectListItem
                {
                    Value = x.Id.ToString(),
                    Text = $"{x.Code} - {x.Name}"
                }).ToList();

            model.Categories = _categoryService.List()
            .Select(x => new SelectListItem
            {
                Value = x.Id.ToString(),
                Text = x.Name.ToString()
            }).ToList();

            return View(model);
        }

        var unitPrice = decimal.Parse(
            model.UnitPrice.Replace(".", "").Replace(",", "."),
            CultureInfo.InvariantCulture
        );

        var product = new Product
        {
            Id = model.Id,
            ProductCode = model.ProductCode,
            ProductName = model.ProductName,
            ProductDesc = model.ProductDesc,
            UnitPrice = unitPrice,
            CurrencyId = model.CurrencyId,
            AvailableForSale = model.AvailableForSale,
            StockAmount = model.StockAmount,
            IsReproducible = model.IsReproducible,
            MaxMadeToOrderQty = model.MaxMadeToOrderQty
        };

        _productService.UpdateProduct(product);

        _productService.SaveProductCategories(model.Id, model.SelectedCategoryIds);

        // Resimler: sil, sırala, yenileri ekle, ana resmi ayarla
        var images = _imageProcessor.UpdateImages(model.Id, model.DeleteImageIds, model.ImageOrder, model.Images, model.MainImageKey);

        var parts = new List<string> { "Ürün güncellendi." };
        if (images.Uploaded > 0) parts.Add($"{images.Uploaded} resim eklendi.");
        if (images.Deleted > 0) parts.Add($"{images.Deleted} resim silindi.");
        if (images.Skipped > 0) parts.Add($"{images.Skipped} dosya resim olarak okunamadığı veya 20 MB'tan büyük olduğu için atlandı.");
        // Video: yenisi seçildiyse eskisinin yerine geçer
        if (model.Video != null)
            parts.Add(SaveVideo(model.Id, model.Video, model.VideoPoster));
        else if (model.RemoveVideo && _videoProcessor.Remove(model.Id))
            parts.Add("Video kaldırıldı.");

        TempData["Success"] = string.Join(" ", parts);

        return RedirectToAction("Index", new { highlight = model.Id });
    }


    [HttpGet]
    public IActionResult Delete(int id)
    {
        SeramikStore.Services.DTOs.ProductDetailDto product = _productService.ProductGetById(id);
        if (product == null)
            return NotFound();

        return View(product);
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult DeleteConfirmed(int id)
    {


        List<ProductImage> images = _productImageService.GetByProductId(id);

        if (images.Any())
        {
            ModelState.AddModelError("", "Bu ürüne ait resim bulunduğu için silinemez.");

            var product = _productService.ProductGetById(id);
            return View("Delete", product);
        }


        if (_cartService.IsProductInCart(id))
        {
            ModelState.AddModelError("", "Bu ürün sepette bulunduğu için silinemez.");
            var product = _productService.ProductGetById(id);
            return View("Delete", product);
        }

        if (_orderService.IsProductInOrder(id))
        {
            ModelState.AddModelError("", "Bu ürün bir siparişte bulunduğu için silinemez.");
            var product = _productService.ProductGetById(id);
            return View("Delete", product);
        }

        // Kayıt ürünle birlikte silinir (CASCADE); dosyalar silme başarılı olunca kaldırılır
        var video = _videoProcessor.Get(id);
        _productService.DeleteProduct(id);
        _videoProcessor.DeleteFiles(video);
            TempData["Success"] = "Product deleted successfully.";
            return RedirectToAction(nameof(Index));



    }






}
