using Microsoft.AspNetCore.Mvc.ModelBinding.Validation;
using Microsoft.AspNetCore.Mvc.Rendering;
using SeramikStore.Entities;
using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    public class ProductEditViewModel
    {
        public int Id { get; set; }    

        [Required(ErrorMessage = "Ürün kodu zorunludur")]
        [Display(Name = "Ürün Kodu")]
        [MaxLength(50)]
        public string ProductCode { get; set; }     // Product code (nvarchar(50))

        [Required(ErrorMessage = "Ürün tanımı zorunludur")]
        [Display(Name = "Ürün Tanımı")]
        [MaxLength(255)]
        public string ProductName { get; set; }     // Product name (nvarchar(50))

        [Display(Name = "Ürün Açıklama")]
        public string ProductDesc { get; set; }     // Product description (nvarchar(max))
        

        [Required(ErrorMessage = "Fiyat zorunludur")]
        [TurkishDecimal]
        [Display(Name = "Birim Fiyat")]
         public string UnitPrice { get; set; }

        [Display(Name = "Para Birimi")]
        public int CurrencyId { get; set; }        // Currency (nvarchar(10))

        [Display(Name = "Satış için hazır")]
        public bool AvailableForSale { get; set; }  // Available for sale (bit)

        [Display(Name = "Stok Miktarı")]
        [Range(0, 1000000, ErrorMessage = "Stok miktarı 0 veya daha büyük olmalıdır")]
        public int StockAmount { get; set; }  // Stock amount (int)

        [Display(Name = "Yeniden üretilebilir")]
        public bool IsReproducible { get; set; }

        [Display(Name = "Benim için Üret üst sınırı (adet)")]
        [Range(1, 1000, ErrorMessage = "1 ile 1000 arasında bir adet girin")]
        public int MaxMadeToOrderQty { get; set; } = 10;

        [ValidateNever]
        public List<SelectListItem> Currencies { get; set; }


        [ValidateNever]
        public List<SelectListItem> Categories { get; set; }

        [ValidateNever]
        public List<int> SelectedCategoryIds { get; set; } // 🔥 kritik

        // ---- Resimler (tek ekranda düzenleme) ----

        // Ekranda gösterilen mevcut resimler
        [ValidateNever]
        public List<ProductImageItemViewModel> ExistingImages { get; set; } = new();

        // Yeni yüklenecek resimler
        [ValidateNever]
        public List<IFormFile>? Images { get; set; }

        // Silinmek üzere işaretlenen mevcut resimler
        [ValidateNever]
        public List<int>? DeleteImageIds { get; set; }

        // Mevcut resimlerin ekrandaki sırası (Id listesi)
        [ValidateNever]
        public List<int>? ImageOrder { get; set; }

        // Ana resim: "e:{resimId}" mevcut, "n:{sıra}" yeni yüklenen
        [ValidateNever]
        public string? MainImageKey { get; set; }

        // ---- Video (ürün başına bir tane) ----

        [ValidateNever]
        public IFormFile? Video { get; set; }

        // Tarayıcının videodan aldığı kapak karesi; gelmezse ana resim gösterilir
        [ValidateNever]
        public IFormFile? VideoPoster { get; set; }

        public bool RemoveVideo { get; set; }

        // Sadece gösterim: kayıtlı video her zaman veritabanından okunur
        [ValidateNever]
        public string? CurrentVideoPath { get; set; }

        [ValidateNever]
        public string? CurrentVideoPosterPath { get; set; }



    }

}
