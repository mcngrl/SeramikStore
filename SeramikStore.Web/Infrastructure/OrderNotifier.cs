using Microsoft.Extensions.Localization;
using Microsoft.Extensions.Options;
using SeramikStore.Contracts.Order;
using SeramikStore.Contracts.Return;
using SeramikStore.Services;
using SeramikStore.Services.Email;
using SeramikStore.Services.Infrastructure;
using SeramikStore.Web.Localization;
using SeramikStore.Web.Options;
using SeramikStore.Web.ViewModels;
using System.Globalization;
using System.Net;
using System.Text;

namespace SeramikStore.Web.Infrastructure
{
    /// <summary>
    /// Sipariş olaylarını (oluşma, iptal, iade, kargo) yöneticilere ve müşteriye bildirir.
    /// İşlem bu noktada kaydedilmiştir: gönderim hatası loglanır, işlemi bozmaz.
    /// </summary>
    public class OrderNotifier
    {
        private static readonly CultureInfo AdminCulture = new("tr-TR");

        private readonly IOrderService _orderService;
        private readonly IUserService _userService;
        private readonly IReturnService _returnService;
        private readonly INotificationService _notificationService;
        private readonly IEmailService _emailService;
        private readonly IAppLogService _appLogService;
        private readonly IStringLocalizer<EmailResource> _emailL;
        private readonly IWebHostEnvironment _environment;
        private readonly CompanyOptions _company;

        public OrderNotifier(
            IOrderService orderService,
            IUserService userService,
            IReturnService returnService,
            INotificationService notificationService,
            IEmailService emailService,
            IAppLogService appLogService,
            IStringLocalizer<EmailResource> emailL,
            IWebHostEnvironment environment,
            IOptions<CompanyOptions> companyOptions)
        {
            _orderService = orderService;
            _userService = userService;
            _returnService = returnService;
            _notificationService = notificationService;
            _emailService = emailService;
            _appLogService = appLogService;
            _emailL = emailL;
            _environment = environment;
            _company = companyOptions.Value;
        }

        /// <summary>Yeni sipariş: yöneticilere bildirim ve e-posta, müşteriye (sitede kullandığı dilde) e-posta.</summary>
        public Task OrderCreatedAsync(int orderId) => TryAsync("Yeni sipariş", orderId, async () =>
        {
            var (order, customerEmail) = Load(orderId);
            var payment = IsCard(order) ? "Kredi kartı, ödeme bekleniyor" : "EFT / Havale";

            await Task.WhenAll(
                NotifyAdminsAsync("Yeni sipariş", order,
                    pushTitle: "🛍️ Yeni Sipariş!",
                    pushBody: $"{CustomerName(order)}, #{order.Id} nolu siparişi oluşturdu. Tutar: {Money(order.GrandTotal, order.CurrencyCode, AdminCulture)} ({payment})",
                    buildBody: () => BuildBody(order, OrderContent(order),
                        title: $"{SystemName} siparişi alındı",
                        intro: $"{CustomerName(order)} ({customerEmail}) yeni bir sipariş oluşturdu.",
                        infoHtml: Encode(IsCard(order)
                            ? "Ödeme yöntemi: Kredi kartı. Ödeme henüz alınmadı; alınınca ayrıca anlık bildirim gelir."
                            : "Ödeme yöntemi: EFT / Havale."))),
                TryAsync("Yeni sipariş", orderId, () => SendToCustomerAsync(customerEmail,
                    _emailL["Siparişiniz alındı: #{0}", order.Id],
                    BuildBody(order, OrderContent(order),
                        title: _emailL["Siparişinizi aldık"],
                        intro: _emailL["Merhaba {0}, siparişiniz için teşekkür ederiz.", CustomerName(order)],
                        infoHtml: CustomerPaymentInfo(order)))));
        });

        /// <summary>Müşteri siparişini iptal etti: yöneticilere bildirim ve e-posta.</summary>
        public Task OrderCancelledByCustomerAsync(int orderId) => TryAsync("Sipariş iptali", orderId, async () =>
        {
            var (order, customerEmail) = Load(orderId);

            await NotifyAdminsAsync("Sipariş iptal edildi", order,
                pushTitle: "❌ Sipariş İptal Edildi",
                pushBody: $"{CustomerName(order)}, #{order.Id} nolu siparişini iptal etti. Tutar: {Money(order.GrandTotal, order.CurrencyCode, AdminCulture)}",
                buildBody: () => BuildBody(order, OrderContent(order),
                    title: $"{SystemName}: sipariş iptal edildi",
                    intro: $"{CustomerName(order)} ({customerEmail}) siparişini iptal etti.",
                    infoHtml: Encode(IsCard(order)
                        ? "Ödeme yöntemi: Kredi kartı. Sipariş, kart ödemesi alınmadan iptal edildi."
                        : "Ödeme yöntemi: EFT / Havale. Müşteri havaleyi yapmış olabilir, hesabınızı kontrol edin.")));
        });

