#nullable enable

namespace SeramikStore.Entities
{
    /// <summary>Ürünün videosu; ürün başına en fazla bir tane.</summary>
    public class ProductVideo
    {
        public int ProductId { get; set; }
        public string VideoPath { get; set; } = "";

        /// <summary>Videodan alınan kapak karesi; alınamadıysa null (ana resim kullanılır).</summary>
        public string? PosterPath { get; set; }
    }
}
