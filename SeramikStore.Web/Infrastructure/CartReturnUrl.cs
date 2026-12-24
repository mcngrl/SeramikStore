#nullable enable
using Microsoft.AspNetCore.Http;

namespace SeramikStore.Web.Infrastructure
{
    /// <summary>
    /// Remembers the shopping page the customer came to the cart from,
    /// so the "Continue shopping" button can take them back there.
    /// </summary>
    public static class CartReturnUrl
    {
        private const string SessionKey = "cart_return_url";
        private const string JustAddedKey = "cart_return_just_added";

        // Pages that are part of the cart/checkout/account flow are not "shopping" pages
        private static readonly string[] ExcludedPrefixes =
        {
            "/cart", "/account", "/guest", "/payment", "/quote", "/order", "/useraddress"
        };

        /// <summary>Saves the referring page if it is a local shopping page.</summary>
        /// <param name="productId">When given, the product card is used as the scroll target on list pages.</param>
        public static void RememberReferer(HttpContext context, int? productId = null)
        {
            var url = GetLocalReferer(context);
            if (url == null)
                return;

            if (productId.HasValue && !url.Contains("/Details", StringComparison.OrdinalIgnoreCase))
                url += "#p-" + productId.Value;

            context.Session.SetString(SessionKey, url);
            if (productId.HasValue)
                context.Session.SetString(JustAddedKey, "1");
        }

        /// <summary>
        /// For the cart page itself. Right after an add-to-cart redirect the referer is the same page
        /// without the product anchor, so the value saved while adding is kept.
        /// </summary>
        public static void RememberRefererForCartPage(HttpContext context)
        {
            if (context.Session.GetString(JustAddedKey) != null)
            {
                context.Session.Remove(JustAddedKey);
                return;
            }
            RememberReferer(context);
        }

        public static string Get(HttpContext context)
            => context.Session.GetString(SessionKey) ?? "/";

        private static string? GetLocalReferer(HttpContext context)
        {
            var referer = context.Request.Headers.Referer.ToString();
            if (string.IsNullOrEmpty(referer) || !Uri.TryCreate(referer, UriKind.Absolute, out var uri))
                return null;

            // Only our own site: never redirect to an external address
            if (!string.Equals(uri.Authority, context.Request.Host.Value, StringComparison.OrdinalIgnoreCase))
                return null;

            var path = uri.AbsolutePath;
            if (ExcludedPrefixes.Any(p => path.StartsWith(p, StringComparison.OrdinalIgnoreCase)))
                return null;

            return path + uri.Query;
        }
    }
}
