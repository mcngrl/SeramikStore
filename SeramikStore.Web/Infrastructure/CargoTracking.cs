namespace SeramikStore.Web.Infrastructure
{
    public static class CargoTracking
    {
        public const string DefaultCompany = "Yurtiçi Kargo";

        /// <summary>Kargo firmasının takip sayfası; bilinmeyen firmada null.</summary>
        public static string? Url(string? company, string? trackingNo)
        {
            if (string.IsNullOrWhiteSpace(trackingNo)
                || company?.Contains("Yurtiçi", StringComparison.OrdinalIgnoreCase) != true)
                return null;

            return "https://www.yurticikargo.com/tr/online-servisler/gonderi-sorgula?code="
                + Uri.EscapeDataString(trackingNo);
        }
    }
}
