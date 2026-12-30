using Microsoft.AspNetCore.Mvc;
using SeramikStore.Contracts.Order;
using SeramikStore.Entities.Enums;
using SeramikStore.Services;
using System.Net;
// + OrderController'daki using'lerin aynısı: IOrderService, INotificationService, IAppLogService namespace'leri

namespace SeramikStore.Web.Controllers
{
    // Callback'i ayrı controller'a koydum: OrderController'daki olası giriş/oturum filtresi
    // iyzico'dan gelen çapraz-site POST'u engellemesin diye.
    public class PaymentController : Controller
    {
        private readonly IOrderService _orderService;
        private readonly IIyzicoService _iyzico;
        private readonly IOrderPaymentService _orderPayment;
        private readonly INotificationService _notificationService;
        private readonly IAppLogService _appLogService;

        public PaymentController(
            IOrderService orderService,
            IIyzicoService iyzico,
            IOrderPaymentService orderPayment,
            INotificationService notificationService,
            IAppLogService appLogService)
        {
            _orderService = orderService;
            _iyzico = iyzico;
            _orderPayment = orderPayment;
            _notificationService = notificationService;
            _appLogService = appLogService;
        }

        // ------------------------------------------------------------------
        // 1) Siparişi iyzico ödeme sayfasına gönder (GET: ilk ödeme ve "tekrar dene" için)
        // ------------------------------------------------------------------
        [HttpGet]
        public async Task<IActionResult> Start(int orderId)
        {
            var userId = HttpContext.Session.GetInt32("session_UserId");
            if (userId is null)
                return RedirectToAction("Index", "Home");

            var order = _orderService.GetDetailedOrderById(orderId);

            // Başkasının siparişi açılmasın
            if (order == null || order.UserId != userId.Value)
                return RedirectToAction("Index", "Home");

            // Sadece "Ödeme Bekleniyor" (20) durumundaki ve henüz ödenmemiş sipariş ödenebilir
            if (order.OrderStatusCode != (int)OrderStatusCode.PaymentPending || _orderPayment.IsOrderPaid(orderId))
                return RedirectToAction("OrderInfo", "Order", new { id = orderId });

            var email = HttpContext.Session.GetString("session_Email") ?? "";

            var ip = HttpContext.Connection.RemoteIpAddress;
            var ipText = (ip == null || IPAddress.IsLoopback(ip))
                ? "85.34.78.112"   // localhost'ta test için
                : (ip.IsIPv4MappedToIPv6 ? ip.MapToIPv4().ToString() : ip.ToString());

            var lines = order.Items.Select(i => new IyzicoBasketLine
            {
                Id = i.ProductCode ?? "P",
                Name = i.ProductName ?? "Urun",
                Price = i.LineTotal - i.DiscountAmount
            }).ToList();

            if (order.CargoAmount > 0)
                lines.Add(new IyzicoBasketLine { Id = "KARGO", Name = "Kargo", Price = order.CargoAmount });

            var req = new IyzicoCheckoutRequest
            {
                OrderId = order.Id,
                UserId = userId.Value,
                CurrencyCode = order.CurrencyCode ?? "TRY",
                CallbackUrl = Url.Action("IyzicoCallback", "Payment", null, Request.Scheme)!,
                Ip = ipText,
                Locale = System.Globalization.CultureInfo.CurrentUICulture.TwoLetterISOLanguageName == "tr" ? "tr" : "en",
                BuyerName = order.Address?.Ad ?? "",
                BuyerSurname = order.Address?.Soyad ?? "",
                BuyerEmail = email,
                BuyerPhone = order.Address?.Telefon ?? "",
                City = order.Address?.Il ?? "",
                AddressText = $"{order.Address?.Adres} {order.Address?.Ilce}".Trim(),
                Lines = lines
            };

            var init = await _iyzico.StartAsync(req);

            if (!init.Success)
            {
                // REQ/RES: iyzico'ya giden gerçek istek ve dönen ham cevap (destek ekibi için)
                await _appLogService.ErrorAsync("Iyzico", "StartAsync",
                    $"E.Code: {init.ErrorCode} | E.Message: {init.ErrorMessage} | OrderId: {orderId} | REQ: {init.RequestJson} | RES: {init.ResponseJson}");

                TempData["Error"] = "Ödeme sayfası açılamadı. Lütfen sipariş sayfasından tekrar deneyin.";
                return RedirectToAction("OrderInfo", "Order", new { id = orderId });
            }

            await _appLogService.SuccessAsync("Iyzico", "StartAsync",
                $"Iyzico başlatma başarılı. OrderId: {orderId} | Token: {init.Token}");

            _orderPayment.AddInitiated(order.Id, init.Token!, init.Price, req.CurrencyCode);
            return Redirect(init.PaymentPageUrl!);
        }

