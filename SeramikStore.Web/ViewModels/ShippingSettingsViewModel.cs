using SeramikStore.Contracts.Admin;
using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    /// <summary>Admin > Kargo Ayarları: kargo ücretleri ve kargoya verilme süreleri.</summary>
    public class ShippingSettingsViewModel
    {
        public List<ShippingSettingDto> CargoFees { get; set; } = new();
        public FulfillmentSettingDto Fulfillment { get; set; } = new();
    }

    public class FulfillmentSettingsInput
    {
        [Range(1, 365)]
        [Display(Name = "Stoktaki ürünler (iş günü)")]
        public int InStockShipDays { get; set; }

        [Range(1, 365)]
        [Display(Name = "Benim için Üret siparişleri (iş günü)")]
        public int MadeToOrderShipDays { get; set; }
    }
}
