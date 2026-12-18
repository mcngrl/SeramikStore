using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Localization;
using SeramikStore.Services;
using SeramikStore.Web.Localization;
using SeramikStore.Web.ViewModels;

namespace SeramikStore.Web.Controllers
{
    /// <summary>
    /// "Benim için Üret" üst sınırını aşan adetler için e-posta ile teklif isteği.
    /// </summary>
    public class QuoteController : Controller
    {
        private const string LastSentKey = "quote_last_sent";
        private static readonly TimeSpan MinInterval = TimeSpan.FromSeconds(60);

        private readonly IProductService _productService;
        private readonly IProductImageService _productImageService;
        private readonly IQuoteRequestService _quoteRequestService;
        private readonly INotificationService _notificationService;
        private readonly IAppLogService _appLogService;
        private readonly IStringLocalizer<AccountResource> _localizer;

        public QuoteController(
            IProductService productService,
            IProductImageService productImageService,
            IQuoteRequestService quoteRequestService,
            INotificationService notificationService,
            IAppLogService appLogService,
            IStringLocalizer<AccountResource> localizer)
        {
            _productService = productService;
            _productImageService = productImageService;
            _quoteRequestService = quoteRequestService;
            _notificationService = notificationService;
            _appLogService = appLogService;
            _localizer = localizer;
        }

        [HttpGet]
        [ActionName("Request")]
        public IActionResult RequestForm(int? productId, int? quantity)
        {
            var vm = new QuoteRequestViewModel
            {
                ProductId = productId,
                Quantity = quantity is > 0 ? quantity.Value : 1,
                FullName = HttpContext.Session.GetString("session_UserFullName") ?? "",
                Email = HttpContext.Session.GetString("session_Email") ?? ""
            };

            FillProduct(vm);
            if (vm.ProductId.HasValue && vm.ProductName == null)
                vm.ProductId = null; // geçersiz ürün: genel teklif isteği

            // Misafir kullanıcının adı "Misafir" olarak tutulur, formu boş açalım
            if (vm.FullName.Trim() == "Misafir")
                vm.FullName = "";

            return View(vm);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [ActionName("Request")]
        public async Task<IActionResult> RequestForm(QuoteRequestViewModel vm)
        {
            // Bot tuzağı doluysa sessizce başarılı göster
            if (!string.IsNullOrEmpty(vm.Website))
                return RedirectToAction(nameof(Sent));

            FillProduct(vm);

            if (!ModelState.IsValid)
                return View(vm);

            var lastSent = HttpContext.Session.GetString(LastSentKey);
            if (DateTime.TryParse(lastSent, null, System.Globalization.DateTimeStyles.RoundtripKind, out var last)
                && DateTime.UtcNow - last < MinInterval)
            {
                ModelState.AddModelError("", _localizer["Az önce bir teklif isteği gönderdiniz. Lütfen biraz sonra tekrar deneyin."]);
                return View(vm);
            }

            try
            {
                await _quoteRequestService.SendAsync(new QuoteRequestDto
                {
                    ProductId = vm.ProductId,
                    ProductCode = vm.ProductCode,
                    ProductName = vm.ProductName,
                    Quantity = vm.Quantity,
                    FullName = vm.FullName.Trim(),
                    Email = vm.Email.Trim(),
                    Phone = vm.Phone?.Trim(),
                    Note = vm.Note?.Trim(),
                    RequestIp = HttpContext.Connection.RemoteIpAddress?.ToString()
                });
            }
            catch (Exception ex)
            {
                await _appLogService.ErrorAsync("Quote", "Request", "Teklif isteği gönderilemedi", ex);
                ModelState.AddModelError("", _localizer["Teklif isteğiniz şu anda gönderilemedi. Lütfen daha sonra tekrar deneyin."]);
                return View(vm);
            }

            HttpContext.Session.SetString(LastSentKey, DateTime.UtcNow.ToString("O"));

            try
            {
                await _notificationService.SendToAdmin(
                    "📩 Teklif İsteği",
                    $"{vm.FullName.Trim()}: {vm.ProductName ?? "Ürün"} x {vm.Quantity}");
            }
            catch (Exception ex)
            {
                await _appLogService.ErrorAsync("Quote", "Request", "Teklif bildirimi gönderilemedi", ex);
            }

            return RedirectToAction(nameof(Sent));
        }

        [HttpGet]
        public IActionResult Sent()
        {
            return View();
        }

        private void FillProduct(QuoteRequestViewModel vm)
        {
            if (!vm.ProductId.HasValue)
                return;

            var product = _productService.ProductGetById(vm.ProductId.Value);
            if (product == null || product.Id == 0)
                return;

            vm.ProductName = product.ProductName;
            vm.ProductCode = product.ProductCode;
            vm.MaxMadeToOrderQty = product.MaxMadeToOrderQty;

            var image = _productImageService.GetByProductId(product.Id).FirstOrDefault();
            vm.ProductImage = image?.ThumbPath ?? image?.ImagePath;
        }
    }
}
