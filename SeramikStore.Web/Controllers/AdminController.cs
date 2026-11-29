    using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using SeramikStore.Contracts.Admin;
using SeramikStore.Contracts.Order;
using SeramikStore.Entities;
using SeramikStore.Services;
using SeramikStore.Services.Email;
using System.Data;
using System.Globalization;

namespace SeramikStore.Web.Controllers
{
    public class AdminController : Controller
    {

        private readonly IAppLogService _appLogService;
        private readonly INotificationService _notificationService;
        private readonly IEmailService _emailService;
        private readonly IUserService _userService;
        private readonly IShippingSettingService _shippingSettingService;

        public AdminController(IAppLogService appLogService, INotificationService notificationService, 
            IEmailService emailService, IUserService userService,
            IShippingSettingService shippingSettingService
            )
        {
            _appLogService = appLogService;
            _notificationService = notificationService;
            _emailService = emailService;
            _userService = userService;
            _shippingSettingService = shippingSettingService;
        }

        [HttpGet]
        public IActionResult Index()
        {
            var role = HttpContext.Session.GetString("session_RoleName");
            if (role != "Admin")
                return RedirectToAction("Index", "Home");

            //return View("~/Views/Admin/Index.cshtml");
            //return View("Index");
            return View();
        }

        [HttpGet]
        public IActionResult Customers()
        {
            var role = HttpContext.Session.GetString("session_RoleName");
            if (role != "Admin")
                return RedirectToAction("Index", "Home");

            var customers = _userService.GetAll()
                .Where(u => u.RoleName == "Customer")
                .ToList();


            return View(customers);
        }

        public IActionResult AppLogs(string level = null)
        {
            var role = HttpContext.Session.GetString("session_RoleName");
            if (role != "Admin")
                return RedirectToAction("Index", "Home");

            var logs = _appLogService.GetRecent(200);

            if (!string.IsNullOrEmpty(level))
                logs = logs.Where(x => x.LogLevel == level).ToList();

            return View(logs);
        }

        [HttpPost]
        public async Task<IActionResult> TestNotification()
        {
            var role = HttpContext.Session.GetString("session_RoleName");
            if (role != "Admin")
                return Json(new { success = false, message = "Yetkisiz erişim." });

            try
            {
                await _notificationService.SendToAdmin(
                    "🔔 Test Bildirimi",
                    $"Bu bir test bildirimidir. Tarih: {DateTime.Now:dd.MM.yyyy HH:mm:ss}"
                );
                return Json(new { success = true });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = ex.Message });
            }
        }

        [HttpPost]
        public async Task<IActionResult> TestEmail()
        {
            var role = HttpContext.Session.GetString("session_RoleName");
            if (role != "Admin")
                return Json(new { success = false, message = "Yetkisiz erişim." });

            var email = HttpContext.Session.GetString("session_Email");
            if (string.IsNullOrEmpty(email))
                return Json(new { success = false, message = "Session'da email bulunamadı." });

            try
            {
                await _emailService.SendAsync(
                    email,
                    "Test Email  ",
                    $@"<h3>Test Email</h3>
               <p>Bu bir test emailidir.</p>
               <p>Tarih: {DateTime.Now:dd.MM.yyyy HH:mm:ss}</p>
               <p>Gönderen: Admin Panel</p>"
                );
                return Json(new { success = true });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = ex.Message });
            }
        }

        // =====================================================================
        // A) AdminController'a eklenecekler
        //    Admin yetki kontrolü AdminController'da zaten (class seviyesinde filtre/attribute ile) varsa
        //    yeni action'lar onu otomatik kullanır. Yoksa diğer admin action'larında kullandığın
        //    kontrolün aynısını buraya da ekle.
        // =====================================================================

        // Dosyanın en üstüne (yoksa):
        // using System.Globalization;
        // using SeramikStore.Contracts.Admin;
        // using SeramikStore.Services;

        // Constructor'a ekle:
        //   private readonly IShippingSettingService _shippingSettingService;
        //   ... ctor parametresi: IShippingSettingService shippingSettingService
        //   ... ctor içinde: _shippingSettingService = shippingSettingService;
        // (_appLogService zaten AppLogs action'ı için varsa tekrar ekleme)

        [HttpGet]
        public IActionResult ShippingSettings()
        {
            return View(_shippingSettingService.GetAll());
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> ShippingSettings(string currencyCode, string cargoAmount)
        {
            var userId = HttpContext.Session.GetInt32("session_UserId") ?? 0;

            currencyCode = (currencyCode ?? "").Trim().ToUpperInvariant();
            if (string.IsNullOrWhiteSpace(currencyCode) || currencyCode.Length > 10)
            {
                TempData["Error"] = "Geçerli bir para birimi kodu giriniz (örn. TL).";
                return RedirectToAction(nameof(ShippingSettings));
            }

            // "12,50" ve "12.50" ikisini de kabul et
            var normalized = (cargoAmount ?? "").Trim().Replace(',', '.');
            if (!decimal.TryParse(normalized, NumberStyles.Number, CultureInfo.InvariantCulture, out var amount)
                || amount < 0 || amount >= 10000000m)
            {
                TempData["Error"] = "Kargo tutarı 0 veya daha büyük geçerli bir sayı olmalıdır (örn. 50 veya 49,90).";
                return RedirectToAction(nameof(ShippingSettings));
            }
            amount = Math.Round(amount, 2);

            var old = _shippingSettingService.GetAll()
                .FirstOrDefault(x => x.CurrencyCode == currencyCode)?.CargoAmount;

            _shippingSettingService.Save(currencyCode, amount, userId);

            await _appLogService.InfoAsync("Admin", "ShippingSettings",
                $"Kargo ücreti güncellendi: {currencyCode} {(old.HasValue ? old.Value.ToString("0.00", CultureInfo.InvariantCulture) : "(yeni)")} -> {amount.ToString("0.00", CultureInfo.InvariantCulture)}");

            TempData["Success"] = $"{currencyCode} için kargo ücreti {amount.ToString("N2", CultureInfo.CurrentCulture)} olarak kaydedildi.";
            return RedirectToAction(nameof(ShippingSettings));
        }



    }
}


