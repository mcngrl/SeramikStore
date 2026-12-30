namespace SeramikStore.Contracts.Order
{
    public class OrderAdminListItemDto
    {
        public int Id { get; set; }
        public DateTime OrderDate { get; set; }

        public decimal ProductTotal { get; set; }
        public decimal CargoAmount { get; set; }
        public decimal DiscountAmount { get; set; }
        public decimal GrandTotal { get; set; }

        public string CurrencyCode { get; set; }
        /// <summary>"CreditCard" | "Transfer"; null = bilinmiyor (eski sipariş)</summary>
        public string? PaymentMethod { get; set; }
        public int OrderStatusCode { get; set; }
        public string OrderStatus { get; set; }
        /// <summary>Ödeme bekleniyor ve süresi doldu (IPaymentDeadlineService doldurur); admin iptal etmeli.</summary>
        public bool IsPaymentOverdue { get; set; }

        // Kullanıcı Bilgisi
        public int UserId { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Email { get; set; }
    }
}
