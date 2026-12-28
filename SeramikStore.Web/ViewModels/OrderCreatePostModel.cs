using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    public class OrderCreatePostModel
    {
        [Required]
        public int? AddressId { get; set; }

        [Required]
        [RegularExpression(PaymentMethods.Pattern)]
        public string? PaymentMethod { get; set; }

        /// <summary>Müşterinin özet ekranında gördüğü genel toplam. Yalnızca karşılaştırılır, tutar olarak kullanılmaz.</summary>
        public string? DisplayedTotal { get; set; }

        public static string FormatTotal(decimal total) =>
            total.ToString("0.00", System.Globalization.CultureInfo.InvariantCulture);
    }
}
