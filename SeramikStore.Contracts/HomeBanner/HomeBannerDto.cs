namespace SeramikStore.Contracts.HomeBanner
{
    /// <summary>Ana sayfa banner'ı ve tüm dillerdeki metinleri (admin ekranı ve önbellek için).</summary>
    public class HomeBannerDto
    {
        public int Id { get; set; }
        public string ImagePath { get; set; } = "";
        public string? MobileImagePath { get; set; }

        /// <summary>İsteğe bağlı video (MP4); hazır olana kadar resim gösterilir.</summary>
        public string? VideoPath { get; set; }
        public string? LinkUrl { get; set; }
        public int DisplayOrder { get; set; }
        public bool IsActive { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
        public int? UpdatedByUserId { get; set; }

        public List<HomeBannerTranslationDto> Translations { get; set; } = new();

        public HomeBannerTranslationDto? GetTranslation(string cultureCode) =>
            Translations.FirstOrDefault(t => string.Equals(t.CultureCode, cultureCode, StringComparison.OrdinalIgnoreCase));

        /// <summary>Verilen anda yayında mı (aktif ve tarih aralığında).</summary>
        public bool IsLiveAt(DateTime now) =>
            IsActive
            && (!StartDate.HasValue || StartDate.Value <= now)
            && (!EndDate.HasValue || EndDate.Value >= now);
    }

    public class HomeBannerTranslationDto
    {
        public string CultureCode { get; set; } = "";
        public string Title { get; set; } = "";
        public string? Description { get; set; }
        public string? ButtonText { get; set; }
    }

    /// <summary>Admin formundan gelen kayıt bilgisi. Resim yolları web katmanında yüklenip doldurulur.</summary>
    public class HomeBannerSaveDto
    {
        public int Id { get; set; }
        public string ImagePath { get; set; } = "";
        public string? MobileImagePath { get; set; }

        /// <summary>İsteğe bağlı video (MP4); hazır olana kadar resim gösterilir.</summary>
        public string? VideoPath { get; set; }
        public string? LinkUrl { get; set; }
        public bool IsActive { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }

        /// <summary>Başlığı boş olan dilin çevirisi silinir.</summary>
        public List<HomeBannerTranslationDto> Translations { get; set; } = new();
    }

    /// <summary>Ana sayfada gösterilecek, seçili dile çözülmüş banner.</summary>
    public class HomeBannerSlideDto
    {
        public int Id { get; set; }
        public string ImagePath { get; set; } = "";
        public string? MobileImagePath { get; set; }

        /// <summary>İsteğe bağlı video (MP4); hazır olana kadar resim gösterilir.</summary>
        public string? VideoPath { get; set; }
        public string? LinkUrl { get; set; }
        public string Title { get; set; } = "";
        public string? Description { get; set; }
        public string? ButtonText { get; set; }
    }
}
