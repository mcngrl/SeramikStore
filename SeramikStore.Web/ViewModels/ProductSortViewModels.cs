using Microsoft.AspNetCore.Mvc.Rendering;
using SeramikStore.Services.DTOs;
using System.ComponentModel.DataAnnotations;

namespace SeramikStore.Web.ViewModels
{
    public class ProductSortViewModel
    {
        /// <summary>0 = Tüm Ürünler</summary>
        public int CategoryId { get; set; }
        public List<SelectListItem> Categories { get; set; } = new();
        public List<ProductSortItemDto> Products { get; set; } = new();
    }

    public class ProductSortSaveViewModel
    {
        [Range(0, int.MaxValue)]
        public int CategoryId { get; set; }

        /// <summary>İstenen sırada ürün Id'leri</summary>
        [Required, MinLength(1)]
        public List<int> ProductIds { get; set; } = new();
    }
}
