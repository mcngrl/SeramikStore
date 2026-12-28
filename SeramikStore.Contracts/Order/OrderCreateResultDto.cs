namespace SeramikStore.Contracts.Order
{ 
    public class OrderCreateDto
    {
        public int AddressId { get; set; }  
        public decimal CargoAmount { get; set; }
        public int UserId { get; set; }
        public string? PaymentMethod { get; set; }   // "CreditCard" | "Transfer"
        public string? CouponCode { get; set; }      // uygulanan kupon; yoksa null
    }

}