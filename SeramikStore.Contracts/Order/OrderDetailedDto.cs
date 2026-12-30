
using SeramikStore.Contracts.Return;

namespace SeramikStore.Contracts.Order
{
    public class OrderDetailedDto
    {
        // Header
        public int Id { get; set; }
        public DateTime OrderDate { get; set; }
        public DateTime? DeliveryDate { get; set; }
        public string OrderStatus { get; set; }
        public int OrderStatusCode { get; set; }
        public decimal CargoAmount { get; set; }
        public int UserId { get; set; }
        public string CurrencyCode { get; set; }
        /// <summary>"CreditCard" | "Transfer"; null = alan eklenmeden önceki sipariş</summary>
        public string? PaymentMethod { get; set; }
        public decimal ProductTotal { get; set; }
        /// <summary>Kupon indirimi; GrandTotal'dan düşülmüştür.</summary>
        public decimal DiscountAmount { get; set; }
        public int? DiscountPercent { get; set; }
        public string? CouponCode { get; set; }
        /// <summary>Kargo ücretsiz kuponla silinen kargo tutarı; 0'dan büyükse kargo ücretsizdir (CargoAmount = 0).</summary>
        public decimal ShippingDiscount { get; set; }
        public decimal GrandTotal { get; set; }
        public string KargoSirketi { get; set; }
        public DateTime? KargoyaVerilmeTarihi { get; set; }
        public string KargoTakipNo { get; set; }

        // Child Collections
        public List<OrderDetailItemDto> Items { get; set; } = new();
        public OrderAddressDto Address { get; set; }
        public List<OrderStatusProcessDto> StatusProcess { get; set; } = new();

        public List<OrderStatusHistoryDto> StatusHistory { get; set; } = new();

        public List<StatusOptionDto> NextStatusesForUpdate { get; set; } = new();

        public bool ThisOrderCanBeCanceledByCustomer { get; set; }
        public bool ThisOrderIsReturnableByCustomer { get; set; }

        public ReturnList returnList { get; set; }
    }
}

