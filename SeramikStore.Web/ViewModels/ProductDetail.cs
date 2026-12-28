using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    public class ProductDetail
    {
        public int Id { get; set; }                // Primary Key
        public string ProductCode { get; set; }     // Product code (nvarchar(50))
        public string ProductName { get; set; }     // Product name (nvarchar(50))
        public string ProductDesc { get; set; }     // Product description (nvarchar(max))
        public decimal UnitPrice { get; set; }          // Price (decimal(18, 0))
        public string CurrencyCode { get; set; }        
        public string CurrencySymbol { get; set; }       
  
        [Required(ErrorMessage = "Adet zorunludur")]
        [Range(1, 1000, ErrorMessage = "Adet en az 1 olmalıdır")]
        public int Quantity { get; set; } = 1;
        public int StockAmount { get; set; }
        public bool AvailableForSale { get; set; }  // Available for sale (bit)

        // "Benim için Üret": ürün yeniden üretilebilirse (stokta olsa da olmasa da)
        public bool MadeToOrder { get; set; }

        // Stoktakini al, kalanını üret
        public bool SplitOrder { get; set; }
        public bool CanMakeToOrder { get; set; }
        public int MaxMadeToOrderQty { get; set; }

        // Kargoya verilme süreleri (iş günü)
        public int InStockShipDays { get; set; }
        public int MadeToOrderShipDays { get; set; }

        public List<string> ImagePaths { get; set; }
        public List<string> ThumbPaths { get; set; }

        public string? VideoPath { get; set; }
        public string? VideoPosterPath { get; set; }
    }
}
