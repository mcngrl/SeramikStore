namespace SeramikStore.Contracts.Admin
{
    /// <summary>Kargoya verilme süreleri (iş günü).</summary>
    public class FulfillmentSettingDto
    {
        public const int DefaultInStockShipDays = 2;
        public const int DefaultMadeToOrderShipDays = 20;

        public int InStockShipDays { get; set; } = DefaultInStockShipDays;
        public int MadeToOrderShipDays { get; set; } = DefaultMadeToOrderShipDays;
        public DateTime? UpdatedAt { get; set; }
        public int? UpdatedByUserId { get; set; }
    }
}
