namespace SeramikStore.Contracts.Order
{
    /// <summary>sp_Order_CancelLastStatus'un döndürdüğü Result değerleri.</summary>
    public enum CancelLastStatusResult
    {
        /// <summary>İptal geri alınamaz: siparişin kuponu başka bir siparişte kullanıldı.</summary>
        CouponInUse = 0,
        Reverted = 1,
        /// <summary>İptal geri alınamaz: iptalle stoğa dönen ürünlerin stoğu artık yetmiyor.</summary>
        OutOfStock = 2
    }
}
