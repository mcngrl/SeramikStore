using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels.Account
{
    /// <summary>
    /// Google'dan ilk kez gelen kullanıcı: ad/soyad onayı + sözleşmeler.
    /// E-posta ve GoogleId formdan değil, sunucu tarafındaki Session'dan okunur.
    /// </summary>
    public class GoogleRegisterViewModel
    {
        [Required(ErrorMessage = "{0} alanı zorunludur.")]
        [StringLength(50)]
        [Display(Name = "Ad")]
        public string FirstName { get; set; } = "";

        [Required(ErrorMessage = "{0} alanı zorunludur.")]
        [StringLength(50)]
        [Display(Name = "Soyad")]
        public string LastName { get; set; } = "";

        // Google telefon vermez; ödeme (iyzico) alıcı telefonu istediği için burada alınır
        [Required(ErrorMessage = "{0} alanı zorunludur.")]
        [Display(Name = "Cep Telefonu")]
        [RegularExpression(
            @"^\(5\d{2}\)\s\d{3}\s\d{2}\s\d{2}$",
            ErrorMessage = "Telefon numarası (5XX) XXX XX XX formatında olmalıdır")]
        public string PhoneNumber { get; set; } = "";

        // Sadece gösterim
        public string? Email { get; set; }

        [Range(typeof(bool), "true", "true",
            ErrorMessage = "Üyelik sözleşmesini kabul etmelisiniz")]
        public bool AcceptMembershipAgreement { get; set; }

        [Range(typeof(bool), "true", "true",
            ErrorMessage = "KVKK aydınlatma metnini kabul etmelisiniz")]
        public bool AcceptKvkk { get; set; }

        // İsteğe bağlı: kampanya e-postası onayı
        public bool AcceptMarketing { get; set; }

        public bool AcceptSmsMarketing { get; set; }

        public string? ReturnUrl { get; set; }
    }

    /// <summary>Google dönüşünden sonra, kayıt tamamlanana kadar Session'da tutulur.</summary>
    public class PendingGoogleUser
    {
        public string GoogleId { get; set; } = "";
        public string Email { get; set; } = "";
        public string FirstName { get; set; } = "";
        public string LastName { get; set; } = "";
    }
}
