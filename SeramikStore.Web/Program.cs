using FirebaseAdmin;
using Google.Apis.Auth.OAuth2;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Google;
using Microsoft.AspNetCore.Localization;
using SeramikStore.Services;
using SeramikStore.Services.Email;
using SeramikStore.Web.Localization;
using SeramikStore.Web.Options;
using System.Globalization;

var builder = WebApplication.CreateBuilder(args);

// =====================
// CONFIGURATION
// =====================
builder.Configuration
    .AddJsonFile("appsettings.json", optional: false, reloadOnChange: true)
    .AddJsonFile($"appsettings.{builder.Environment.EnvironmentName}.json", optional: true)
    .AddJsonFile($"appsettings.{builder.Environment.EnvironmentName}.local.json", optional: true)
    .AddEnvironmentVariables();


var apiKey = builder.Configuration["Iyzico:ApiKey"];
var secretKey = builder.Configuration["Iyzico:SecretKey"];

System.Diagnostics.Debug.WriteLine($"ENV = {builder.Environment.EnvironmentName}");

Console.WriteLine("Environment: " + builder.Environment.EnvironmentName);
Console.WriteLine("Iyzico ApiKey mevcut: " + !string.IsNullOrWhiteSpace(apiKey));
Console.WriteLine("Iyzico SecretKey mevcut: " + !string.IsNullOrWhiteSpace(secretKey));

// =====================
// LOCALIZATION
// =====================
builder.Services.AddLocalization(options =>
{
    options.ResourcesPath = "Resources";
});

builder.Services.AddControllersWithViews()
        .AddViewLocalization()
       .AddDataAnnotationsLocalization(options =>
       {
           options.DataAnnotationLocalizerProvider = (type, factory) =>
               factory.Create(typeof(AccountResource));
       });

// Desteklenen diller
var supportedCultures = new[]
{
    new CultureInfo("tr-TR"),
    new CultureInfo("en-US"),
    new CultureInfo("fr-FR"),
    new CultureInfo("de-DE"),
    new CultureInfo("it-IT"),
    new CultureInfo("ru-RU"),
    new CultureInfo("el-GR"),
    new CultureInfo("bg-BG"),  // Bulgarca
};

builder.Services.Configure<RequestLocalizationOptions>(options =>
{
    options.DefaultRequestCulture = new RequestCulture("tr-TR");

    options.SupportedCultures = supportedCultures;
    options.SupportedUICultures = supportedCultures;

    // ÖNEMLİ: Dil değiştirme sırası
    options.RequestCultureProviders = new IRequestCultureProvider[]
    {
        new QueryStringRequestCultureProvider(), // ?culture=en-US
        new CookieRequestCultureProvider(),      // .AspNetCore.Culture
        //new AcceptLanguageHeaderRequestCultureProvider()
    };
});

// =====================
// DEPENDENCY INJECTION
// =====================
builder.Services.AddHttpContextAccessor();

builder.Services.AddScoped<ICurrencyService, CurrencyService>();
builder.Services.AddScoped<IProductService, ProductService>();
builder.Services.AddScoped<ICartService, CartService>();
builder.Services.AddScoped<ICategoryService, CategoryService>();
builder.Services.AddScoped<IProductImageService, ProductImageService>();
builder.Services.AddScoped<SeramikStore.Web.Infrastructure.IProductImageProcessor, SeramikStore.Web.Infrastructure.ProductImageProcessor>();
builder.Services.AddScoped<IProductVideoService, ProductVideoService>();
builder.Services.AddScoped<SeramikStore.Web.Infrastructure.IVideoFileStore, SeramikStore.Web.Infrastructure.VideoFileStore>();
builder.Services.AddScoped<SeramikStore.Web.Infrastructure.IProductVideoProcessor, SeramikStore.Web.Infrastructure.ProductVideoProcessor>();
builder.Services.AddScoped<IUserService, UserService>();
builder.Services.AddScoped<IMarketingConsentService, MarketingConsentService>();
builder.Services.AddSingleton<EmailConfirmAttemptLimiter>();
builder.Services.AddScoped<IUserAddressService, UserAddressService>();
builder.Services.AddScoped<IEmailOtpService, EmailOtpService>();
builder.Services.AddScoped<IOrderService, OrderService>();
builder.Services.AddScoped<IReturnService, ReturnService>();
builder.Services.AddScoped<IReasonService, ReasonService>();
builder.Services.AddScoped<IOrderReturnManager, OrderReturnManager>();
builder.Services.AddScoped<INotificationService, NotificationService>();
builder.Services.AddScoped<IFcmService, FcmService>();
builder.Services.AddScoped<IAppLogService, AppLogService>();
builder.Services.AddScoped<IIyzicoService, IyzicoService>();
builder.Services.AddScoped<IOrderPaymentService, OrderPaymentService>();
builder.Services.AddScoped<IShippingSettingService, ShippingSettingService>();
builder.Services.AddScoped<IFulfillmentSettingService, FulfillmentSettingService>();
builder.Services.AddScoped<IQuoteRequestService, QuoteRequestService>();
builder.Services.AddScoped<IHomeBannerService, HomeBannerService>();
builder.Services.AddSingleton<CouponAttemptLimiter>();
builder.Services.AddScoped<ICouponService, CouponService>();
builder.Services.AddScoped<SeramikStore.Web.Infrastructure.CheckoutCoupon>();
builder.Services.AddScoped<SeramikStore.Web.Infrastructure.OrderNotifier>();
builder.Services.AddScoped<SeramikStore.Web.Infrastructure.IBannerImageProcessor, SeramikStore.Web.Infrastructure.BannerImageProcessor>();


