using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using SeramikStore.Contracts.HomeBanner;
using SeramikStore.Services;
using SeramikStore.Web.Filters;
using SeramikStore.Web.Infrastructure;
using SeramikStore.Web.ViewModels;

namespace SeramikStore.Web.Controllers
{
    /// <summary>Ana sayfa banner'larının (carousel) yönetimi.</summary>
    [RoleAuthorize("Admin")]
    public class HomeBannerController : Controller
    {
        private readonly IHomeBannerService _homeBannerService;
        private readonly IBannerImageProcessor _imageProcessor;
        private readonly IVideoFileStore _videoStore;
        private readonly IAppLogService _appLogService;
        private readonly List<string> _cultureCodes;

        public HomeBannerController(
            IHomeBannerService homeBannerService,
            IBannerImageProcessor imageProcessor,
            IVideoFileStore videoStore,
            IAppLogService appLogService,
            IOptions<RequestLocalizationOptions> localizationOptions)
        {
            _homeBannerService = homeBannerService;
            _imageProcessor = imageProcessor;
            _videoStore = videoStore;
            _appLogService = appLogService;

            // Sitenin desteklediği diller (Program.cs); Türkçe her zaman ilk sırada
            _cultureCodes = (localizationOptions.Value.SupportedUICultures ?? new List<System.Globalization.CultureInfo>())
                .Select(c => c.TwoLetterISOLanguageName)
                .Prepend(HomeBannerService.DefaultCultureCode)
                .Distinct()
                .ToList();
        }

        private int CurrentUserId => HttpContext.Session.GetInt32("session_UserId") ?? 0;

        [HttpGet]
        public IActionResult Index()
        {
            var now = DateTime.Now;
            return View(_homeBannerService.GetAll()
                .Select(b => HomeBannerListItemViewModel.From(b, now))
                .ToList());
        }

        [HttpGet]
        public IActionResult Create()
        {
            return View("Edit", BuildViewModel(null));
        }

