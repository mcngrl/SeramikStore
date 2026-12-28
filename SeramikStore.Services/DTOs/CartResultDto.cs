namespace SeramikStore.Services.DTOs
{
	public class CartResultDto
	{
		public List<CartItemDto> Items { get; set; } = new();
		public CartSummaryDto Summary { get; set; }

		/// <summary>Girilmiş kupon; yoksa null.</summary>
		public SeramikStore.Contracts.Coupon.CartCouponDto? Coupon { get; set; }

		// Kargoya verilme süreleri (iş günü): FulfillmentSetting tablosundan doldurulur
		public int InStockShipDays { get; set; }
		public int MadeToOrderShipDays { get; set; }

		public bool HasMadeToOrderItems => Items.Any(x => x.IsMadeToOrder);

		// Siparişin tamamının kargoya verilme süresi: en uzun satır belirler
		public int EstimatedShipDays => HasMadeToOrderItems ? MadeToOrderShipDays : InStockShipDays;
	}

}
