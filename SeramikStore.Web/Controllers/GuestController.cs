using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Localization;
using Microsoft.Extensions.Options;
using SeramikStore.Services;
using SeramikStore.Services.Email;
using SeramikStore.Web.Infrastructure;
using SeramikStore.Web.Localization;
using SeramikStore.Web.Options;
using SeramikStore.Web.ViewModels.Guest;

namespace SeramikStore.Web.Controllers
{
    /// <summary>
    /// Üye olmadan devam: e-posta -> 6 haneli kod -> misafir kaydı ile oturum.
    /// Misafir kaydı şifresizdir ve giriş yapamaz; aynı e-postayla tekrar kod doğrulayan
    /// kişi aynı misafir kaydına (ve önceki siparişlerine) döner.
    /// </summary>
    public class GuestController : Controller
    {
        private const string PendingEmailKey = "guest_otp_email";

        private readonly IEmailOtpService _otp;
        private readonly IUserService _userService;
        private readonly ICartService _cartService;
        private readonly IEmailService _emailService;
        private readonly IStringLocalizer<AccountResource> _L;
        private readonly IStringLocalizer<EmailResource> _emailL;
        private readonly CompanyOptions _company;

        public GuestController(
            IEmailOtpService otp,
            IUserService userService,
            ICartService cartService,
            IEmailService emailService,
            IStringLocalizer<AccountResource> L,
            IStringLocalizer<EmailResource> emailL,
            IOptions<CompanyOptions> companyOptions)
        {
            _otp = otp;
            _userService = userService;
            _cartService = cartService;
            _emailService = emailService;
            _L = L;
            _emailL = emailL;
            _company = companyOptions.Value;
        }

