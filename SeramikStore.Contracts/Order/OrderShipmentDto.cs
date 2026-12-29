namespace SeramikStore.Contracts.Order
{
    public class OrderShipmentDto
    {
        public int OrderId { get; set; }
        public required string CargoCompany { get; set; }
        public required string TrackingNo { get; set; }
    }
}
