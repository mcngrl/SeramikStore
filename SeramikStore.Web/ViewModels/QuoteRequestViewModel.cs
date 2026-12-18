using Microsoft.AspNetCore.Mvc.ModelBinding.Validation;
using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    public class QuoteRequestViewModel
    {
        public int? ProductId { get; set; }

        [ValidateNever]
        public string? ProductName { get; set; }

        [ValidateNever]
        public string? ProductCode { get; set; }

        [ValidateNever]
        public string? ProductImage { get; set; }

        /// <summary>Ürünün "Benim için Üret" üst sınırı (bilgi amaçlı).</summary>
        public int MaxMadeToOrderQty { get; set; }

        [Required(ErrorMessage = "Adet zorunludur")]
        [Range(1, 100000, ErrorMessage = "Geçerli bir adet girin")]
        [Display(Name = "Adet")]
        public int Quantity { get; set; } = 1;

        [Required(ErrorMessage = "Ad soyad zorunludur")]
        [MaxLength(100)]
        [Display(Name = "Ad Soyad")]
        public string FullName { get; set; } = "";

        [Required(ErrorMessage = "E-posta zorunludur")]
        [EmailAddress(ErrorMessage = "Geçerli bir e-posta adresi girin")]
        [MaxLength(100)]
        [Display(Name = "E-posta")]
        public string Email { get; set; } = "";

        [MaxLength(30)]
        [RegularExpression(@"^[\d\s\(\)\+\-]{7,30}$", ErrorMessage = "Geçerli bir telefon numarası girin")]
        [Display(Name = "Telefon")]
        public string? Phone { get; set; }

        [MaxLength(1000)]
        [Display(Name = "Notunuz")]
        public string? Note { get; set; }

        /// <summary>Bot tuzağı: gerçek kullanıcı bu alanı görmez ve boş bırakır.</summary>
        public string? Website { get; set; }
    }
}
