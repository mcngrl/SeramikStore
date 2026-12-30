using Microsoft.Extensions.Options;
using SeramikStore.Contracts.Order;
using SeramikStore.Entities.Enums;

namespace SeramikStore.Services
{
    /// <summary>appsettings "PaymentDeadline": ödeme bekleyen siparişin stoğu en fazla ne kadar tutulur.</summary>
    public class PaymentDeadlineSettings
    {
        /// <summary>Havale / EFT siparişi için bekleme süresi (saat).</summary>
        public int TransferHours { get; set; } = 48;

        /// <summary>Kartla ödeme sayfasından dönmeyen sipariş için bekleme süresi (dakika).</summary>
        public int CreditCardMinutes { get; set; } = 60;
    }

    public interface IPaymentDeadlineService
    {
        /// <summary>Ödeme süresi dolmuş siparişleri işaretler; admin bunları elle iptal edip stoğu serbest bırakır.</summary>
        void MarkOverduePayments(IEnumerable<OrderAdminListItemDto> orders);
    }

    public class PaymentDeadlineService : IPaymentDeadlineService
    {
        private const string CreditCard = "CreditCard";

        private readonly PaymentDeadlineSettings _settings;

        public PaymentDeadlineService(IOptions<PaymentDeadlineSettings> settings)
        {
            _settings = settings.Value;
        }

        public void MarkOverduePayments(IEnumerable<OrderAdminListItemDto> orders)
        {
            var now = DateTime.Now; // OrderDate sunucuda GETDATE() ile yazılıyor

            foreach (var order in orders)
            {
                if (order.OrderStatusCode != (int)OrderStatusCode.PaymentPending)
                    continue;

                // Ödeme yöntemi boş olan eski siparişler havale sayılır
                var deadline = order.PaymentMethod == CreditCard
                    ? order.OrderDate.AddMinutes(_settings.CreditCardMinutes)
                    : order.OrderDate.AddHours(_settings.TransferHours);

                order.IsPaymentOverdue = now > deadline;
            }
        }
    }
}
