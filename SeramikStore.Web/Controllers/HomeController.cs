using Google.Api.Gax.ResourceNames;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Localization;
using SeramikStore.Web.Localization;
using Microsoft.Build.Tasks.Deployment.Bootstrapper;
using Microsoft.IdentityModel.Logging;
using SeramikStore.Entities;
using SeramikStore.Services;
using SeramikStore.Services.DTOs;
using SeramikStore.Web.Filters;
using SeramikStore.Web.Models;
using SeramikStore.Web.ViewModels;
using System.Diagnostics;
using System.Globalization;
using System.Net.WebSockets;
using System.Runtime.Intrinsics.X86;

namespace SeramikStore.Web.Controllers
{
    public class HomeController : Controller
    {
        private readonly ILogger<HomeController> _logger;
        private IProductService _productservices;
        private ICartService _cartservices;
        private IProductImageService _productimageservice;
        private readonly IProductVideoService _productVideoService;
        private ICategoryService _categoryservice;
        private INotificationService _notificationService;
        private IAppLogService _appLogService;
        private readonly IFulfillmentSettingService _fulfillmentSettingService;
        private readonly IStringLocalizer<AccountResource> _localizer;
        public HomeController(ILogger<HomeController> logger, IProductService productservices,
            ICartService cartservices, IProductImageService productimageservice, ICategoryService categoryservice, INotificationService notificationService, IAppLogService appLogService,
            IFulfillmentSettingService fulfillmentSettingService, IStringLocalizer<AccountResource> localizer,
            IProductVideoService productVideoService)
        {
            _logger = logger;
            _productservices = productservices;
            _cartservices = cartservices;
            _productimageservice = productimageservice;
            _categoryservice = categoryservice;
            _notificationService = notificationService;
            _appLogService = appLogService;
            _fulfillmentSettingService = fulfillmentSettingService;
            _localizer = localizer;
            _productVideoService = productVideoService;
        }

        public IActionResult Index()
        {
            List<ProductListForHomeDto> productList = _productservices.ProductList(0);
            return View(productList);
        }

        public IActionResult Category(int id)
        {
            var vm = new ProductListByCategoryForHomeDto
            {
                CategoryId = id,
                ProductList = _productservices.ProductList(id) ?? new List<ProductListForHomeDto>()
            };

            // Kategori adı
            if (id == 0)
            {
                vm.CategoryName = "Tüm Ürünler";
            }
            else
            {
                var category = _categoryservice.GetById(id);

                if (category == null)
                {
                    return RedirectToAction("Index", "Home");
                }

                vm.CategoryName = category.Name;
            }

            // Ürün sayısı
            vm.ProductCount = vm.ProductList.Count;

            return View(vm);
        }

        public IActionResult Details(int id)
        {
            var vm = BuildDetailViewModel(id);
            if (vm == null)
                return RedirectToAction("Index", "Home");

            return View(vm);
        }

        private ProductDetail? BuildDetailViewModel(int id)
        {
            var product = _productservices.ProductGetById(id);
            if (product == null || product.Id == 0)
                return null;

            var shipping = _fulfillmentSettingService.Get();
            var images = _productimageservice.GetByProductId(id);
            var video = _productVideoService.GetByProductId(id);

            return new ProductDetail
            {
                Id = product.Id,
                ProductDesc = product.ProductDesc,
                ProductCode = product.ProductCode,
                ProductName = product.ProductName,
                UnitPrice = product.UnitPrice,
                CurrencyCode = product.CurrencyCode,
                CurrencySymbol = product.CurrencySymbol,
                StockAmount = product.StockAmount,
                AvailableForSale = product.AvailableForSale,
                CanMakeToOrder = product.CanMakeToOrder,
                MaxMadeToOrderQty = product.MaxMadeToOrderQty,
                InStockShipDays = shipping.InStockShipDays,
                MadeToOrderShipDays = shipping.MadeToOrderShipDays,
                ImagePaths = images.Select(x => x.ImagePath).ToList(),
                ThumbPaths = images.Select(x => x.ThumbPath).ToList(),
                VideoPath = video?.VideoPath,
                VideoPosterPath = video?.PosterPath ?? images.FirstOrDefault()?.ImagePath
            };
        }

        public IActionResult MesafeliSatis()
        {
            return View();
        }
        public IActionResult KVKK()
        {
            try
            {
            return View();
        }
            catch (Exception ex)
            {
                return Content(ex.ToString());
            }
        }
        public IActionResult CookiePolicy()
        {
            try
            {
            return View();
        }
            catch (Exception ex)
            {
                return Content(ex.ToString());
            }
        }

        public IActionResult About()
        {
            try
            {
            return View();
        }
            catch (Exception ex)
            {
                return Content(ex.ToString());
            }
        }
        public IActionResult Privacy()
        {
            try
            {
            return View();
        }
            catch (Exception ex)
            {
                return Content(ex.ToString());
            }
        }

        public IActionResult TicariIleti() => View();

        public IActionResult UyelikSozlesmesi()
        {
            try
            {
            return View();
        }
            catch (Exception ex)
            {
                return Content(ex.ToString());
            }
        }


