using Microsoft.AspNetCore.Mvc;
using SeramikStore.Services;
using SeramikStore.Web.Filters;
using SeramikStore.Web.ViewModels;

namespace SeramikStore.Web.Controllers
{
    /// <summary>İndirim kuponu üretme, izleme ve kart yazdırma (yönetici).</summary>
    [RoleAuthorize("Admin")]
    public class CouponController : Controller
    {
        private readonly ICouponService _couponService;
        private readonly IAppLogService _appLogService;

        public CouponController(ICouponService couponService, IAppLogService appLogService)
        {
            _couponService = couponService;
            _appLogService = appLogService;
        }

        private int CurrentUserId => HttpContext.Session.GetInt32("session_UserId") ?? 0;

        [HttpGet]
        public IActionResult Index()
        {
            // Varsayılan son gün: gelecek ayın sonu
            var firstOfMonth = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1);
            return View(BuildIndex(new CouponBatchCreateViewModel { ValidUntil = firstOfMonth.AddMonths(2).AddDays(-1) }));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create([Bind(Prefix = "Form")] CouponBatchCreateViewModel form)
        {
            var dto = form.ToDto();
            var error = ModelState.IsValid
                ? _couponService.Validate(dto)
                : "Formda geçersiz bir değer var. Adet, oran ve tarihi kontrol edin.";
            if (error != null)
            {
                ViewBag.FormError = error;
                return View(nameof(Index), BuildIndex(form));
            }

            var id = _couponService.CreateBatch(dto, CurrentUserId);
            await _appLogService.InfoAsync("Coupon", "Create",
                $"Kupon partisi üretildi: #{id} {dto.Name}, {dto.Quantity} adet, %{dto.DiscountPercent}{(dto.FreeShipping ? " + ücretsiz kargo" : "")}, son gün {dto.ValidUntil:dd.MM.yyyy}");

            TempData["Success"] = "Kuponlar üretildi. Şimdi kartları yazdırabilirsiniz.";
            return RedirectToAction(nameof(Detail), new { id });
        }

        [HttpGet]
        public IActionResult Detail(int id)
        {
            var batch = _couponService.GetBatch(id);
            if (batch == null)
                return BatchNotFound();

            return View(new CouponBatchDetailViewModel
            {
                Batch = CouponBatchViewModel.From(batch),
                Coupons = _couponService.GetCoupons(id).Select(CouponItemViewModel.From).ToList()
            });
        }

        [HttpGet]
        public IActionResult Print(int id)
        {
            var batch = _couponService.GetBatch(id);
            if (batch == null)
                return BatchNotFound();

            return View(new CouponPrintViewModel
            {
                Batch = CouponBatchViewModel.From(batch),
                Codes = _couponService.GetCoupons(id)
                    .Where(c => !c.IsCancelled && c.OrderId == null)
                    .Select(c => c.Code)
                    .ToList(),
                BaseUrl = $"{Request.Scheme}://{Request.Host}/kupon/",
                SiteHost = Request.Host.Value ?? "",
                IsLocalSite = Request.Host.Host is "localhost" or "127.0.0.1"
            });
        }

        /// <summary>Kuponun geçerli olduğu ürünlerin seçimi.</summary>
        [HttpGet]
        public IActionResult Products()
        {
            return View(_couponService.GetProducts().Select(CouponProductViewModel.From).ToList());
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Products(List<int> productIds)
        {
            if (!ModelState.IsValid)
                return RedirectToAction(nameof(Products));

            _couponService.SetEligibleProducts(productIds);
            await _appLogService.InfoAsync("Coupon", "Products", $"Kuponun geçerli olduğu ürünler güncellendi: {productIds.Count} ürün");

            TempData["Success"] = "Kuponun geçerli olduğu ürünler kaydedildi.";
            return RedirectToAction(nameof(Products));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> SetCancelled(int batchId, int couponId, bool isCancelled)
        {
            if (!ModelState.IsValid)
                return RedirectToAction(nameof(Index));

            if (_couponService.SetCancelled(batchId, couponId, isCancelled))
            {
                await _appLogService.InfoAsync("Coupon", "SetCancelled",
                    $"Kupon {(isCancelled ? "iptal edildi" : "yeniden açıldı")}: #{couponId} (parti #{batchId})");
                TempData["Success"] = isCancelled ? "Kupon iptal edildi." : "Kupon yeniden açıldı.";
            }
            else
            {
                TempData["Error"] = "Kupon değiştirilemedi; kullanılmış olabilir.";
            }

            return RedirectToAction(nameof(Detail), new { id = batchId });
        }

        private CouponIndexViewModel BuildIndex(CouponBatchCreateViewModel form) => new()
        {
            Form = form,
            Batches = _couponService.GetBatches().Select(CouponBatchViewModel.From).ToList(),
            EligibleProductCount = _couponService.GetProducts().Count(p => p.IsCouponEligible)
        };

        private IActionResult BatchNotFound()
        {
            TempData["Error"] = "Kupon partisi bulunamadı.";
            return RedirectToAction(nameof(Index));
        }
    }
}
