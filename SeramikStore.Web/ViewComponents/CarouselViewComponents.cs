using Microsoft.AspNetCore.Mvc;
using SeramikStore.Services;
using System.Globalization;

namespace SeramikStore.Web.ViewComponents
{
    /// <summary>Ana sayfa banner'ları: admin panelinden yönetilir (HomeBannerController).</summary>
    public class CarouselViewComponent : ViewComponent
    {
        private readonly IHomeBannerService _homeBannerService;

        public CarouselViewComponent(IHomeBannerService homeBannerService)
        {
            _homeBannerService = homeBannerService;
        }

        public IViewComponentResult Invoke()
        {
            var slides = _homeBannerService.GetSlides(CultureInfo.CurrentUICulture.TwoLetterISOLanguageName);
            return View(slides);
        }
    }
}