builder.Services.Configure<EmailSettings>(
    builder.Configuration.GetSection("EmailSettings"));

builder.Services.Configure<PaymentDeadlineSettings>(
    builder.Configuration.GetSection("PaymentDeadline"));
builder.Services.AddScoped<IPaymentDeadlineService, PaymentDeadlineService>();

builder.Services.Configure<CompanyOptions>(
    builder.Configuration.GetSection("Company")
);

builder.Services.AddScoped<IEmailService, EmailService>();
builder.Services.AddLogging();

// =====================
// SESSION
// =====================
builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromMinutes(30);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
});

// =====================
// GOOGLE İLE GİRİŞ
// =====================
// Site kendi oturumunu Session ile yönetir. Google dönüşü kısa ömürlü
// "External" çereze yazılır; AccountController.GoogleCallback bunu okuyup
// Session'ı açar ve çerezi siler.
var googleClientId = builder.Configuration["Authentication:Google:ClientId"];
var googleClientSecret = builder.Configuration["Authentication:Google:ClientSecret"];

var authBuilder = builder.Services.AddAuthentication()
    .AddCookie(AccountController.ExternalScheme, options =>
    {
        options.Cookie.Name = ".SeramikStore.External";
        options.ExpireTimeSpan = TimeSpan.FromMinutes(10);
    });

if (!string.IsNullOrWhiteSpace(googleClientId) && !string.IsNullOrWhiteSpace(googleClientSecret))
{
    authBuilder.AddGoogle(GoogleDefaults.AuthenticationScheme, options =>
    {
        options.ClientId = googleClientId;
        options.ClientSecret = googleClientSecret;
        options.SignInScheme = AccountController.ExternalScheme;
        // Google Console'a yazılacak yönlendirme adresi: https://<site>/signin-google
        options.CallbackPath = "/signin-google";
        options.ClaimActions.MapJsonKey("email_verified", "email_verified");

        // Kullanıcı Google ekranında "İptal" derse veya hata olursa giriş sayfasına dön
        options.Events.OnRemoteFailure = context =>
        {
            context.Response.Redirect("/Account/Login?externalError=1");
            context.HandleResponse();
            return Task.CompletedTask;
        };
    });
}

var firebasePath = builder.Configuration["Firebase:CredentialPath"];

if (firebasePath != null)
{
    if (FirebaseApp.DefaultInstance == null)
    {
        FirebaseApp.Create(new AppOptions()
        {
            Credential = GoogleCredential.FromFile(firebasePath!)
        });
    }
}

var app = builder.Build();

// =====================
// MIDDLEWARE PIPELINE
// =====================
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

app.UseRequestLocalization(); // ⚠️ TEK VE DOĞRU YER

app.UseSession();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

#if DEBUG
app.MapControllerRoute(
    name: "devnotes",
    pattern: "dev-notes",
    defaults: new { controller = "DevNotes", action = "Index" });
#endif

app.Use(async (context, next) =>
{
    if (!context.Session.Keys.Contains("session_UserId"))
    {
        if (context.Request.Cookies.TryGetValue("remember_me", out var token))
        {
            var user = context.RequestServices
                .GetRequiredService<IUserService>()
                .GetByRememberMeToken(token);

            if (user != null && user.RememberMeExpire > DateTime.UtcNow)
            {
                context.Session.SetInt32("session_UserId", user.Id);
                context.Session.SetString("session_UserFullName", user.FullName);
                context.Session.SetString("session_RoleName", user.RoleName);
                context.Session.SetString("session_Email", user.Email);
                context.Session.SetString("session_Avatar", user.Avatar);
                context.Session.SetString("session_IsEmailConfirmed", user.IsEmailConfirmed.ToString());
            }
        }
    }

    await next();
});


app.Run();
