using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SeramikStore.Services.DTOs
{
    public class ProductDetailDto
    {
        public int Id { get; set; }                // Primary Key
        public string ProductCode { get; set; }     // Product code (nvarchar(50))
        public string ProductName { get; set; }     // Product name (nvarchar(50))
        public string ProductDesc { get; set; }     // Product description (nvarchar(max))
        public decimal UnitPrice { get; set; }          // Price (decimal(18, 0))
        public int CurrencyId { get; set; }
        public int StockAmount { get; set; }
        public bool IsReproducible { get; set; }
        public int MaxMadeToOrderQty { get; set; }

        // Stok yok ama yeniden üretilebilir: "Benim için Üret" ile sipariş verilebilir
        // Made-to-order is offered whenever the product is reproducible, even while it is in stock
        public bool CanMakeToOrder => IsReproducible && MaxMadeToOrderQty > 0;
        public bool AvailableForSale { get; set; }  // Available for sale (bit)
        public int DisplayOrderNo { get; set; }
        public string CurrencyCode { get; set; }
        public string CurrencySymbol { get; set; }

        public List<int> SelectedCategoryIds { get; set; } = new List<int>();

    }
}
