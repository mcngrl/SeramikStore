namespace SeramikStore.Services.DTOs
{
    public class CartSummaryDto
    {
        public decimal TotalAmount { get; set; }
        /// <summary>Ödenecek kargo; kargo ücretsiz kupon uygulanmışsa 0.</summary>
        public decimal CargoAmount { get; set; }
        /// <summary>Kargo ücretsiz kuponla silinen kargo tutarı; CargoAmount ve GrandTotal'dan düşülmüştür.</summary>
        public decimal ShippingDiscount { get; set; }
        /// <summary>Kupondan önceki kargo tutarı (siparişe bu gönderilir, kuponu sipariş prosedürü yeniden uygular).</summary>
        public decimal CargoBeforeCoupon => CargoAmount + ShippingDiscount;
        /// <summary>Kupon indirimi; GrandTotal'dan düşülmüştür.</summary>
        public decimal DiscountAmount { get; set; }
        public decimal GrandTotal { get; set; }
        public string CurrencyCode { get; set; }
    }

}

