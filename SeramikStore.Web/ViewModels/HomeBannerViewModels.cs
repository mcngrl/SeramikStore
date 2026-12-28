using SeramikStore.Contracts.HomeBanner;

namespace SeramikStore.Web.ViewModels
{
    public enum HomeBannerStatus
    {
        Live,
        Scheduled,
        Expired,
        Inactive
    }

    /// <summary>Admin banner listesindeki satır.</summary>
    public class HomeBannerListItemViewModel
    {
        public int Id { get; set; }
        public string ImagePath { get; set; } = "";
        public bool HasMobileImage { get; set; }
        public bool HasVideo { get; set; }
        public string Title { get; set; } = "";
        public string? LinkUrl { get; set; }
        public bool IsActive { get; set; }
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }
        public HomeBannerStatus Status { get; set; }

        /// <summary>Türkçe dışında metni girilmiş diller (ör. en, bg).</summary>
        public List<string> TranslatedCultures { get; set; } = new();

        public static HomeBannerListItemViewModel From(HomeBannerDto dto, DateTime now) => new()
        {
            Id = dto.Id,
            ImagePath = dto.ImagePath,
            HasMobileImage = !string.IsNullOrEmpty(dto.MobileImagePath),
            HasVideo = !string.IsNullOrEmpty(dto.VideoPath),
            Title = dto.GetTranslation(SeramikStore.Services.HomeBannerService.DefaultCultureCode)?.Title ?? "",
            LinkUrl = dto.LinkUrl,
            IsActive = dto.IsActive,
            StartDate = dto.StartDate,
            EndDate = dto.EndDate,
            Status = !dto.IsActive ? HomeBannerStatus.Inactive
                : dto.IsLiveAt(now) ? HomeBannerStatus.Live
                : dto.StartDate.HasValue && dto.StartDate.Value > now ? HomeBannerStatus.Scheduled
                : HomeBannerStatus.Expired,
            TranslatedCultures = dto.Translations
                .Where(t => t.CultureCode != SeramikStore.Services.HomeBannerService.DefaultCultureCode && !string.IsNullOrWhiteSpace(t.Title))
                .Select(t => t.CultureCode)
                .OrderBy(c => c)
                .ToList()
        };
    }

    /// <summary>Admin banner ekleme / düzenleme formu.</summary>
    public class HomeBannerEditViewModel
    {
        public int Id { get; set; }
        public string? LinkUrl { get; set; }
        public bool IsActive { get; set; } = true;
        public DateTime? StartDate { get; set; }
        public DateTime? EndDate { get; set; }

        /// <summary>Yeni seçilen masaüstü resmi (yeni kayıtta zorunlu).</summary>
        public IFormFile? Image { get; set; }

        /// <summary>Yeni seçilen mobil resmi (isteğe bağlı).</summary>
        public IFormFile? MobileImage { get; set; }

        public bool RemoveMobileImage { get; set; }

        /// <summary>Yeni seçilen video (isteğe bağlı).</summary>
        public IFormFile? Video { get; set; }

        public bool RemoveVideo { get; set; }

        /// <summary>Desteklenen her dil için bir satır; ilk satır Türkçe.</summary>
        public List<HomeBannerTranslationInput> Translations { get; set; } = new();

        // Sadece gösterim: kayıtlı resimler formdan değil, her zaman veritabanından okunur
        public string? CurrentImagePath { get; set; }
        public string? CurrentMobileImagePath { get; set; }
        public string? CurrentVideoPath { get; set; }
    }

    /// <summary>
    /// Formdaki bir dil sekmesi. Alanlar bilerek nullable: Türkçe dışındaki diller boş bırakılabilir
    /// (null olamayan string, MVC'de otomatik olarak zorunlu sayılır). Türkçe başlık kontrolü serviste.
    /// </summary>
    public class HomeBannerTranslationInput
    {
        public string? CultureCode { get; set; }
        public string? Title { get; set; }
        public string? Description { get; set; }
        public string? ButtonText { get; set; }

        public static HomeBannerTranslationInput From(HomeBannerTranslationDto dto) => new()
        {
            CultureCode = dto.CultureCode,
            Title = dto.Title,
            Description = dto.Description,
            ButtonText = dto.ButtonText
        };

        public HomeBannerTranslationDto ToDto(string cultureCode) => new()
        {
            CultureCode = cultureCode,
            Title = Title ?? "",
            Description = Description,
            ButtonText = ButtonText
        };
    }
}
