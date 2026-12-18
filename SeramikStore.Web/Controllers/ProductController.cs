using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using SeramikStore.Entities;
using SeramikStore.Services;
using SeramikStore.Services.DTOs;
using SeramikStore.Web.Filters;
using SeramikStore.Web.ViewModels;
using System.Collections.Generic;
using System.Globalization;

public class ProductController : Controller
{
    private readonly IProductService _productService;
    private readonly ICurrencyService _currencyService;
    private readonly IProductImageService _productImageService;
    private readonly ICategoryService _categoryService;
    private readonly IFcmService _fcmService;
    private readonly ICartService _cartService;
    private readonly IOrderService _orderService;

    public ProductController(IProductService productService, ICurrencyService currencyService,
        IProductImageService productImageService, ICategoryService categoryService, IFcmService fcmService, ICartService cartService, IOrderService orderService)
    {
        _productService = productService;
        _currencyService = currencyService;
        _productImageService = productImageService;
        _categoryService = categoryService;
        _fcmService = fcmService;
        _cartService = cartService;
        _orderService = orderService;
    }

    [RoleAuthorize("Admin")]
    public IActionResult Index()
    {
        
        return View(_productService.ProductListForAdmin());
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
    public IActionResult Create(ProductCreateViewModel model)
    {
        if (!ModelState.IsValid)
        {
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

        return RedirectToAction(nameof(Index));
    }


    [HttpGet]
    public IActionResult Edit(int id)
    {
        var product = _productService.ProductGetById(id);

        if (product == null)
        {
            return NotFound(); // veya RedirectToAction("Index")
        }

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

            SelectedCategoryIds = product.SelectedCategoryIds
        };
        return View(model);
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult Edit(ProductEditViewModel model)
    {
        if (!ModelState.IsValid)
        {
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

        return RedirectToAction("Index");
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

        _productService.DeleteProduct(id);
            TempData["Success"] = "Product deleted successfully.";
            return RedirectToAction(nameof(Index));



    }






}
