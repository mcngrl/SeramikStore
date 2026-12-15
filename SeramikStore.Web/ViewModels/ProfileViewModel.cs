using System;
using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    public class ProfileViewModel
    {
        public ProfileInfoViewModel Profile { get; set; }
        public ChangePasswordViewModel Password { get; set; }

        // Google ile açılan hesapta şifre yoktur: "Şifre Değiştir" yerine "Şifre Belirle" gösterilir
        public bool HasPassword { get; set; } = true;
        public bool IsGoogleLinked { get; set; }
    }
}
