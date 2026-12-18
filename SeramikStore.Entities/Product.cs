using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;



namespace SeramikStore.Entities
{
    public class Product
    {
        public int Id { get; set; }                // Primary Key
        public string ProductCode { get; set; }     // Product code (nvarchar(50))
        public string ProductName { get; set; }     // Product name (nvarchar(50))
        public string ProductDesc { get; set; }     // Product description (nvarchar(max))
        public decimal UnitPrice { get; set; }          // Price (decimal(9, 2))
        public int CurrencyId { get; set; }        // Currency (nvarchar(10))
        public bool AvailableForSale { get; set; }  // Available for sale (bit)
        public int StockAmount { get; set; }
        public bool IsReproducible { get; set; }      // Stok bitse bile "Benim için Üret" ile satılabilir
        public int MaxMadeToOrderQty { get; set; } = 10; // Ürün başına en fazla üretim siparişi adedi
    }
}