        [HttpGet]
        public IActionResult Edit(int id)
        {
            var banner = _homeBannerService.GetById(id);
            if (banner == null)
            {
                TempData["Error"] = "Banner bulunamadı.";
                return RedirectToAction(nameof(Index));
            }

            return View(BuildViewModel(banner));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        [RequestSizeLimit(BannerImageProcessor.MaxRequestBytes)]
        [RequestFormLimits(MultipartBodyLengthLimit = BannerImageProcessor.MaxRequestBytes)]
        public async Task<IActionResult> Save(HomeBannerEditViewModel vm)
        {
            HomeBannerDto? existing = null;
            if (vm.Id != 0)
            {
                existing = _homeBannerService.GetById(vm.Id);
                if (existing == null)
                {
                    TempData["Error"] = "Banner bulunamadı.";
                    return RedirectToAction(nameof(Index));
                }
            }

            // Formda sadece bilinen diller dikkate alınır
            var translations = _cultureCodes
                .Select(code => (vm.Translations.FirstOrDefault(t => t.CultureCode == code) ?? new HomeBannerTranslationInput())
                    .ToDto(code))
                .ToList();

            var hasNewImage = vm.Image != null && vm.Image.Length > 0;
            var hasNewMobileImage = vm.MobileImage != null && vm.MobileImage.Length > 0;

            string? error = null;
            if (!ModelState.IsValid)
                error = string.Join(" ", ModelState.Values
                    .SelectMany(v => v.Errors)
                    .Select(e => string.IsNullOrEmpty(e.ErrorMessage) ? "Formda geçersiz bir değer var." : e.ErrorMessage)
                    .Distinct());
            else if (hasNewImage && !_imageProcessor.IsAcceptable(vm.Image))
                error = "Masaüstü resmi okunamadı ya da 20 MB'tan büyük.";
            else if (hasNewMobileImage && !_imageProcessor.IsAcceptable(vm.MobileImage))
                error = "Mobil resmi okunamadı ya da 20 MB'tan büyük.";
            else if (vm.Video != null)
                error = _videoStore.Validate(vm.Video, VideoRules.Banner);

            var dto = new HomeBannerSaveDto
            {
                Id = vm.Id,
                // Yeni resim henüz kaydedilmedi: doğrulama için yer tutucu
                ImagePath = hasNewImage ? "pending" : existing?.ImagePath ?? "",
                MobileImagePath = hasNewMobileImage ? "pending" : vm.RemoveMobileImage ? null : existing?.MobileImagePath,
                VideoPath = vm.Video != null ? "pending" : vm.RemoveVideo ? null : existing?.VideoPath,
                LinkUrl = vm.LinkUrl?.Trim(),
                IsActive = vm.IsActive,
                StartDate = vm.StartDate,
                EndDate = vm.EndDate,
                Translations = translations
            };

            error ??= _homeBannerService.Validate(dto);
            if (error != null)
                return ShowFormError(vm, existing, translations, error);

            // Dosyaları kaydet; kayıt başarısız olursa yeni dosyalar silinir
            var savedFiles = new List<string>();
            string? savedVideo = null;
            int id;
            try
            {
                if (hasNewImage)
                {
                    dto.ImagePath = _imageProcessor.Save(vm.Image!, BannerImageKind.Desktop);
                    savedFiles.Add(dto.ImagePath);
                }
                if (hasNewMobileImage)
                {
                    dto.MobileImagePath = _imageProcessor.Save(vm.MobileImage!, BannerImageKind.Mobile);
                    savedFiles.Add(dto.MobileImagePath);
                }
                if (vm.Video != null)
                    dto.VideoPath = savedVideo = _videoStore.Save(vm.Video, VideoRules.Banner);

                id = _homeBannerService.Save(dto, CurrentUserId);
            }
            catch (Exception ex)
            {
                foreach (var file in savedFiles)
                    _imageProcessor.Delete(file);
                _videoStore.Delete(savedVideo, VideoRules.Banner);

                await _appLogService.ErrorAsync("HomeBanner", "Save", "Banner kaydedilemedi", ex);
                return ShowFormError(vm, existing, translations, "Banner kaydedilemedi. Seçtiğiniz dosya bozuk olabilir; başka bir dosya deneyin.");
            }

            // Yerine yenisi konan ya da kaldırılan eski dosyalar
            if (existing != null)
            {
                if (existing.ImagePath != dto.ImagePath)
                    _imageProcessor.Delete(existing.ImagePath);
                if (existing.MobileImagePath != null && existing.MobileImagePath != dto.MobileImagePath)
                    _imageProcessor.Delete(existing.MobileImagePath);
                if (existing.VideoPath != dto.VideoPath)
                    _videoStore.Delete(existing.VideoPath, VideoRules.Banner);
            }

            var title = translations[0].Title?.Trim();
            await _appLogService.InfoAsync("HomeBanner", "Save",
                existing == null ? $"Banner eklendi: #{id} {title}" : $"Banner güncellendi: #{id} {title}");

            TempData["Success"] = existing == null ? "Banner eklendi." : "Banner kaydedildi.";
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Delete(int id)
        {
            if (!ModelState.IsValid)
                return RedirectToAction(nameof(Index));

            var banner = _homeBannerService.GetById(id);
            if (banner == null)
            {
                TempData["Error"] = "Banner bulunamadı.";
                return RedirectToAction(nameof(Index));
            }

            _homeBannerService.Delete(id);
            _imageProcessor.Delete(banner.ImagePath);
            _imageProcessor.Delete(banner.MobileImagePath);
            _videoStore.Delete(banner.VideoPath, VideoRules.Banner);

            await _appLogService.InfoAsync("HomeBanner", "Delete",
                $"Banner silindi: #{id} {banner.GetTranslation(HomeBannerService.DefaultCultureCode)?.Title}");

            TempData["Success"] = "Banner silindi.";
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult ToggleActive(int id)
        {
            if (!ModelState.IsValid)
                return RedirectToAction(nameof(Index));

            var banner = _homeBannerService.GetById(id);
            if (banner != null)
            {
                _homeBannerService.SetActive(id, !banner.IsActive, CurrentUserId);
                TempData["Success"] = banner.IsActive ? "Banner pasif yapıldı." : "Banner aktif yapıldı.";
            }

            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult Move(int id, int direction)
        {
            if (ModelState.IsValid)
                _homeBannerService.Move(id, direction);
            return RedirectToAction(nameof(Index));
        }

        // ------------------------------------------------------------------

        private HomeBannerEditViewModel BuildViewModel(HomeBannerDto? banner)
        {
            return new HomeBannerEditViewModel
            {
                Id = banner?.Id ?? 0,
                LinkUrl = banner?.LinkUrl,
                IsActive = banner?.IsActive ?? true,
                StartDate = banner?.StartDate,
                EndDate = banner?.EndDate,
                CurrentImagePath = banner?.ImagePath,
                CurrentMobileImagePath = banner?.MobileImagePath,
                CurrentVideoPath = banner?.VideoPath,
                Translations = _cultureCodes
                    .Select(code => banner?.GetTranslation(code) is { } t
                        ? HomeBannerTranslationInput.From(t)
                        : new HomeBannerTranslationInput { CultureCode = code })
                    .ToList()
            };
        }

        private IActionResult ShowFormError(HomeBannerEditViewModel vm, HomeBannerDto? existing,
            List<HomeBannerTranslationDto> translations, string error)
        {
            vm.Translations = translations.Select(HomeBannerTranslationInput.From).ToList();
            vm.CurrentImagePath = existing?.ImagePath;
            vm.CurrentMobileImagePath = existing?.MobileImagePath;
            vm.CurrentVideoPath = existing?.VideoPath;

            ViewData["Error"] = (vm.Image != null || vm.MobileImage != null || vm.Video != null)
                ? error + " Seçtiğiniz dosyaları yeniden seçmeniz gerekir."
                : error;

            return View("Edit", vm);
        }
    }
}
