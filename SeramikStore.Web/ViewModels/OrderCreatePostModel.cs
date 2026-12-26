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
    }
}
