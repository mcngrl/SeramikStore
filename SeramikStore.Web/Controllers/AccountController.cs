using Humanizer;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Google;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Localization;
using Microsoft.Extensions.Options;
using Microsoft.VisualStudio.Web.CodeGenerators.Mvc.Templates.BlazorIdentity.Pages.Manage;
using SeramikStore.Entities;
using SeramikStore.Services;
using SeramikStore.Services.DTOs;
using SeramikStore.Services.Email;
using SeramikStore.Web.Infrastructure;
using SeramikStore.Web.Localization;
using SeramikStore.Web.Options;
using SeramikStore.Web.ViewModels;
using SeramikStore.Web.ViewModels.Account;
using System.Globalization;
using System.Net;
using System.Net.Mail;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text.Json;

public class AccountController : Controller
{
    private readonly IUserService _userService;
    private readonly IEmailService _emailService;
    private readonly ICartService _cartService;
    private readonly IStringLocalizer<AccountResource> _L;
    private readonly IStringLocalizer<EmailResource> _emailL;
    private readonly CompanyOptions _company;

    private readonly EmailSettings _settings;
    private readonly EmailConfirmAttemptLimiter _confirmAttempts;
    private readonly IMarketingConsentService _marketingConsent;

    public AccountController(IUserService userService, IEmailService emailService,
        IStringLocalizer<AccountResource> L, ICartService cartService,
        IStringLocalizer<EmailResource> emailL, IOptions<CompanyOptions> companyOptions,
        IOptions<EmailSettings> settings, EmailConfirmAttemptLimiter confirmAttempts,
        IMarketingConsentService marketingConsent)
    {
        _marketingConsent = marketingConsent;
        _confirmAttempts = confirmAttempts;
        _userService = userService;
        _emailService = emailService;
        _L = L;
        _cartService = cartService;
        _emailL = emailL;
        _company = companyOptions.Value;
        _settings = settings.Value;
    }

    #region Authentication
    [HttpGet]
    public IActionResult Register()
    {
        return View(new RegisterViewModel());
    }

    [HttpPost]
    public async Task<IActionResult> Register(RegisterViewModel model)
    {
        if (!ModelState.IsValid)
            return View(model);

        if (_userService.IsEmailExists(model.Email))
        {
            ModelState.AddModelError("Email", _L["Bu email adresi zaten kayıtlı"].Value);
            return View(model);
        }

        if (model.BirthDay.HasValue && model.BirthMonth.HasValue && model.BirthYear.HasValue)
        {
            model.BirthDate = new DateTime(model.BirthYear.Value,
                                           model.BirthMonth.Value,
                                           model.BirthDay.Value);
        }


        var ConfirmCode = RandomNumberGenerator.GetInt32(100000, 1000000).ToString();

        var user = new UserDto
        {
            FirstName = model.FirstName,
            LastName = model.LastName,
            Email = model.Email,
            PhoneNumber = model.PhoneNumber,
            BirthDate = model.BirthDate,
            IsActive = true,
            IsEmailConfirmed = false,
            EmailConfirmCode = ConfirmCode,
            EmailConfirmCodeExpire = DateTime.UtcNow.AddMinutes(10),
            EmailConfirmAttemptCount = 0,
            EmailConfirmLastSentAt = DateTime.UtcNow,
            RoleId = 2,
            AcceptKvkk = model.AcceptKvkk,
            AcceptMembershipAgreement = model.AcceptMembershipAgreement,
            AgreementAcceptedIp = HttpContext.Connection.RemoteIpAddress?.ToString()
        };

        _userService.Insert(user, model.Password);

        var confirmLink = Url.Action(
            "ConfirmEmail",
            "Account",
            new { ConfirmCode, email = model.Email },
            Request.Scheme
        );

        SendEmailForConfirm(model.Email, ConfirmCode);

        var new_user = _userService.GetByEmail(model.Email);
        SetSessionVariables(new_user);

        if (model.AcceptMarketing)
            await _marketingConsent.TryGrantAsync(new_user.Id, MarketingChannel.Email, "Register", user.AgreementAcceptedIp);
        if (model.AcceptSmsMarketing)
            await _marketingConsent.TryGrantAsync(new_user.Id, MarketingChannel.Sms, "Register", user.AgreementAcceptedIp);

        TempData["Success"] = _L["Kayıt başarılı. Email adresinizi doğrulayın."].Value;
        return RedirectToAction("VerifyEmail", "Account");


    }



