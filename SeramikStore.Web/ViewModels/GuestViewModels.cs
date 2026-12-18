using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels.Guest
{
    /// <summary>Üye olmadan devam: 1. adım, e-posta.</summary>
    public class GuestStartViewModel
    {
        [Required(ErrorMessage = "{0} alanı zorunludur.")]
        [EmailAddress(ErrorMessage = "{0} geçerli e-posta adresi değildir.")]
        [StringLength(100)]
        [Display(Name = "Email")]
        public string Email { get; set; } = "";

        public string? ReturnUrl { get; set; }

        // Bu e-postayla doğrulanmış üyelik varsa "giriş yapın" yönlendirmesi gösterilir
        public bool MemberExists { get; set; }
    }

    /// <summary>Üye olmadan devam: 2. adım, 6 haneli kod.</summary>
    public class GuestVerifyViewModel
    {
        [Required(ErrorMessage = "{0} alanı zorunludur.")]
        [RegularExpression(@"^\s*\d{6}\s*$", ErrorMessage = "Kod 6 haneli olmalıdır")]
        [Display(Name = "Doğrulama Kodu")]
        public string Code { get; set; } = "";

        public string? ReturnUrl { get; set; }

        // Sadece gösterim; doğrulanan e-posta Session'dan okunur
        public string? Email { get; set; }
    }
}