        /// <summary>Müşteri iade talebi açtı: yöneticilere bildirim ve e-posta.</summary>
        public Task ReturnRequestedAsync(int orderId, int returnId) => TryAsync("İade talebi", orderId, async () =>
        {
            var (order, customerEmail) = Load(orderId);
            var ret = _returnService.GetReturnsByOrderId(orderId, order.UserId).FirstOrDefault(x => x.Id == returnId)
                ?? throw new InvalidOperationException($"İade talebi bulunamadı. ReturnId: {returnId}");

            var reason = string.IsNullOrWhiteSpace(ret.ManuelDescriptionForReason)
                ? ret.ReturnReason?.Reasondesc
                : $"{ret.ReturnReason?.Reasondesc} - {ret.ManuelDescriptionForReason}";

            await NotifyAdminsAsync("İade talebi", order,
                pushTitle: "↩️ İade Talebi",
                pushBody: $"{CustomerName(order)}, #{order.Id} nolu sipariş için iade talebi açtı. Tutar: {Money(ret.ReturnGrandTotal, ret.CurrencyCode, AdminCulture)}",
                buildBody: () => BuildBody(order, ReturnContent(ret),
                    title: $"{SystemName}: iade talebi",
                    intro: $"{CustomerName(order)} ({customerEmail}) iade talebi açtı. İade no: {ret.Id}",
                    infoHtml: $"<b>İade sebebi:</b> {Encode(reason)}<br><br><b>İade hesabı</b><br>{Encode(ret.BankName)}<br>{Encode(ret.AccountHolderName)}<br>IBAN: {Encode(ret.IBAN)}"));
        });

        /// <summary>
        /// Sipariş kargoya verildi ya da takip no düzeltildi: müşteriye e-posta. Gönderilemezse false.
        /// İşlemi yönetici yaptığı için müşterinin dili bilinmez; e-posta Türkçedir.
        /// </summary>
        public Task<bool> OrderShippedAsync(int orderId, bool isCorrection) => TryAsync("Kargo", orderId, async () =>
        {
            var (order, customerEmail) = Load(orderId);

            var url = CargoTracking.Url(order.KargoSirketi, order.KargoTakipNo);
            var info = new StringBuilder()
                .Append($"<b>Kargo firması:</b> {Encode(order.KargoSirketi)}<br>")
                .Append($"<b>Takip no:</b> {Encode(order.KargoTakipNo)}");
            if (url != null)
                info.Append($"<br><br><a href=\"{Encode(url)}\" style=\"display:inline-block;padding:10px 20px;background:#222;color:#fff;border-radius:6px;text-decoration:none\">Gönderiyi takip et</a>");

            var body = WithCulture(AdminCulture, () => BuildBody(order, OrderContent(order),
                title: isCorrection ? "Kargo bilginiz güncellendi" : "Siparişiniz kargoya verildi",
                intro: isCorrection
                    ? $"Merhaba {CustomerName(order)}, siparişinizin güncel kargo takip bilgisi aşağıdadır. Lütfen önceki numarayı dikkate almayın."
                    : $"Merhaba {CustomerName(order)}, siparişiniz yola çıktı. Takip numarasının sorguda görünmesi biraz zaman alabilir.",
                infoHtml: info.ToString()));

            await SendToCustomerAsync(customerEmail,
                isCorrection ? $"Kargo takip bilginiz güncellendi: #{order.Id}" : $"Siparişiniz kargoya verildi: #{order.Id}",
                body);
        });

        private (OrderDetailedDto Order, string? CustomerEmail) Load(int orderId)
        {
            var order = _orderService.GetDetailedOrderById(orderId)
                ?? throw new InvalidOperationException("Sipariş bulunamadı.");
            return (order, _userService.GetById(order.UserId)?.Email);
        }