        // ------------------------------------------------------------------
        // 1) E-posta
        // ------------------------------------------------------------------
        [HttpGet]
        public IActionResult Start(string? returnUrl = null)
        {
            // Üye zaten giriş yapmışsa bu ekrana gerek yok
            if (HttpContext.Session.GetInt32("session_UserId") != null && !UserSession.IsGuest(HttpContext.Session))
                return RedirectToLocal(returnUrl);

            return View(new GuestStartViewModel
            {
                ReturnUrl = returnUrl,
                Email = HttpContext.Session.GetString(PendingEmailKey) ?? ""
            });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Start(GuestStartViewModel model)
        {
            if (!ModelState.IsValid)
                return View(model);

            var email = EmailOtpService.Normalize(model.Email);

            // Bu e-postayla doğrulanmış üyelik varsa misafir kaydı açma, giriş yapsın
            if (HasVerifiedMember(email))
            {
                model.MemberExists = true;
                return View(model);
            }

            var send = await SendCodeAsync(email);
            if (!send.CanContinue)
            {
                ModelState.AddModelError(string.Empty, send.Message);
                return View(model);
            }

            HttpContext.Session.SetString(PendingEmailKey, email);
            TempData[send.IsInfo ? "Info" : "Success"] = send.Message;
            return RedirectToAction(nameof(Verify), new { returnUrl = model.ReturnUrl });
        }

        // ------------------------------------------------------------------
        // 2) Kod
        // ------------------------------------------------------------------
        [HttpGet]
        public IActionResult Verify(string? returnUrl = null)
        {
            var email = HttpContext.Session.GetString(PendingEmailKey);
            if (string.IsNullOrEmpty(email))
                return RedirectToAction(nameof(Start), new { returnUrl });

            return View(new GuestVerifyViewModel { Email = email, ReturnUrl = returnUrl });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult Verify(GuestVerifyViewModel model)
        {
            // Doğrulanan e-posta formdan değil Session'dan gelir
            var email = HttpContext.Session.GetString(PendingEmailKey);
            if (string.IsNullOrEmpty(email))
                return RedirectToAction(nameof(Start), new { returnUrl = model.ReturnUrl });

            model.Email = email;

            if (!ModelState.IsValid)
                return View(model);

            var result = _otp.Verify(email, EmailOtpService.PurposeGuestCheckout, model.Code);

            switch (result.Status)
            {
                case OtpVerifyStatus.Success:
                    break;

                case OtpVerifyStatus.WrongCode:
                    ModelState.AddModelError(nameof(model.Code),
                        string.Format(_L["Kod hatalı. {0} deneme hakkınız kaldı."].Value, result.RemainingAttempts));
                    return View(model);

                case OtpVerifyStatus.TooManyAttempts:
                    ModelState.AddModelError(nameof(model.Code),
                        _L["Çok fazla hatalı deneme yapıldı. Lütfen yeni kod isteyin."].Value);
                    return View(model);

                case OtpVerifyStatus.Expired:
                    ModelState.AddModelError(nameof(model.Code),
                        _L["Kodun süresi doldu. Lütfen yeni kod isteyin."].Value);
                    return View(model);

                default:
                    ModelState.AddModelError(nameof(model.Code),
                        _L["Geçerli bir kod bulunamadı. Lütfen yeni kod isteyin."].Value);
                    return View(model);
            }

            // Kod doğrulanırken bu e-postayla üyelik doğrulanmış olabilir
            if (HasVerifiedMember(email))
            {
                HttpContext.Session.Remove(PendingEmailKey);
                TempData["Info"] = _L["Bu e-posta adresiyle üyeliğiniz var. Lütfen giriş yapın."].Value;
                return RedirectToAction("Login", "Account", new { returnUrl = model.ReturnUrl });
            }

            var guest = _userService.GetOrCreateGuest(email, HttpContext.Connection.RemoteIpAddress?.ToString());

            UserSession.Set(HttpContext.Session, guest);
            HttpContext.Session.Remove(PendingEmailKey);

            // Giriş yapmadan doldurulan sepet misafir kaydına geçer
            if (Request.Cookies.TryGetValue("cart_id", out var cartToken))
            {
                _cartService.MergeAnonymousCartToUser(cartToken, guest.Id);
                Response.Cookies.Delete("cart_id");
            }

            TempData["Success"] = _L["E-posta adresiniz doğrulandı."].Value;
            return RedirectToLocal(model.ReturnUrl);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Resend(string? returnUrl = null)
        {
            var email = HttpContext.Session.GetString(PendingEmailKey);
            if (string.IsNullOrEmpty(email))
                return RedirectToAction(nameof(Start), new { returnUrl });

            var send = await SendCodeAsync(email);
            TempData[!send.CanContinue ? "Error" : send.IsInfo ? "Info" : "Success"] = send.Message;

            return RedirectToAction(nameof(Verify), new { returnUrl });
        }

        /// <summary>Misafir oturumunu kapatıp başka bir e-postayla başlamak için.</summary>
        [HttpGet]
        public IActionResult ChangeEmail(string? returnUrl = null)
        {
            HttpContext.Session.Remove(PendingEmailKey);
            return RedirectToAction(nameof(Start), new { returnUrl });
        }

        // ------------------------------------------------------------------

        private record SendResult(bool CanContinue, bool IsInfo, string Message);

        private async Task<SendResult> SendCodeAsync(string email)
        {
            var ip = HttpContext.Connection.RemoteIpAddress?.ToString();
            var r = _otp.RequestCode(email, EmailOtpService.PurposeGuestCheckout, ip);

            switch (r.Status)
            {
                case OtpRequestStatus.Sent:
                    try
                    {
                        // Kullanıcı kodu beklediği için gönderim beklenir; hata olursa ekranda söylenir
                        await _emailService.SendAsync(email,
                            string.Format(_emailL["GuestCodeSubject"].Value, r.Code),
                            BuildCodeEmail(r.Code!));
                    }
                    catch
                    {
                        // Hata EmailService içinde AppLogs'a yazıldı
                        return new SendResult(false, false,
                            _L["Kod gönderilemedi. Lütfen biraz sonra tekrar deneyin."].Value);
                    }
                    return new SendResult(true, false,
                        string.Format(_L["{0} adresine 6 haneli bir kod gönderdik."].Value, email));

                case OtpRequestStatus.TooSoon:
                    // Az önce kod gönderildi: yenisini göndermeden kod ekranına devam et
                    return new SendResult(true, true,
                        string.Format(_L["Kod az önce gönderildi. Yeni kod için {0} saniye bekleyin."].Value, r.WaitSeconds));

                default: // EmailLimit / IpLimit
                    return new SendResult(false, false,
                        _L["Çok fazla kod istendi. Lütfen bir saat sonra tekrar deneyin."].Value);
            }
        }

        private bool HasVerifiedMember(string email)
        {
            // GetByEmail misafirleri döndürmez. Doğrulanmamış üyelik (başkası bu e-postayı
            // yazmış olabilir) misafir siparişi engellemez; sahibi doğrulayınca siparişler bağlanır.
            var member = _userService.GetByEmail(email);
            return member != null && (member.IsEmailConfirmed || member.IsGoogleLinked);
        }

        private string BuildCodeEmail(string code)
        {
            var template = System.IO.File.ReadAllText(
                Path.Combine(Directory.GetCurrentDirectory(), "EmailTemplates", "EmailConfirm.html"));

            return template
                .Replace("{{Title}}", _emailL["GuestCodeTitle"])
                .Replace("{{Intro}}", _emailL["GuestCodeIntro"])
                .Replace("{{Info}}", _emailL["GuestCodeInfo"])
                .Replace("{{logo}}", _company.LogoUrlForEmail)
                .Replace("{{Ignore}}", _emailL["EmailIgnoreText"])
                .Replace("{{Footer}}", _emailL["EmailFooter"])
                .Replace("{{Company}}", _company.Name)
                .Replace("{{Code}}", code);
        }

        private IActionResult RedirectToLocal(string? returnUrl)
        {
            if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
                return LocalRedirect(returnUrl);

            return RedirectToAction("Index", "Home");
        }
    }
}
