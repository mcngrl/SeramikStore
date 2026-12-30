using Microsoft.AspNetCore.Mvc;
using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    public class AddressSelectViewModel
    {
        public string PaymentMethod { get; set; } = "CreditCard"; // "CreditCard" | "Transfer"
        public List<UserAddressViewModel> Addresses { get; set; }

        [Required(ErrorMessage = "Lütfen bir adres seçiniz")]
        public int? SelectedAddressId { get; set; }

        [Range(typeof(bool), "true", "true",
            ErrorMessage = "Devam edebilmek için sözleşmeyi onaylamalısınız")]
        public bool TermsAccepted { get; set; }

        public decimal TotalAmount { get; set; }
        public decimal CargoAmount { get; set; }
        public decimal ShippingDiscount { get; set; }   // kargo ücretsiz kuponla silinen kargo
        public decimal DiscountAmount { get; set; }   // kupon indirimi; GrandTotal'dan düşülmüş
        public decimal GrandTotal { get; set; }
        public string CurrencyCode { get; set; }

    }
}
