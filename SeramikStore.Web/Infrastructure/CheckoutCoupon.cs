using SeramikStore.Contracts.Coupon;
using SeramikStore.Services;
using SeramikStore.Services.DTOs;

namespace SeramikStore.Web.Infrastructure
{
    /// <summary>
    /// Müşterinin girdiği ya da QR ile okuttuğu kupon. Kod çerezde saklanır (üye olduktan sonra da kalsın diye);
    /// geçerliliği her sayfada sunucuda yeniden kontrol edilir.
    /// </summary>
    public class CheckoutCoupon
    {
        private const string CookieName = "coupon_code";

        private readonly IHttpContextAccessor _accessor;
        private readonly ICouponService _couponService;

        public CheckoutCoupon(IHttpContextAccessor accessor, ICouponService couponService)
        {
            _accessor = accessor;
            _couponService = couponService;
        }

        private HttpContext Context => _accessor.HttpContext!;

        public void Remember(string normalizedCode)
        {
            Context.Response.Cookies.Append(CookieName, normalizedCode, new CookieOptions
            {
                Expires = DateTimeOffset.UtcNow.AddDays(60),
                HttpOnly = true,
                Secure = Context.Request.IsHttps,
                SameSite = SameSiteMode.Lax,
                IsEssential = true
            });
        }

        public void Forget() => Context.Response.Cookies.Delete(CookieName);

        /// <summary>Saklanan kupon varsa sepete uygular. Artık kullanılamayan kod unutulur (durumu cart.Coupon'da kalır).</summary>
        public void Apply(CartResultDto cart)
        {
            var code = CouponCode.Normalize(Context.Request.Cookies[CookieName]);
            if (code == null || cart.Summary == null || cart.Items.Count == 0)
                return;

            var userId = Context.Session.GetInt32("session_UserId");
            if (userId is null || UserSession.IsGuest(Context.Session))
            {
                cart.Coupon = new CartCouponDto { Code = code, Status = CartCouponStatus.MembersOnly };
                return;
            }

            _couponService.ApplyToCart(cart, userId.Value, code);
            if (cart.Coupon!.IsDead)
                Forget();
        }
    }
}