    [HttpPost]
    public async Task<IActionResult> ResendConfEmail()
    {

        var emailaddress = HttpContext.Session.GetString("session_Email");

        if (string.IsNullOrEmpty(emailaddress))
        {
            return RedirectToAction("Login", "Account");
        }

         var user = _userService.GetByEmail(emailaddress);

        if (user == null)
        {
            TempData["Error"] = string.Format(_L["{0} Adresi ile kayıtlı kullanıcı bulunamadı."].Value, emailaddress);
            return View("VerifyEmail", new VerifyEmailViewModel { Email = emailaddress });
        }

        var now = DateTime.UtcNow;

        // 🔥  1 dakika kuralı
        if (user.EmailConfirmLastSentAt.HasValue &&
            user.EmailConfirmLastSentAt.Value.AddMinutes(1) > now)
        {
            TempData["Error"] = _L["Doğrulama kodu 1 dakika sonra tekrar gönderilebilir."].Value;
            return View("VerifyEmail", new VerifyEmailViewModel { Email = emailaddress });
        }


        // 🔥 2️ günlük limit (10 adet)
        if (user.EmailConfirmLastSentAt.HasValue &&
            user.EmailConfirmLastSentAt.Value.Date == now.Date &&
            user.EmailConfirmAttemptCount >= 10)
        {
            TempData["Error"] = _L["Bugün maksimum doğrulama isteğine ulaştınız. Yarın tekrar deneyiniz."].Value;
            return View("VerifyEmail", new VerifyEmailViewModel { Email = emailaddress });
        }

        // 🔥 3️ yeni günse count sıfırla
        int attemptCount = user.EmailConfirmAttemptCount;

        if (!user.EmailConfirmLastSentAt.HasValue ||
            user.EmailConfirmLastSentAt.Value.Date != now.Date)
        {
            attemptCount = 0;
        }

        attemptCount++;

        var ConfirmCode = RandomNumberGenerator.GetInt32(100000, 1000000).ToString();
        var EmailConfirmCodeExpire = DateTime.UtcNow.AddMinutes(10);



        _userService.ResendConfirmationEmail(emailaddress, ConfirmCode, EmailConfirmCodeExpire, attemptCount, DateTime.UtcNow);

        var confirmLink = Url.Action(
        "ConfirmEmail",
        "Account",
        new { ConfirmCode, email = emailaddress },
        Request.Scheme
        );

        //System.Diagnostics.Debug.WriteLine(confirmLink);

        SendEmailForConfirm(emailaddress, ConfirmCode);
 

        TempData["Success"] = string.Format(_L["Email adresinize gönderilen bağlantıya tıklayarak doğrulama yapınız. {0}"].Value, emailaddress);
        return RedirectToAction("VerifyEmail", "Account");
    }

    [HttpGet]
    public IActionResult ConfirmEmailStart()
    {
        return View();
    }

    [HttpGet]
    public IActionResult VerifyEmail()
    {
        var userId = HttpContext.Session.GetInt32("session_UserId");

        if (userId is null)
            return RedirectToAction("Index", "Home");

        var model = new VerifyEmailViewModel
        {
            Email = HttpContext.Session.GetString("session_Email")
        };

        return View(model);
    }

    [HttpPost]
    public IActionResult VerifyEmail(VerifyEmailViewModel model)
    {
        var userId = HttpContext.Session.GetInt32("session_UserId");

        if (userId == null)
            return RedirectToAction("Login");


        if (model.Email == null)
        {
            return RedirectToAction("Login");
        }

        var user = _userService.GetByEmail(model.Email);

        if (user == null)
        {
            TempData["Error"] = string.Format(_L["Email adresinize gönderilen bağlantıya tıklayarak doğrulama yapınız. {0}"].Value, model.Email);
            return View("VerifyEmail", new VerifyEmailViewModel { Email = model.Email , Code = model.Code });
        }
        if (user.Id != (int)userId)
        {
            TempData["Error"] = _L["E-Posta ile giriş yapan kullanıcı uyuşmuyor. {0}"].Value.ToString().FormatWith(model.Email);
            return View("VerifyEmail", new VerifyEmailViewModel { Email = model.Email, Code = model.Code });
        }
        if (user.IsEmailConfirmed)
        {
            TempData["Error"] = _L["Email zaten doğrulanmış"].Value;
            return View("VerifyEmail", new VerifyEmailViewModel { Email = model.Email, Code = model.Code });
        }

        if (GetConfirmCodeError(user, model.Code) is { } error)
        {
            TempData["Error"] = error;
            return View("VerifyEmail", new VerifyEmailViewModel { Email = model.Email, Code = model.Code });
        }


        _userService.ConfirmEmail(user.Id);

        var updated_user = _userService.GetById(user.Id);
        SetSessionVariables(updated_user);

        TempData["Success"] = _L["Email başarıyla doğrulandı"].Value;
        return RedirectToAction("Profile", "Account");
    }


