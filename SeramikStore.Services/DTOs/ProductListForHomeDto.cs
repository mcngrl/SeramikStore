using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SeramikStore.Services.DTOs
{
    public class ProductListForHomeDto
    {
        public int Id { get; set; }
        public string ProductCode { get; set; }
        public string ProductName { get; set; }
        public string ProductDesc { get; set; }
        public decimal UnitPrice { get; set; }
        public int CurrencyId { get; set; }
        public string CurrencyCode { get; set; }
        public string CurrencySymbol { get; set; }
        public bool AvailableForSale { get; set; }
        public int StockAmount { get; set; }
        public bool IsReproducible { get; set; }
        public int MaxMadeToOrderQty { get; set; }

        // Stok yok ama yeniden üretilebilir: "Benim için Üret" ile sipariş verilebilir
        // Made-to-order is offered whenever the product is reproducible, even while it is in stock
        public bool CanMakeToOrder => IsReproducible && MaxMadeToOrderQty > 0;
        public string MainImagePath { get; set; }

        public string MainImageThumbPath
        {
            get
            {
                if (string.IsNullOrEmpty(MainImagePath))
                    return null;

                var extension = Path.GetExtension(MainImagePath);
                var withoutExt = MainImagePath.Replace(extension, "");

                return $"{withoutExt}_thumb{extension}";
            }
        }

        public string MainImageMediumPath
        {
            get
            {
                if (string.IsNullOrEmpty(MainImagePath))
                    return null;

                var extension = Path.GetExtension(MainImagePath);
                var withoutExt = MainImagePath.Replace(extension, "");

                return $"{withoutExt}_medium{extension}";
            }
        }


    }
}
