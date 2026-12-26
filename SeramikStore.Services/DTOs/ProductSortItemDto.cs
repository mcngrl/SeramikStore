namespace SeramikStore.Services.DTOs
{
    /// <summary>Admin sıralama ekranındaki tek ürün kartı.</summary>
    public class ProductSortItemDto
    {
        public int Id { get; set; }
        public string ProductCode { get; set; } = "";
        public string ProductName { get; set; } = "";
        public bool AvailableForSale { get; set; }
        public string MainImagePath { get; set; } = "";

        public string? MainImageThumbPath
        {
            get
            {
                if (string.IsNullOrEmpty(MainImagePath))
                    return null;

                var extension = Path.GetExtension(MainImagePath);
                return $"{MainImagePath[..^extension.Length]}_thumb{extension}";
            }
        }

        /// <summary>Site listesi yalnızca satışta ve ana resmi olan ürünleri gösterir.</summary>
        public bool IsVisibleOnSite => AvailableForSale && !string.IsNullOrEmpty(MainImagePath);
    }
}
