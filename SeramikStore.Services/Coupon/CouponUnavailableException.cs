namespace SeramikStore.Services
{
    /// <summary>Sipariş oluşurken kupon artık kullanılamıyordu; sipariş oluşmadı.</summary>
    public class CouponUnavailableException : Exception
    {
        /// <summary>sp_Order_Create'in THROW ile verdiği hata numarası.</summary>
        public const int SqlErrorNumber = 51001;

        public CouponUnavailableException(Exception inner) : base("Kupon kullanılamıyor.", inner) { }
    }
}