        private async Task<bool> TryAsync(string what, int orderId, Func<Task> send)
        {
            try
            {
                await send();
                return true;
            }
            catch (Exception ex)
            {
                await _appLogService.ErrorAsync("Order", "OrderNotifier",
                    $"{what} bilgilendirmesi gönderilemedi. OrderId: {orderId}", ex);
                return false;
            }
        }

        /// <summary>Kanallar birbirinden bağımsızdır: birindeki hata diğerlerini engellemez.</summary>
        private Task NotifyAdminsAsync(string what, OrderDetailedDto order, string pushTitle, string pushBody, Func<string> buildBody)
        {
            return Task.WhenAll(
                TryAsync(what, order.Id, () => _notificationService.SendToAdmin(pushTitle, pushBody)),
                TryAsync(what, order.Id, async () =>
                {
                    var recipients = AdminRecipients();
                    if (recipients.Length == 0)
                        throw new InvalidOperationException("Yönetici e-posta adresi (Company:OrderNotificationEmails veya Company:Email) tanımlı değil.");

                    var subject = $"{_environment.SystemTag()} {what}: #{order.Id} - {CustomerName(order)}";
                    var body = WithCulture(AdminCulture, buildBody);

                    await Task.WhenAll(recipients.Select(to =>
                        TryAsync(what, order.Id, () => _emailService.SendAsync(to, subject, body))));
                }));
        }

        private Task SendToCustomerAsync(string? customerEmail, string subject, string body)
        {
            if (string.IsNullOrWhiteSpace(customerEmail))
                throw new InvalidOperationException("Müşterinin e-posta adresi yok.");

            // Canlıda müşteri etiket görmez
            if (!_environment.IsProduction())
                subject = $"{_environment.SystemTag()} {subject}";

            return _emailService.SendAsync(customerEmail, subject, body);
        }

        private string SystemName => _environment.IsProduction() ? "Canlı sistem" : "Test sistemi";

        private string CustomerPaymentInfo(OrderDetailedDto order)
        {
            if (IsCard(order))
                return Encode(_emailL["Siparişiniz, kredi kartı ödemeniz tamamlandığında işleme alınacaktır."]);

            var info = Encode(_emailL["Siparişiniz, ödemeniz hesabımıza geçtiğinde işleme alınacaktır. Lütfen açıklamaya sipariş numaranızı yazın."]);
            var bank = _company.BankAccount;
            if (string.IsNullOrWhiteSpace(bank?.IBAN))
                return info;

            return $"{info}<br><br>{Encode(bank.BankName)}<br>{Encode(bank.AccountHolder)}<br><b>IBAN: {Encode(bank.IBAN)}</b>";
        }

        /// <summary>E-postadaki ürün tablosunun satırları ve toplamları.</summary>
        private string OrderContent(OrderDetailedDto order)
        {
            var html = new StringBuilder();
            foreach (var item in order.Items)
                AddItem(html, item.ProductName, item.ProductCode, item.Quantity, Money(item.LineTotal, order.CurrencyCode));

            AddTotal(html, _emailL["Ürün toplamı"], Money(order.ProductTotal, order.CurrencyCode));
            AddTotal(html, _emailL["Kargo"], Money(order.CargoAmount, order.CurrencyCode));
            if (order.DiscountAmount > 0)
                AddTotal(html, _emailL["İndirim"], "-" + Money(order.DiscountAmount, order.CurrencyCode));
            AddTotal(html, _emailL["Genel toplam"], Money(order.GrandTotal, order.CurrencyCode), bold: true);
            return html.ToString();
        }

        private static string ReturnContent(ReturnHeaderDto ret)
        {
            var html = new StringBuilder();
            foreach (var item in ret.Details)
                AddItem(html, item.ProductName, item.ProductCode, item.ReturnQuantity, Money(item.ReturnLineTotal, ret.CurrencyCode));

            AddTotal(html, "Ürün toplamı", Money(ret.ReturnProductTotal, ret.CurrencyCode));
            AddTotal(html, "Kargo", Money(ret.ReturnCargoAmount, ret.CurrencyCode));
            AddTotal(html, "İade toplamı", Money(ret.ReturnGrandTotal, ret.CurrencyCode), bold: true);
            return html.ToString();
        }

