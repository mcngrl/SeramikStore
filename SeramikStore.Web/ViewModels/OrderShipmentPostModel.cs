using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    /// <summary>Admin sipariş ekranındaki kargo bilgisi (kargoya verme ve düzeltme).</summary>
    public class OrderShipmentPostModel
    {
        [Required]
        public int? OrderId { get; set; }

        [Required, StringLength(50)]
        public string? CargoCompany { get; set; }

        [Required, StringLength(250)]
        public string? TrackingNo { get; set; }
    }
}