        // ------------------------------------------------------------------
        // 2) iyzico kullanıcıyı buraya POST ile döndürür (form alanı: token)
        //    Çapraz-site POST olduğu için antiforgery ve oturum yok; siparişi token'dan buluyoruz.
        // ------------------------------------------------------------------
        [HttpPost]
        [IgnoreAntiforgeryToken]
        public async Task<IActionResult> IyzicoCallback([FromForm] string token)
        {
            var pay = string.IsNullOrWhiteSpace(token) ? null : _orderPayment.GetByToken(token);
            if (pay == null)
                return RedirectToAction("Index", "Home");

            // Sonucu her zaman iyzico'dan sunucu tarafında sorgula
            var r = await _iyzico.RetrieveAsync(token);

            // Sipariş eşleşmesi ve tutar kontrolü (taksit farkı olursa PaidPrice >= Price)
            var valid = r.Success && r.OrderId == pay.OrderId && r.PaidPrice >= pay.Price;

            var alreadyPaid = _orderPayment.IsOrderPaid(pay.OrderId);

            var first = _orderPayment.Complete(token, valid, r.PaymentId, r.PaidPrice,
                r.ErrorCode, valid ? null : (r.ErrorMessage ?? "Doğrulama hatası"));

            if (!first)   // aynı callback ikinci kez geldi (sayfa yenileme vb.)
                return RedirectToAction("OrderInfo", "Order", new { id = pay.OrderId });

            // Ödeme süresi dolduğu için iptal edilmiş (stoğu geri eklenmiş) siparişe ödeme gelmiş olabilir:
            // sipariş canlandırılmaz, para iadesi için admin uyarılır.
            var isCancelled = valid
                && _orderService.GetDetailedOrderById(pay.OrderId)?.OrderStatusCode == (int)OrderStatusCode.Cancelled;

            if (isCancelled)
            {
                await _appLogService.ErrorAsync("Iyzico", "Callback",
                    $"İptal edilmiş siparişe ödeme alındı. OrderId: {pay.OrderId} | PaymentId: {r.PaymentId} | PaidPrice: {r.PaidPrice}");

                await _notificationService.SendToAdmin(
                    "⚠️ İptal Edilmiş Siparişe Ödeme",
                    $"#{pay.OrderId} nolu sipariş iptal edilmişken kartla ödeme alındı (PaymentId: {r.PaymentId}). Para iadesi gerekiyor.");

                TempData["Error"] = "Siparişiniz ödeme süresi dolduğu için iptal edilmişti. Ödemeniz iade edilecek; bilgi için bizimle iletişime geçebilirsiniz.";
            }
            else if (valid)
            {
                if (!alreadyPaid)
                {
                    var upd = _orderService.UpdateOrderStatus(pay.OrderId, (int)OrderStatusCode.PaymentReceived, pay.UserId);
                    if (upd.IsSuccess)
                    {
                        await _notificationService.SendToAdmin(
                            "💳 Kartla Ödeme Alındı",
                            $"#{pay.OrderId} nolu sipariş için kartla ödeme alındı.");
                    }
                    else
                    {
                        await _appLogService.ErrorAsync("Iyzico", "Callback",
                            $"Ödeme alındı ama durum güncellenemedi. OrderId: {pay.OrderId} | PaymentId: {r.PaymentId}");

                        await _notificationService.SendToAdmin(
                            "⚠️ Ödeme Alındı, Durum Güncellenemedi",
                            $"#{pay.OrderId} nolu sipariş için kartla ödeme alındı (PaymentId: {r.PaymentId}) ama sipariş durumu 'Ödeme Alındı'ya geçirilemedi. Elle kontrol edin.");
                    }
                }
                else
                {
                    await _notificationService.SendToAdmin(
                        "⚠️ Mükerrer Ödeme",
                        $"#{pay.OrderId} nolu sipariş için ikinci bir kart ödemesi alındı (PaymentId: {r.PaymentId}). İade gerekebilir.");
                }

                TempData["Success"] = "Ödemeniz alındı. Teşekkür ederiz.";
            }
            else
            {
                await _appLogService.ErrorAsync("Iyzico", "Callback",
                    $"Ödeme başarısız/doğrulanamadı. OrderId: {pay.OrderId} | E.Code: {r.ErrorCode} | E.Message: {r.ErrorMessage} | PaidPrice: {r.PaidPrice} | Beklenen: {pay.Price}");

                TempData["Error"] = "Ödeme tamamlanamadı. Sipariş sayfasından tekrar deneyebilirsiniz.";
            }

            return RedirectToAction("OrderInfo", "Order", new { id = pay.OrderId });
        }
    }
}