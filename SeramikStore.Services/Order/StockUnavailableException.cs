namespace SeramikStore.Services
{
    /// <summary>Sipariş oluşurken sepetteki bir ürünün stoğu artık yetmiyordu; sipariş oluşmadı, stok değişmedi.</summary>
    public class StockUnavailableException : Exception
    {
        /// <summary>sp_Order_Create'in THROW ile verdiği hata numarası.</summary>
        public const int SqlErrorNumber = 51002;

        public StockUnavailableException(Exception inner) : base("Stok yetersiz.", inner) { }
    }
}
