using SeramikStore.Entities;
using SeramikStore.Services.DTOs;

namespace SeramikStore.Services
{
    public enum AddToCartStatus
    {
        Added,
        AddedMadeToOrder,
        ProductNotFound,
        InvalidQuantity,
        NotEnoughStock,
        MadeToOrderNotAvailable,
        MadeToOrderLimitExceeded
    }

    public class AddToCartResult
    {
        public AddToCartStatus Status { get; init; }
        public int CartId { get; init; }

        /// <summary>Stok satırında stok; üretim satırında ürün başına üretim üst sınırı.</summary>
        public int Limit { get; init; }

        /// <summary>Bu üründen aynı türde sepette zaten olan adet.</summary>
        public int AlreadyInCart { get; init; }

        public bool IsSuccess => Status is AddToCartStatus.Added or AddToCartStatus.AddedMadeToOrder;
    }

    public partial interface ICartService
    {
        /// <summary>
        /// Ürünü sepete ekler. Stoktaki ürün stok kadar; stoğu bitmiş ve yeniden üretilebilir ürün
        /// "Benim için Üret" ile ürünün üretim üst sınırı kadar eklenebilir.
        /// </summary>
        AddToCartResult AddToCart(ProductDetailDto? product, int quantity, bool madeToOrder, int? userId, string? cartToken);
    }

    public partial class CartService
    {
        public AddToCartResult AddToCart(ProductDetailDto? product, int quantity, bool madeToOrder, int? userId, string? cartToken)
        {
            if (product == null || product.Id == 0 || !product.AvailableForSale)
                return new AddToCartResult { Status = AddToCartStatus.ProductNotFound };

            if (quantity < 1)
                return new AddToCartResult { Status = AddToCartStatus.InvalidQuantity };

            // Ürün bu arada stoğa girdiyse normal satış yapılır
            if (madeToOrder && product.StockAmount > 0)
                madeToOrder = false;

            if (madeToOrder && !product.CanMakeToOrder)
                return new AddToCartResult { Status = AddToCartStatus.MadeToOrderNotAvailable };

            var cartItems = userId.HasValue
                ? CartListByUserId(userId.Value).Items
                : !string.IsNullOrEmpty(cartToken)
                    ? CartListByCartToken(cartToken).Items
                    : new List<CartItemDto>();

            var alreadyInCart = cartItems
                .Where(x => x.ProductId == product.Id && x.IsMadeToOrder == madeToOrder)
                .Sum(x => x.Quantity);

            var limit = madeToOrder ? product.MaxMadeToOrderQty : product.StockAmount;

            if (alreadyInCart + quantity > limit)
            {
                return new AddToCartResult
                {
                    Status = madeToOrder ? AddToCartStatus.MadeToOrderLimitExceeded : AddToCartStatus.NotEnoughStock,
                    Limit = limit,
                    AlreadyInCart = alreadyInCart
                };
            }

            var cartId = SaveCart(new Cart
            {
                ProductId = product.Id,
                ProductName = product.ProductName,
                ProductCode = product.ProductCode,
                Quantity = quantity,
                UnitPrice = product.UnitPrice,
                cart_id_token = cartToken,
                UserId = userId,
                CurrencyCode = product.CurrencyCode,
                IsMadeToOrder = madeToOrder
            });

            return new AddToCartResult
            {
                Status = madeToOrder ? AddToCartStatus.AddedMadeToOrder : AddToCartStatus.Added,
                CartId = cartId,
                Limit = limit,
                AlreadyInCart = alreadyInCart
            };
        }
    }
}