    /// <summary>
    /// Kod doğruysa null, değilse gösterilecek hata. Hatalı denemeler sayılır; sınır aşılınca yeni kod gerekir.
    /// </summary>
    private string? GetConfirmCodeError(UserDto user, string? code)
    {
        if (string.IsNullOrEmpty(user.EmailConfirmCode) || user.EmailConfirmCodeExpire is null)
            return _L["Geçersiz doğrulama linki"].Value;

        if (_confirmAttempts.IsBlocked(user.Id, user.EmailConfirmCode))
            return _L["Çok fazla hatalı deneme yapıldı. Lütfen yeni kod isteyin."].Value;

        if (user.EmailConfirmCode != code)
        {
            _confirmAttempts.RegisterFailure(user.Id, user.EmailConfirmCode);
            return _L["Geçersiz doğrulama linki"].Value;
        }

        if (user.EmailConfirmCodeExpire < DateTime.UtcNow)
            return _L["Doğrulama linkinin süresi dolmuş"].Value;

        return null;
    }

    [HttpGet]
    public IActionResult ConfirmEmail(string email, string ConfirmCode)
    {
        if (email == null)
        {
            return RedirectToAction("Login");
        }

        var userId = HttpContext.Session.GetInt32("session_UserId");

        if (userId is null)
            return RedirectToAction("Index", "Home");

        var user = _userService.GetByEmail(email);

        if (user == null)
            return View("EmailConfirmResult", _L["Kullanıcı bulunamadı"].Value);

        if (user.Id != (int)userId)
            return View("EmailConfirmResult", _L["E-Posta ile giriş yapan kullanıcı uyuşmuyor. {0}"].Value.ToString().FormatWith(email));

        if (user.IsEmailConfirmed)
            return View("EmailConfirmResult", _L["Email zaten doğrulanmış"].Value);

        if (GetConfirmCodeError(user, ConfirmCode) is { } error)
            return View("EmailConfirmResult", error);

        _userService.ConfirmEmail(user.Id);

        return View("EmailConfirmResult", _L["Email başarıyla doğrulandı"].Value);
    }


    /// <summary>
    /// Hesap sayfalarına (bilgiler, şifre) girilemiyorsa yönlendirme, girilebiliyorsa null.
    /// </summary>
    private IActionResult? RedirectIfNoAccount()
    {
        if (HttpContext.Session.GetInt32("session_UserId") is null)
            return RedirectToAction("Index", "Home");

        // Misafirin hesap sayfası yok (şifre belirleyip giriş yapabilir hale gelmesin)
        if (UserSession.IsGuest(HttpContext.Session))
            return RedirectToAction("OrderList", "Order");

        return null;
    }

    private int CurrentUserId => HttpContext.Session.GetInt32("session_UserId")!.Value;

