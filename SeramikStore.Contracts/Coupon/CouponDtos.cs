namespace SeramikStore.Contracts.Coupon
{
    /// <summary>Birlikte üretilen kuponlar (ör. bir stant günü için) ve kullanım sayıları.</summary>
    public class CouponBatchDto
    {
        public int Id { get; set; }
        public string Name { get; set; } = "";
        public int DiscountPercent { get; set; }
        /// <summary>Kupon kargoyu da ücretsiz yapar. DiscountPercent 0 ise yalnızca kargoyu.</summary>
        public bool FreeShipping { get; set; }

        /// <summary>Son geçerli gün (bu gün dahil).</summary>
        public DateTime ValidUntil { get; set; }
        public DateTime CreatedAt { get; set; }
        public int TotalCount { get; set; }
        public int UsedCount { get; set; }
        public int CancelledCount { get; set; }
    }

    public class CouponDto
    {
        public int Id { get; set; }
        public string Code { get; set; } = "";
        public bool IsCancelled { get; set; }
        public int? OrderId { get; set; }
        public DateTime? UsedAt { get; set; }
    }

    /// <summary>Kuponun geçerli olduğu ürünlerin seçimi ve müşteriye gösterimi için.</summary>
    public class CouponProductDto
    {
        public int Id { get; set; }
        public string ProductCode { get; set; } = "";
        public string ProductName { get; set; } = "";
        public decimal UnitPrice { get; set; }
        public string CurrencyCode { get; set; } = "";
        public bool AvailableForSale { get; set; }
        public bool IsCouponEligible { get; set; }
        public string? ImagePath { get; set; }

        /// <summary>Sitede görünüyor mu (satışta ve ana resmi var).</summary>
        public bool IsVisibleOnSite => AvailableForSale && !string.IsNullOrEmpty(ImagePath);

        public string? ImageThumbPath
        {
            get
            {
                if (string.IsNullOrEmpty(ImagePath))
                    return null;
                var extension = Path.GetExtension(ImagePath);
                return $"{ImagePath[..^extension.Length]}_thumb{extension}";
            }
        }
    }

    public enum CartCouponStatus
    {
        /// <summary>İndirim uygulandı.</summary>
        Applied,
        /// <summary>Kupon geçerli ama sepette geçerli olduğu ürün yok.</summary>
        NoEligibleItem,
        /// <summary>Giriş yapılmamış ya da misafir.</summary>
        MembersOnly,
        /// <summary>Kuponun bağlı olduğu sipariş iptal edildi ama ödeme sayfası hâlâ açık olabilir (en çok 1 saat).</summary>
        Waiting,
        /// <summary>Çok fazla hatalı deneme.</summary>
        Blocked,
        NotFound,
        Used,
        Cancelled,
        Expired
    }

    /// <summary>Sepetteki kuponun durumu.</summary>
    public class CartCouponDto
    {
        public string Code { get; set; } = "";
        public CartCouponStatus Status { get; set; }
        public int DiscountPercent { get; set; }
        public bool FreeShipping { get; set; }
        public DateTime? ValidUntil { get; set; }

        public bool IsApplied => Status == CartCouponStatus.Applied;

        /// <summary>Kod artık hiç kullanılamaz; saklamanın anlamı yok.</summary>
        public bool IsDead => Status is CartCouponStatus.NotFound or CartCouponStatus.Used
            or CartCouponStatus.Cancelled or CartCouponStatus.Expired;
    }

    public class CouponBatchCreateDto
    {
        public string Name { get; set; } = "";
        public int DiscountPercent { get; set; }
        public bool FreeShipping { get; set; }
        public DateTime ValidUntil { get; set; }
        public int Quantity { get; set; }
    }
}
