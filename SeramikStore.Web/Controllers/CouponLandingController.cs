using Microsoft.AspNetCore.Mvc;
using SeramikStore.Services;
using SeramikStore.Web.Infrastructure;
using SeramikStore.Web.ViewModels;

namespace SeramikStore.Web.Controllers
{
    /// <summary>Karttaki QR kodun açtığı sayfa (herkese açık).</summary>
    public class CouponLandingController : Controller
    {
        private readonly ICouponService _couponService;
        private readonly CheckoutCoupon _checkoutCoupon;

        public CouponLandingController(ICouponService couponService, CheckoutCoupon checkoutCoupon)
        {
            _couponService = couponService;
            _checkoutCoupon = checkoutCoupon;
        }

        [HttpGet("/kupon/{code?}")]
        public IActionResult Index(string? code)
        {
            // Kodun gerçekten var olup olmadığı burada bilerek söylenmez: sayfa kod denemek için kullanılamasın
            var normalized = CouponCode.Normalize(code);
            if (normalized != null)
                _checkoutCoupon.Remember(normalized);

            return View("~/Views/Coupon/Landing.cshtml", new CouponLandingViewModel
            {
                Code = normalized,
                IsMember = HttpContext.Session.GetInt32("session_UserId").HasValue
                    && !UserSession.IsGuest(HttpContext.Session),
                Products = _couponService.GetProducts()
                    .Where(p => p.IsCouponEligible && p.IsVisibleOnSite)
                    .Select(CouponProductViewModel.From)
                    .ToList()
            });
        }
    }
}
