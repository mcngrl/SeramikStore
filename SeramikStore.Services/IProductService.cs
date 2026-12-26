using SeramikStore.Entities;
using SeramikStore.Services.DTOs;


    public interface IProductService
    {
        List<ProductListForHomeDto> ProductList(int CategoryId);

        List<ProductListForAdminDto> ProductListForAdmin();

        ProductDetailDto ProductGetById(int id);

        int InsertProduct(Product product);
        int UpdateProduct(Product product);
        int DeleteProduct(int id);

        /// <summary>Sıralama ekranı listesi. categoryId = 0: tüm ürünler.</summary>
        List<ProductSortItemDto> ProductListForSort(int categoryId);

        /// <summary>Ürünleri verilen sıraya koyar. categoryId = 0: "Tüm Ürünler" sırası.</summary>
        void SaveSort(int categoryId, List<int> productIds);

    void SaveProductCategories(int productId, List<int> categoryIds);
}