        [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
        public IActionResult Error()
        {
            return View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
        }

        private string BuildStockNotice(ProductDetailDto product, int stock, int alreadyInCart)
        {
            var allInCart = alreadyInCart > 0 && alreadyInCart >= stock;

            if (product.CanMakeToOrder)
            {
                return allInCart
                    ? _localizer["Stoktaki {0} adedin tamamı zaten sepetinizde. Bu ürünü sizin için yeniden üretebiliriz; \"Benim için Üret\" düğmesine basmanız yeterli.", stock].Value
                    : _localizer["Stokta {0} adet var. Daha fazlasını sizin için yeniden üretebiliriz; \"Benim için Üret\" düğmesine basmanız yeterli.", Math.Max(0, stock - alreadyInCart)].Value;
            }

            return allInCart
                ? _localizer["Stoktaki {0} adedin tamamı zaten sepetinizde.", stock].Value
                : _localizer["Stokta {0} adet var. En fazla bu kadar ekleyebilirsiniz.", Math.Max(0, stock - alreadyInCart)].Value;
        }

        [HttpPost]
        public async Task<IActionResult> Cart(ProductDetail vm)
        {
            try
            {
                var product = _productservices.ProductGetById(vm.Id);
                var userId = HttpContext.Session.GetInt32("session_UserId");

                var result = vm.SplitOrder
                    ? _cartservices.AddToCartSplit(product, vm.Quantity, userId, GetOrCreateCartId())
                    : _cartservices.AddToCart(product, vm.Quantity, vm.MadeToOrder, userId, GetOrCreateCartId());

                switch (result.Status)
                {
                    case AddToCartStatus.ProductNotFound:
                        return RedirectToAction("Index", "Home");

                    case AddToCartStatus.InvalidQuantity:
                        TempData["Error"] = "Adet en az 1 olmalıdır";
                        return RedirectToAction("Details", "Home", new { id = vm.Id });

                    case AddToCartStatus.NotEnoughStock:
                        // Kırmızı hata yerine ürün sayfasında yol gösteren bir not göster
                        TempData["StockNotice"] = BuildStockNotice(product!, result.Limit, result.AlreadyInCart);
                        if (product!.CanMakeToOrder)
                            TempData["StockNoticeMto"] = true;
                        return RedirectToAction("Details", "Home", new { id = vm.Id });

                    case AddToCartStatus.MadeToOrderNotAvailable:
                        TempData["Error"] = "MadeToOrderNotAvailable";
                        return RedirectToAction("Details", "Home", new { id = vm.Id });

                    case AddToCartStatus.MadeToOrderLimitExceeded:
                        // Ürün başına üretim üst sınırı aşıldı: teklif isteğine yönlendir
                        TempData["Info"] = _localizer["Bu üründen en fazla {0} adet üretim siparişi verebilirsiniz. Daha fazlası için teklif isteyin.", result.Limit].Value;
                        return RedirectToAction("Request", "Quote",
                            new { productId = vm.Id, quantity = result.AlreadyInCart + (result.MadeToOrderQuantity > 0 ? result.MadeToOrderQuantity : vm.Quantity) });
                }

                if (result.Status == AddToCartStatus.AddedMadeToOrder)
                {
                    var days = _fulfillmentSettingService.Get().MadeToOrderShipDays;
                    TempData["Info"] = _localizer["Bu ürün sizin için üretilecek. Yeniden üretim siparişlerinde kargoya verilme süresi {0} iş günüdür.", days].Value;
                }
                else if (result.Status == AddToCartStatus.AddedSplit)
                {
                    var days = _fulfillmentSettingService.Get().MadeToOrderShipDays;
                    TempData["Info"] = _localizer["{0} adet stoktan, {1} adet sizin için üretilmek üzere sepete eklendi. Siparişinizin tamamı üretim bitince, {2} iş günü içinde birlikte kargoya verilir.", result.StockQuantity, result.MadeToOrderQuantity, days].Value;
                }

                try
                {
                    var userName = HttpContext.Session.GetString("session_UserFullName");
                    var displayName = string.IsNullOrEmpty(userName) ? "Misafir" : userName;
                    var title = result.Status is AddToCartStatus.AddedMadeToOrder or AddToCartStatus.AddedSplit ?"🛠️ Benim için Üret" : "🧺 Sepete Eklendi";
                    await _notificationService.SendToAdmin(
                        title,
                        $"{displayName} sepetine {product!.ProductName} ekledi."
                    );
                }
                catch (Exception ex)
                {
                    await _appLogService.ErrorAsync("Home", "Cart", @"Sepeye Ekleme Bildirim Hatası", ex);
                }

                // Added successfully: the cart's "Continue shopping" returns to the page the product was added from
                SeramikStore.Web.Infrastructure.CartReturnUrl.RememberReferer(HttpContext, vm.Id);
                return RedirectToAction("Summary", "Cart");
            }
            catch (Exception ex)
            {
                TempData["Error"] = $"{ex.Message} | {ex.InnerException?.Message}";
                await _appLogService.ErrorAsync("Home", "Cart", @"Sepete ekleme hatası",ex);

                return RedirectToAction("Details", "Home", new { id = vm.Id });
            }
        }

        private string GetOrCreateCartId()
        {
            const string cookieName = "cart_id";

            if (Request.Cookies[cookieName] != null)
                return Request.Cookies[cookieName];

            var cartId = Guid.NewGuid().ToString("N");

            Response.Cookies.Append(
                cookieName,
                cartId,
                new CookieOptions
                {
                    Expires = DateTimeOffset.UtcNow.AddDays(30),
                    HttpOnly = true,
                    Secure = true,
                    SameSite = SameSiteMode.Lax
                });

            return cartId;
        }



    }
}
