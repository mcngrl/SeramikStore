using SeramikStore.Contracts.Coupon;

namespace SeramikStore.Web.ViewModels
{
    /// <summary>Yeni kupon partisi formu.</summary>
    public class CouponBatchCreateViewModel
    {
        public string? Name { get; set; }
        public int Quantity { get; set; } = 100;
        public int DiscountPercent { get; set; } = 10;
        public bool FreeShipping { get; set; }
        public DateTime ValidUntil { get; set; }

        public CouponBatchCreateDto ToDto() => new()
        {
            Name = Name?.Trim() ?? "",
            Quantity = Quantity,
            DiscountPercent = DiscountPercent,
            FreeShipping = FreeShipping,
            ValidUntil = ValidUntil
        };
    }

    public class CouponBatchViewModel
    {
        public int Id { get; set; }
        public string Name { get; set; } = "";
        public int DiscountPercent { get; set; }
        public bool FreeShipping { get; set; }
        public DateTime ValidUntil { get; set; }
        public DateTime CreatedAt { get; set; }
        public int TotalCount { get; set; }
        public int UsedCount { get; set; }
        public int CancelledCount { get; set; }

        public bool IsExpired => ValidUntil.Date < DateTime.Today;
        public int RemainingCount => TotalCount - UsedCount - CancelledCount;

        public static CouponBatchViewModel From(CouponBatchDto dto) => new()
        {
            Id = dto.Id,
            Name = dto.Name,
            DiscountPercent = dto.DiscountPercent,
            FreeShipping = dto.FreeShipping,
            ValidUntil = dto.ValidUntil,
            CreatedAt = dto.CreatedAt,
            TotalCount = dto.TotalCount,
            UsedCount = dto.UsedCount,
            CancelledCount = dto.CancelledCount
        };
    }

    public class CouponIndexViewModel
    {
        public CouponBatchCreateViewModel Form { get; set; } = new();
        public List<CouponBatchViewModel> Batches { get; set; } = new();

        /// <summary>Kuponun geçerli olduğu ürün sayısı; 0 ise kuponlar hiçbir işe yaramaz.</summary>
        public int EligibleProductCount { get; set; }
    }

    public class CouponItemViewModel
    {
        public int Id { get; set; }
        public string Code { get; set; } = "";
        public bool IsCancelled { get; set; }
        public int? OrderId { get; set; }
        public DateTime? UsedAt { get; set; }

        public static CouponItemViewModel From(CouponDto dto) => new()
        {
            Id = dto.Id,
            Code = dto.Code,
            IsCancelled = dto.IsCancelled,
            OrderId = dto.OrderId,
            UsedAt = dto.UsedAt
        };
    }

    public class CouponBatchDetailViewModel
    {
        public CouponBatchViewModel Batch { get; set; } = new();
        public List<CouponItemViewModel> Coupons { get; set; } = new();
    }

    public class CouponProductViewModel
    {
        public int Id { get; set; }
        public string ProductCode { get; set; } = "";
        public string ProductName { get; set; } = "";
        public decimal UnitPrice { get; set; }
        public string CurrencyCode { get; set; } = "";
        public bool IsVisibleOnSite { get; set; }
        public bool IsCouponEligible { get; set; }
        public string? ImageThumbPath { get; set; }

        public static CouponProductViewModel From(CouponProductDto dto) => new()
        {
            Id = dto.Id,
            ProductCode = dto.ProductCode,
            ProductName = dto.ProductName,
            UnitPrice = dto.UnitPrice,
            CurrencyCode = dto.CurrencyCode,
            IsVisibleOnSite = dto.IsVisibleOnSite,
            IsCouponEligible = dto.IsCouponEligible,
            ImageThumbPath = dto.ImageThumbPath
        };
    }

    /// <summary>Karttaki QR kodun açtığı sayfa.</summary>
    public class CouponLandingViewModel
    {
        /// <summary>null = kod okunamadı</summary>
        public string? Code { get; set; }
        public bool IsMember { get; set; }
        public List<CouponProductViewModel> Products { get; set; } = new();
    }

    /// <summary>Yazdırılacak kartlar: yalnızca kullanılabilir kodlar.</summary>
    public class CouponPrintViewModel
    {
        public CouponBatchViewModel Batch { get; set; } = new();
        public List<string> Codes { get; set; } = new();

        /// <summary>QR adresinin kod öncesi kısmı, ör. https://www.site.com/kupon/</summary>
        public string BaseUrl { get; set; } = "";

        /// <summary>Kartta yazan kısa site adresi.</summary>
        public string SiteHost { get; set; } = "";

        /// <summary>Site bu bilgisayarda (localhost) açık: kartlar müşteride çalışmaz.</summary>
        public bool IsLocalSite { get; set; }
    }
}
