#nullable enable
using SeramikStore.Web.Infrastructure;

namespace SeramikStore.Web.ViewModels
{
    /// <summary>Ürün ve banner formlarındaki video alanı (Views/Shared/_VideoPicker).</summary>
    public class VideoPickerViewModel
    {
        public required VideoRules Rules { get; init; }

        /// <summary>Hangi videonun seçileceğini anlatan yardım metni (yerelleştirilmiş).</summary>
        public required string HelpText { get; init; }

        public string? CurrentVideoPath { get; init; }
        public string? CurrentPosterPath { get; init; }

        /// <summary>Kapak karesi videodan alınıp VideoPoster alanıyla gönderilsin mi.</summary>
        public bool CapturePoster { get; init; }
    }
}
