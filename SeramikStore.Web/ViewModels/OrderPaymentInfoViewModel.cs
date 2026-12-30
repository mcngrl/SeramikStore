namespace SeramikStore.Web.ViewModels
{
    public class OrderPaymentInfoViewModel
    {
        public List<CartItem> Items { get; set; }
        public UserAddressViewModel Address { get; set; }

        public decimal TotalAmount { get; set; }
        public decimal CargoAmount { get; set; }
        public decimal ShippingDiscount { get; set; }   // kargo ücretsiz kuponla silinen kargo
        public decimal DiscountAmount { get; set; }   // kupon indirimi; GrandTotal'dan düşülmüş
        public decimal GrandTotal { get; set; }
        public string CurrencyCode { get; set; }

        public string? CouponCode { get; set; }

        /// <summary>Formla geri gönderilir: müşterinin gördüğü tutar değiştiyse sipariş oluşmaz.</summary>
        public string DisplayedTotal => OrderCreatePostModel.FormatTotal(GrandTotal);

        public string PaymentMethod { get; set; } = PaymentMethods.Transfer;
        public bool IsCardPayment => PaymentMethod == PaymentMethods.CreditCard;


        public string Iban { get; set; }
        public string BankName { get; set; }
        public string BankAccountHolder { get; set; }
    }

}
