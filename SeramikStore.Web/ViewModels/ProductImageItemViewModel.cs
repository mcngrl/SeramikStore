namespace SeramikStore.Web.ViewModels
{
    public class ProductImageItemViewModel
    {
        public int Id { get; set; }
        public string ImagePath { get; set; } = "";
        public string? ThumbPath { get; set; }
        public bool IsMain { get; set; }
    }
}