    [HttpGet]
    public IActionResult Profile()
    {
        if (RedirectIfNoAccount() is { } redirect)
            return redirect;

        var user = _userService.GetById(CurrentUserId);

        return View(new ProfileInfoViewModel
        {
            Id = user.Id,
            FirstName = user.FirstName,
            LastName = user.LastName,
            Email = user.Email,
            PhoneNumber = user.PhoneNumber,
            BirthDate = user.BirthDate,
            BirthDay = user.BirthDate?.Day,
            BirthMonth = user.BirthDate?.Month,
            BirthYear = user.BirthDate?.Year,
            AcceptMarketing = _marketingConsent.IsGranted(user.Id, MarketingChannel.Email),
            AcceptSmsMarketing = _marketingConsent.IsGranted(user.Id, MarketingChannel.Sms)
        });
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult MarketingConsent(bool acceptMarketing, bool acceptSmsMarketing)
    {
        if (RedirectIfNoAccount() is { } redirect)
            return redirect;

        if (acceptSmsMarketing && string.IsNullOrWhiteSpace(_userService.GetById(CurrentUserId).PhoneNumber))
        {
            TempData["Error"] = _L["SMS izni için önce telefon numaranızı kaydedin."].Value;
            return RedirectToAction(nameof(Profile));
        }

        SaveConsentIfChanged(MarketingChannel.Email, acceptMarketing);
        SaveConsentIfChanged(MarketingChannel.Sms, acceptSmsMarketing);

        TempData["Success"] = _L["Kampanya tercihleriniz kaydedildi."].Value;
        return RedirectToAction(nameof(Profile));
    }

    // Değişmediyse yeni kayıt açma: ilk onayın tarihi korunur
    private void SaveConsentIfChanged(MarketingChannel channel, bool isGranted)
    {
        if (_marketingConsent.IsGranted(CurrentUserId, channel) != isGranted)
            _marketingConsent.Save(CurrentUserId, channel, isGranted, "Profile", HttpContext.Connection.RemoteIpAddress?.ToString());
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult Profile(ProfileInfoViewModel vm)
    {
        if (RedirectIfNoAccount() is { } redirect)
            return redirect;

        if (!ModelState.IsValid)
        {
            vm.AcceptMarketing = _marketingConsent.IsGranted(CurrentUserId, MarketingChannel.Email);
            vm.AcceptSmsMarketing = _marketingConsent.IsGranted(CurrentUserId, MarketingChannel.Sms);
            return View(vm);
        }

        var userToUpdate = new UserDto
        {
            Id = CurrentUserId,
            FirstName = vm.FirstName,
            LastName = vm.LastName,
            PhoneNumber = vm.PhoneNumber,
            BirthDate = vm.BirthDate,
            Email = vm.Email
        };

        var result = _userService.Update(userToUpdate);

        SetSessionVariables(_userService.GetById(CurrentUserId));

        if (result.Result == 1 || result.Result == 2)
            TempData["Success"] = result.Message.ToString();
        else
            TempData["Error"] = result.Message.ToString().FormatWith(userToUpdate.Email);

        return RedirectToAction(nameof(Profile));
    }

    [HttpGet]
    public IActionResult ChangePassword()
    {
        if (RedirectIfNoAccount() is { } redirect)
            return redirect;

        return View(new ChangePasswordViewModel
        {
            HasPassword = _userService.GetById(CurrentUserId).HasPassword
        });
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public IActionResult ChangePassword(ChangePasswordViewModel vm)
    {
        if (RedirectIfNoAccount() is { } redirect)
            return redirect;

        vm.HasPassword = _userService.GetById(CurrentUserId).HasPassword;

        // Google ile açılmış şifresiz hesap: mevcut şifre sorulmadan şifre belirlenir
        if (!vm.HasPassword)
            ModelState.Remove(nameof(vm.CurrentPassword));

        if (!ModelState.IsValid)
            return View(vm);

        if (!vm.HasPassword)
        {
            _userService.ResetPassword(CurrentUserId, vm.NewPassword);
            TempData["Success"] = _L["Şifreniz belirlendi. Artık e-posta ve şifrenizle de giriş yapabilirsiniz."].Value;
            return RedirectToAction(nameof(ChangePassword));
        }

        if (!_userService.ChangePassword(CurrentUserId, vm.CurrentPassword, vm.NewPassword))
        {
            ModelState.AddModelError(nameof(vm.CurrentPassword), _L["Şu anki şifre hatalı"].Value);
            return View(vm);
        }

        TempData["Success"] = _L["Şifre başarıyla değiştirildi"].Value;
        return RedirectToAction(nameof(ChangePassword));
    }

    private void SetSessionVariables(UserDto user)
    {
        UserSession.Set(HttpContext.Session, user);
    }

    [HttpGet]
    public IActionResult Login(int? externalError = null, string? returnUrl = null)
    {
        if (externalError.HasValue)
        {
            ModelState.AddModelError("kullanicisifrehatasi",
                _L["Google ile giriş tamamlanamadı. Lütfen tekrar deneyin."].Value);
        }
        return View(new LoginViewModel { ReturnUrl = returnUrl });
    }

    /// <summary>
    /// Oturumu açar (Session) ve anonim sepeti kullanıcıya aktarır.
    /// Hem şifreli giriş hem Google girişi bunu kullanır.
    /// </summary>
    private void SignInUser(UserDto user)
    {
        SetSessionVariables(user);

        // 🛒 ANON SEPET VAR MI?
        if (Request.Cookies.TryGetValue("cart_id", out var cartToken))
        {
            _cartService.MergeAnonymousCartToUser(cartToken, user.Id);

            // cookie'yi temizle
            Response.Cookies.Delete("cart_id");
        }
    }

    #region Google ile giriş

    public const string ExternalScheme = "External";
    private const string PendingGoogleSessionKey = "pending_google_user";

    [HttpGet]
    public async Task<IActionResult> GoogleLogin(string? returnUrl = null)
    {
        var schemes = HttpContext.RequestServices.GetRequiredService<IAuthenticationSchemeProvider>();
        if (await schemes.GetSchemeAsync(GoogleDefaults.AuthenticationScheme) == null)
        {
            // appsettings'te Authentication:Google ayarları yok
            return RedirectToAction(nameof(Login), new { externalError = 1 });
        }

        var props = new AuthenticationProperties
        {
            RedirectUri = Url.Action(nameof(GoogleCallback), new { returnUrl })
        };
        // Birden fazla Google hesabı olan kullanıcı her seferinde seçebilsin
        props.Parameters["prompt"] = "select_account";

        return Challenge(props, GoogleDefaults.AuthenticationScheme);
    }

    [HttpGet]
    public async Task<IActionResult> GoogleCallback(string? returnUrl = null)
    {
        var result = await HttpContext.AuthenticateAsync(ExternalScheme);
        // Geçici çereze artık gerek yok; oturum Session ile yönetiliyor
        await HttpContext.SignOutAsync(ExternalScheme);

        if (!result.Succeeded || result.Principal == null)
            return RedirectToAction(nameof(Login), new { externalError = 1 });

        var principal = result.Principal;
        var googleId = principal.FindFirstValue(ClaimTypes.NameIdentifier);
        var email = principal.FindFirstValue(ClaimTypes.Email);
        var emailVerified = principal.FindFirstValue("email_verified");

        if (string.IsNullOrEmpty(googleId) || string.IsNullOrEmpty(email))
            return RedirectToAction(nameof(Login), new { externalError = 1 });

        // Hesap bağlama kararı e-postaya dayandığı için doğrulanmamış e-postayı kabul etme
        if (!string.Equals(emailVerified, "true", StringComparison.OrdinalIgnoreCase))
        {
            TempData["Error"] = _L["Google hesabınızın e-posta adresi doğrulanmamış."].Value;
            return RedirectToAction(nameof(Login));
        }

        // 1) Bu Google hesabı daha önce bağlanmış mı?
        var user = _userService.GetByGoogleId(googleId);

        if (user == null)
        {
            // 2) Aynı e-postayla kayıtlı üye var mı? Varsa aynı hesaba bağla, yeni hesap açma.
            user = _userService.GetByEmail(email);

            if (user != null)
            {
                if (user.IsGoogleLinked && user.GoogleId != googleId)
                {
                    TempData["Error"] = _L["Bu e-posta adresi başka bir Google hesabına bağlı."].Value;
                    return RedirectToAction(nameof(Login));
                }

                _userService.LinkGoogle(user.Id, googleId);
                user = _userService.GetById(user.Id);
            }
            else
            {
                // 3) Yeni üye: sözleşme onayı için ara ekrana gönder
                var pending = new PendingGoogleUser
                {
                    GoogleId = googleId,
                    Email = email,
                    FirstName = principal.FindFirstValue(ClaimTypes.GivenName) ?? "",
                    LastName = principal.FindFirstValue(ClaimTypes.Surname) ?? ""
                };
                HttpContext.Session.SetString(PendingGoogleSessionKey, JsonSerializer.Serialize(pending));

                return RedirectToAction(nameof(GoogleRegister), new { returnUrl });
            }
        }

        if (!user.IsActive)
        {
            TempData["Error"] = _L["Hesabınız aktif değil."].Value;
            return RedirectToAction(nameof(Login));
        }

        SignInUser(user);
        return RedirectToLocal(returnUrl);
    }

    [HttpGet]
    public IActionResult GoogleRegister(string? returnUrl = null)
    {
        var pending = GetPendingGoogleUser();
        if (pending == null)
            return RedirectToAction(nameof(Login));

        return View(new GoogleRegisterViewModel
        {
            FirstName = Truncate(pending.FirstName, 50),
            LastName = Truncate(pending.LastName, 50),
            Email = pending.Email,
            ReturnUrl = returnUrl
        });
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> GoogleRegister(GoogleRegisterViewModel model)
    {
        // E-posta ve GoogleId formdan değil, Session'dan gelir
        var pending = GetPendingGoogleUser();
        if (pending == null)
            return RedirectToAction(nameof(Login));

        model.Email = pending.Email;

        if (!ModelState.IsValid)
            return View(model);

        // Bu arada aynı e-postayla kayıt olunmuş olabilir: o zaman bağla
        var user = _userService.GetByEmail(pending.Email);
        if (user != null)
        {
            if (user.IsGoogleLinked && user.GoogleId != pending.GoogleId)
            {
                TempData["Error"] = _L["Bu e-posta adresi başka bir Google hesabına bağlı."].Value;
                return RedirectToAction(nameof(Login));
            }
            _userService.LinkGoogle(user.Id, pending.GoogleId);
        }
        else if (_userService.GetByGoogleId(pending.GoogleId) == null)
        {
            _userService.InsertGoogleUser(new UserDto
            {
                FirstName = model.FirstName.Trim(),
                LastName = model.LastName.Trim(),
                Email = pending.Email,
                PhoneNumber = model.PhoneNumber,
                GoogleId = pending.GoogleId,
                IsActive = true,
                RoleId = 2,
                AcceptKvkk = model.AcceptKvkk,
                AcceptMembershipAgreement = model.AcceptMembershipAgreement,
                AgreementAcceptedIp = HttpContext.Connection.RemoteIpAddress?.ToString()
            });
        }

        HttpContext.Session.Remove(PendingGoogleSessionKey);

        user = _userService.GetByGoogleId(pending.GoogleId);
        if (user == null || !user.IsActive)
        {
            TempData["Error"] = _L["Hesabınız aktif değil."].Value;
            return RedirectToAction(nameof(Login));
        }

        if (model.AcceptMarketing)
            await _marketingConsent.TryGrantAsync(user.Id, MarketingChannel.Email, "GoogleRegister", HttpContext.Connection.RemoteIpAddress?.ToString());
        if (model.AcceptSmsMarketing)
            await _marketingConsent.TryGrantAsync(user.Id, MarketingChannel.Sms, "GoogleRegister", HttpContext.Connection.RemoteIpAddress?.ToString());

        SignInUser(user);
        TempData["Success"] = _L["Üyeliğiniz oluşturuldu. Hoş geldiniz!"].Value;
        return RedirectToLocal(model.ReturnUrl);
    }

    private PendingGoogleUser? GetPendingGoogleUser()
    {
        var json = HttpContext.Session.GetString(PendingGoogleSessionKey);
        return string.IsNullOrEmpty(json) ? null : JsonSerializer.Deserialize<PendingGoogleUser>(json);
    }

    private IActionResult RedirectToLocal(string? returnUrl)
    {
        if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
            return LocalRedirect(returnUrl);

        return RedirectToAction("Index", "Home");
    }

    private static string Truncate(string? value, int max)
        => string.IsNullOrEmpty(value) ? "" : (value.Length <= max ? value : value[..max]);

    #endregion

    [HttpPost]
    //[CheckSession("session_UserFullName")]
    public IActionResult Login(LoginViewModel vm)
    {

        if (!ModelState.IsValid)
            return View(vm);

        var user = _userService.ValidateUser(vm.UserName, vm.Password);

        if (user == null)
        {
            // Google ile açılmış, şifresi olmayan hesap mı?
            var existing = string.IsNullOrWhiteSpace(vm.UserName) ? null : _userService.GetByEmail(vm.UserName);
            if (existing != null && !existing.HasPassword && existing.IsGoogleLinked)
            {
                ModelState.AddModelError("kullanicisifrehatasi",
                    _L["Bu hesap Google ile açıldı. Lütfen \"Google ile devam et\" butonunu kullanın."].Value);
                return View(vm);
            }

            ModelState.AddModelError("kullanicisifrehatasi", _L["Kullanıcı adı veya şifre hatalı"].Value);
            return View(vm);
        }

        //if (!user.IsEmailConfirmed)
        //{
        //    ModelState.AddModelError("emaildogrulama", _L["Email adresinizi doğrulamanız gerekiyor"].Value);
        //    return View(vm);
        //}

        SignInUser(user);

        if (vm.RememberMe)
        {
            var token = Guid.NewGuid().ToString("N");

                _userService.SetRememberMeToken(
                user.Id,
                token,
                DateTime.UtcNow.AddDays(30)
            );

            Response.Cookies.Append(
                "remember_me",
                token,
                new CookieOptions
                {
                    Expires = DateTimeOffset.UtcNow.AddDays(30),
                    HttpOnly = true,
                    Secure = true,
                    SameSite = SameSiteMode.Strict
                }
            );
        }

        // Sepetten gelindiyse (returnUrl) oraya dön
        return RedirectToLocal(vm.ReturnUrl);
    }

    public IActionResult Logout()
    {
        // Tüm session'ları temizler
        HttpContext.Session.Clear();

        var token = Request.Cookies["remember_me"];
        if (token != null)
        {
            _userService.ClearRememberMeToken(token);
            Response.Cookies.Delete("remember_me");
        }

        HttpContext.Session.Clear();
        return RedirectToAction("Login", "Account");
    }

    [HttpGet]
    public IActionResult ForgotPassword()
    {
        return View();
    }


    public async Task<IActionResult> ForgotPassword(ForgotPasswordViewModel model)
    {
        if (!ModelState.IsValid)
            return View(model);

        var user = _userService.GetByEmail(model.Email);

        // security: user yoksa bile aynı ekran
        if (user == null)
            return View("ForgotPasswordConfirmation");

        var token = Guid.NewGuid().ToString("N");

        _userService.SetResetPasswordToken(
            user.Id,
            token,
            DateTime.UtcNow.AddHours(1)
        );

        var resetLink = Url.Action(
            "ResetPassword",
            "Account",
             new { email = model.Email, token },
            Request.Scheme
        );

        SendEmailForResetPassword(model.Email, resetLink);
        //await SendEmail2(model.Email, resetLink);
        //SendEmail3(model.Email, resetLink);

        // Google ile açılmış şifresiz hesap: bağlantı yine gider (isterse şifre belirler),
        // ama asıl giriş yolunu hatırlat
        if (!user.HasPassword && user.IsGoogleLinked)
        {
            TempData["Success"] = _L["Bu hesap Google ile açıldı. \"Google ile devam et\" butonuyla giriş yapabilirsiniz. Dilerseniz e-postanıza gönderilen bağlantıyla bir şifre de belirleyebilirsiniz."].Value;
            return RedirectToAction("Login", "Account");
        }

        TempData["Success"] = _L["Şifre sıfırlama bağlantısı gönderilmiştir."].Value;

        return RedirectToAction("Index", "Home");
    }


    [HttpPost]
    public async Task<IActionResult> ForgotPasswordOLD(ForgotPasswordViewModel model)
    {
        try
        {
        if (!ModelState.IsValid)
            return View(model);

        var user = _userService.GetByEmail(model.Email);
        if (user == null)
        {
            // güvenlik: kullanıcı var mı yok mu söyleme
            return View("ForgotPasswordConfirmation");
        }

        var token = Guid.NewGuid().ToString("N");
        _userService.SetResetPasswordToken(user.Id, token, DateTime.UtcNow.AddHours(1));

        var resetLink = Url.Action(
            "ResetPassword",
            "Account",
            new { email = model.Email, token },
            Request.Scheme
        );

            

                  var templatePath = Path.Combine(
       Directory.GetCurrentDirectory(),
       "EmailTemplates",
       "ResetPassword.html"
   );

        var template = System.IO.File.ReadAllText(templatePath);

        var body = template
            .Replace("{{logo}}", _company.LogoUrlForEmail)
            .Replace("{{Title}}", _emailL["ResetPasswordTitle"])
            .Replace("{{Intro}}", _emailL["ResetPasswordIntro"])
            .Replace("{{Button}}", _emailL["ResetPasswordButton"])
            .Replace("{{Expire}}", _emailL["ResetPasswordExpire"])
            .Replace("{{Ignore}}", _emailL["ResetPasswordIgnore"])
            .Replace("{{Company}}", _company.Name)
            .Replace("{{Link}}", resetLink);

        _ = Task.Run(async () =>
        {
            try
            {
                await _emailService.SendAsync(
                    model.Email,
                    _emailL["ResetPasswordSubject"].Value,
                    body
                );
            }
            catch (Exception ex)
            {
                TempData["Error"] = ex.Message;
            }
        });





            //await _emailService.SendAsync(
            //model.Email,
            //_emailL["ResetPasswordSubject"],
            //body
            //);

        TempData["Success"] = _L["Şifre sıfırlama bağlantısı gönderilmiştir"].Value;
        return RedirectToAction("Index", "Home");

    }
        catch (Exception ex)
        {
            return Content(ex.ToString()); // 🔥 gerçek hatayı gösterir
        }
    }
        
        

    [HttpGet]
    public IActionResult ResetPassword(string email, string token)
    {
        var user = _userService.GetByEmail(email);

        if (user == null ||
            user.ResetPasswordToken != token ||
            user.ResetPasswordTokenExpire < DateTime.UtcNow)
        {

            return View("ResetPasswordResult", _L["Geçersiz veya süreci geçmiş link"].Value);
        }

        return View(new ResetPasswordViewModel
        {
            Token = user.ResetPasswordToken,
            Email = email,
        });


    }

    [HttpPost]
    public IActionResult ResetPassword(ResetPasswordViewModel vm)
    {
        if (!ModelState.IsValid)
            return View(vm);

        var user = _userService.GetByEmail(vm.Email);

        if (user == null ||
            user.ResetPasswordToken != vm.Token ||
            user.ResetPasswordTokenExpire < DateTime.UtcNow)
        {
            return View("ResetPasswordResult", _L["Geçersiz veya süreci geçmiş link"].Value);
        }

        _userService.ResetPassword(user.Id, vm.Password);

        var user_withpass = _userService.GetById(user.Id);
        SetSessionVariables(user_withpass);

        TempData["Success"] = _L["Şifreniz başarıyla güncellenmiştir"].Value;
        return RedirectToAction("Index", "Home");
    }

    public IActionResult AccessDenied()
    {
        return View("AccessDenied", _L["Bu sayfayı görüntüleme yetkiniz yok."].Value);
    }
    #endregion


    #region EmailMethods
    void SendEmailForConfirm(string emailaddress, string ConfirmCode)
    {
        _ = Task.Run(async () =>
        {
            try
            {

                var culture = CultureInfo.CurrentUICulture;

                var template = System.IO.File.ReadAllText(
                Path.Combine(Directory.GetCurrentDirectory(),
                        "EmailTemplates", "EmailConfirm.html"));

                var body = template
                    .Replace("{{Title}}", _emailL["EmailConfirmTitle"])
                    .Replace("{{Intro}}", _emailL["EmailConfirmIntro"])
                    .Replace("{{Info}}", _emailL["EmailConfirmInfo"])
                    .Replace("{{logo}}", _company.LogoUrlForEmail)
                    .Replace("{{Button}}", _emailL["{0}"].Value.ToString().FormatWith(ConfirmCode))
                    .Replace("{{Ignore}}", _emailL["EmailIgnoreText"])
                    .Replace("{{Footer}}", _emailL["EmailFooter"])
                    .Replace("{{Company}}", _company.Name)
                    .Replace("{{Code}}", ConfirmCode);

                await _emailService.SendAsync(
                    emailaddress,
                    _emailL["EmailConfirmSubject"].Value.ToString().FormatWith(ConfirmCode),
                    body);


            }
            catch (Exception ex)
            {
                // LOG AL ama kullanıcıyı bekletme
                //_logger.LogError(ex, "Email gönderilemedi");
                TempData["Error"] = ex.Message;
            }
        });
    }


    private void SendEmailForResetPassword(string emailaddress, string resetLink)
    {
        _ = Task.Run(async () =>
        {
            try
            {

                var culture = CultureInfo.CurrentUICulture;

                var template = System.IO.File.ReadAllText(
                Path.Combine(Directory.GetCurrentDirectory(),
                        "EmailTemplates", "PwdReset.html"));

                var body = template 
                    .Replace("{{Intro}}", _emailL["ResetPasswordIntro"])
                    .Replace("{{Info}}", _emailL["ResetPasswordInfo"])
                    .Replace("{{logo}}", _company.LogoUrlForEmail)
                    .Replace("{{Company}}", _company.Name)
                    .Replace("{{LINKTEXT}}", _emailL["ResetPasswordLinkText"])
                    .Replace("{{Code}}", resetLink);

                await _emailService.SendAsync(
                    emailaddress,
                    _emailL["ResetPasswordSubject"].Value.ToString(),
                    body);
            }
            catch (Exception ex)
            {
                // LOG AL ama kullanıcıyı bekletme
                //_logger.LogError(ex, "Email gönderilemedi");
                TempData["Error"] = ex.Message;
            }
        });
    }
    public IActionResult Temp()
    {
        return View();
    }
    public IActionResult FormTemp()
    {
        return View();
    }

    #endregion
}