        private string BuildBody(OrderDetailedDto order, string contentHtml, string title, string intro, string infoHtml)
        {
            var a = order.Address;
            var address = a == null
                ? "-"
                : $"{Encode(CustomerName(order))}<br>{Encode($"{a.Mahalle} {a.Adres}".Trim())}<br>{Encode($"{a.Ilce} / {a.Il}")}<br>{Encode(a.Telefon)}";

            var template = File.ReadAllText(
                Path.Combine(_environment.ContentRootPath, "EmailTemplates", "OrderInfo.html"));

            return template
                .Replace("{{logo}}", Encode(_company.LogoUrlForEmail))
                .Replace("{{Company}}", Encode(_company.Name))
                .Replace("{{Title}}", Encode(title))
                .Replace("{{OrderNoLabel}}", Encode(_emailL["Sipariş No"]))
                .Replace("{{OrderNo}}", order.Id.ToString(CultureInfo.InvariantCulture))
                .Replace("{{OrderDate}}", order.OrderDate.ToString("dd.MM.yyyy HH:mm", CultureInfo.InvariantCulture))
                .Replace("{{ProductLabel}}", Encode(_emailL["Ürün"]))
                .Replace("{{QuantityLabel}}", Encode(_emailL["Adet"]))
                .Replace("{{AmountLabel}}", Encode(_emailL["Tutar"]))
                .Replace("{{AddressLabel}}", Encode(_emailL["Teslimat adresi"]))
                .Replace("{{Info}}", infoHtml)
                .Replace("{{Intro}}", Encode(intro))
                .Replace("{{Items}}", contentHtml)
                .Replace("{{Address}}", address);
        }

        private static void AddItem(StringBuilder html, string? name, string? code, int quantity, string amount)
        {
            const string cell = "padding:8px;border-bottom:1px solid #eee";
            html.Append($"<tr><td style=\"{cell}\">{Encode(name)}<br><span style=\"color:#888;font-size:12px\">{Encode(code)}</span></td>")
                .Append($"<td align=\"center\" style=\"{cell}\">{quantity}</td>")
                .Append($"<td align=\"right\" style=\"{cell};white-space:nowrap\">{Encode(amount)}</td></tr>");
        }

        private static void AddTotal(StringBuilder html, string label, string amount, bool bold = false)
        {
            var weight = bold ? "bold" : "normal";
            html.Append($"<tr><td colspan=\"2\" align=\"right\" style=\"padding:4px 8px;font-weight:{weight}\">{Encode(label)}</td>")
                .Append($"<td align=\"right\" style=\"padding:4px 8px;font-weight:{weight};white-space:nowrap\">{Encode(amount)}</td></tr>");
        }

        /// <summary>
        /// Company:OrderNotificationEmails (virgülle ayrılmış), boşsa Company:Email.
        /// Admin rolündeki kullanıcıların adresi kullanılmaz: gerçek olmayan bir giriş adresine müşteri bilgisi gitmesin.
        /// </summary>
        private string[] AdminRecipients()
        {
            var configured = string.IsNullOrWhiteSpace(_company.OrderNotificationEmails)
                ? _company.Email
                : _company.OrderNotificationEmails;

            return (configured ?? "")
                .Split(new[] { ',', ';' }, StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
                .Distinct(StringComparer.OrdinalIgnoreCase)
                .ToArray();
        }

        /// <summary>Yönetici e-postası, müşteri siteyi hangi dilde kullanırsa kullansın Türkçe olur.</summary>
        private static string WithCulture(CultureInfo culture, Func<string> build)
        {
            var (previous, previousUi) = (CultureInfo.CurrentCulture, CultureInfo.CurrentUICulture);
            try
            {
                CultureInfo.CurrentCulture = CultureInfo.CurrentUICulture = culture;
                return build();
            }
            finally
            {
                CultureInfo.CurrentCulture = previous;
                CultureInfo.CurrentUICulture = previousUi;
            }
        }

        private static bool IsCard(OrderDetailedDto order) => order.PaymentMethod == PaymentMethods.CreditCard;

        private static string CustomerName(OrderDetailedDto order)
        {
            var name = $"{order.Address?.Ad} {order.Address?.Soyad}".Trim();
            return name.Length == 0 ? "Misafir" : name;
        }

        private static string Money(decimal amount, string? currencyCode, CultureInfo? culture = null)
            => $"{amount.ToString("N2", culture ?? CultureInfo.CurrentCulture)} {currencyCode?.ToUpperInvariant()}".Trim();

        private static string Encode(string? value) => WebUtility.HtmlEncode(value ?? "");
    }
}
