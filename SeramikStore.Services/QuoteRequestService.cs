using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Hosting;
using SeramikStore.Services.Email;
using SeramikStore.Services.Infrastructure;
using System.Globalization;
using System.Net;

namespace SeramikStore.Services
{
    public class QuoteRequestDto
    {
        public int? ProductId { get; set; }
        public string? ProductCode { get; set; }
        public string? ProductName { get; set; }
        public int Quantity { get; set; }
        public string FullName { get; set; } = "";
        public string Email { get; set; } = "";
        public string? Phone { get; set; }
        public string? Note { get; set; }
        public string? RequestIp { get; set; }
    }

    public interface IQuoteRequestService
    {
        /// <summary>Teklif isteğini mağazanın e-posta adresine gönderir.</summary>
        Task SendAsync(QuoteRequestDto request);
    }

    public class QuoteRequestService : IQuoteRequestService
    {
        private readonly IEmailService _emailService;
        private readonly IConfiguration _config;
        private readonly IHostEnvironment _environment;

        public QuoteRequestService(IEmailService emailService, IConfiguration config, IHostEnvironment environment)
        {
            _emailService = emailService;
            _config = config;
            _environment = environment;
        }

        public async Task SendAsync(QuoteRequestDto request)
        {
            // Alıcı: Company:Email, yoksa gönderen adres
            var to = _config["Company:Email"];
            if (string.IsNullOrWhiteSpace(to))
                to = _config["EmailSettings:FromEmailAdress"];
            if (string.IsNullOrWhiteSpace(to))
                throw new InvalidOperationException("Teklif isteği için alıcı e-posta adresi (Company:Email) tanımlı değil.");

            static string E(string? s) => WebUtility.HtmlEncode(s ?? "");

            var product = string.IsNullOrWhiteSpace(request.ProductName)
                ? "-"
                : $"{E(request.ProductName)} ({E(request.ProductCode)})";

            var subject = $"{_environment.SystemTag()} Teklif isteği: {request.ProductName ?? "Ürün"} x {request.Quantity}";

            var body = $@"
<div style=""font-family:Arial,sans-serif;font-size:14px;color:#222"">
  <h3 style=""margin:0 0 12px"">Yeni teklif isteği</h3>
  <table cellpadding=""6"" style=""border-collapse:collapse"">
    <tr><td><b>Ürün</b></td><td>{product}</td></tr>
    <tr><td><b>Adet</b></td><td>{request.Quantity.ToString(CultureInfo.InvariantCulture)}</td></tr>
    <tr><td><b>Ad Soyad</b></td><td>{E(request.FullName)}</td></tr>
    <tr><td><b>E-posta</b></td><td><a href=""mailto:{E(request.Email)}"">{E(request.Email)}</a></td></tr>
    <tr><td><b>Telefon</b></td><td>{E(request.Phone)}</td></tr>
    <tr><td valign=""top""><b>Not</b></td><td>{E(request.Note).Replace("\n", "<br>")}</td></tr>
    <tr><td><b>IP</b></td><td>{E(request.RequestIp)}</td></tr>
  </table>
  <p style=""color:#666"">Müşteriye yanıt vermek için yukarıdaki e-posta adresini kullanın.</p>
</div>";

            await _emailService.SendAsync(to, subject, body);
        }
    }
}
