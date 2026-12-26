using Microsoft.AspNetCore.Mvc.ViewFeatures;
using SeramikStore.Contracts.Cart;
using SeramikStore.Services.DTOs;

namespace SeramikStore.Web.Infrastructure
{
    public static class StockErrorTempData
    {
        /// <summary>Stok hatasını _Layout'taki hata mesajının beklediği biçimde TempData'ya yazar.</summary>
        public static void SetStockError(this ITempDataDictionary tempData, StockCheckResult problem)
        {
            tempData["Error"] = problem.ErrorCode; // INSUFFICIENT_STOCK, MADE_TO_ORDER_LIMIT, MADE_TO_ORDER_UNAVAILABLE
            tempData["P1"] = problem.ProductName;
            tempData["P2"] = problem.CartQuantity;
            tempData["P3"] = problem.StockAmount;
        }
    }
}
