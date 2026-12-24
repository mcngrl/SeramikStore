using SeramikStore.Entities;
using SeramikStore.Services.DTOs;

namespace SeramikStore.Services
{
    public enum AddToCartStatus
    {
        Added,
        AddedMadeToOrder,
        AddedSplit,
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

        /// <summary>Bölünmüş eklemede stoktan eklenen adet.</summary>
        public int StockQuantity { get; init; }

        /// <summary>Bölünmüş eklemede üretime eklenen adet.</summary>
        public int MadeToOrderQuantity { get; init; }

        public bool IsSuccess => Status is AddToCartStatus.Added or AddToCartStatus.AddedMadeToOrder or AddToCartStatus.AddedSplit;
    }

    public partial interface ICartService
    {
        /// <summary>
        /// Ürünü sepete ekler. Stok satırı stok kadar; yeniden üretilebilir ürün "Benim için Üret" ile
        /// (stokta olsa da olmasa da) ürünün üretim üst sınırı kadar eklenebilir.
        /// </summary>
        AddToCartResult AddToCart(ProductDetailDto? product, int quantity, bool madeToOrder, int? userId, string? cartToken);

        /// <summary>
        /// İstenen adedin stokta kalan kısmını stoktan, geri kalanını üretim siparişi olarak ekler.
        /// İki kısımdan biri sınırı aşarsa hiçbir şey eklenmez.
        /// </summary>
        AddToCartResult AddToCartSplit(ProductDetailDto? product, int quantity, int? userId, string? cartToken);
    }

    public partial class CartService
    {
        public AddToCartResult AddToCart(ProductDetailDto? product, int quantity, bool madeToOrder, int? userId, string? cartToken)
        {
            if (product == null || product.Id == 0 || !product.AvailableForSale)
                return new AddToCartResult { Status = AddToCartStatus.ProductNotFound };

            if (quantity < 1)
                return new AddToCartResult { Status = AddToCartStatus.InvalidQuantity };

            if (madeToOrder && !product.CanMakeToOrder)
                return new AddToCartResult { Status = AddToCartStatus.MadeToOrderNotAvailable };

            var cartItems = GetCartItems(userId, cartToken);
            var alreadyInCart = QuantityInCart(cartItems, product.Id, madeToOrder);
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

            var cartId = SaveCart(BuildCartLine(product, quantity, madeToOrder, userId, cartToken));

            return new AddToCartResult
            {
                Status = madeToOrder ? AddToCartStatus.AddedMadeToOrder : AddToCartStatus.Added,
                CartId = cartId,
                Limit = limit,
                AlreadyInCart = alreadyInCart
            };
        }

        public AddToCartResult AddToCartSplit(ProductDetailDto? product, int quantity, int? userId, string? cartToken)
        {
            if (product == null || product.Id == 0 || !product.AvailableForSale)
                return new AddToCartResult { Status = AddToCartStatus.ProductNotFound };

            if (quantity < 1)
                return new AddToCartResult { Status = AddToCartStatus.InvalidQuantity };

            var cartItems = GetCartItems(userId, cartToken);
            var stockInCart = QuantityInCart(cartItems, product.Id, madeToOrder: false);
            var stockLeft = Math.Max(0, product.StockAmount - stockInCart);

            var stockQty = Math.Min(stockLeft, quantity);
            var mtoQty = quantity - stockQty;

            // Hepsi stoktan karşılanabiliyorsa normal ekleme
            if (mtoQty == 0)
                return AddToCart(product, quantity, madeToOrder: false, userId, cartToken);

            if (!product.CanMakeToOrder)
                return new AddToCartResult { Status = AddToCartStatus.NotEnoughStock, Limit = product.StockAmount, AlreadyInCart = stockInCart };

            var mtoInCart = QuantityInCart(cartItems, product.Id, madeToOrder: true);
            if (mtoInCart + mtoQty > product.MaxMadeToOrderQty)
            {
                return new AddToCartResult
                {
                    Status = AddToCartStatus.MadeToOrderLimitExceeded,
                    Limit = product.MaxMadeToOrderQty,
                    AlreadyInCart = mtoInCart,
                    MadeToOrderQuantity = mtoQty
                };
            }

            var cartId = 0;
            if (stockQty > 0)
                cartId = SaveCart(BuildCartLine(product, stockQty, madeToOrder: false, userId, cartToken));
            cartId = SaveCart(BuildCartLine(product, mtoQty, madeToOrder: true, userId, cartToken));

            return new AddToCartResult
            {
                Status = AddToCartStatus.AddedSplit,
                CartId = cartId,
                StockQuantity = stockQty,
                MadeToOrderQuantity = mtoQty
            };
        }

        private List<CartItemDto> GetCartItems(int? userId, string? cartToken) =>
            userId.HasValue
                ? CartListByUserId(userId.Value).Items
                : !string.IsNullOrEmpty(cartToken)
                    ? CartListByCartToken(cartToken).Items
                    : new List<CartItemDto>();

        private static int QuantityInCart(IEnumerable<CartItemDto> items, int productId, bool madeToOrder) =>
            items.Where(x => x.ProductId == productId && x.IsMadeToOrder == madeToOrder).Sum(x => x.Quantity);

        private static Cart BuildCartLine(ProductDetailDto product, int quantity, bool madeToOrder, int? userId, string? cartToken) =>
            new Cart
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
            };
    }
}
