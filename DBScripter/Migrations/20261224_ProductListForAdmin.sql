-- =============================================================================
-- 20261224_ProductListForAdmin.sql
-- Admin ürün listesi filtreleri için sp_Product_List'e IsReproducible eklenir.
-- 20261218_MadeToOrder.sql'den sonra çalıştırılmalıdır.
-- Tekrar çalıştırılabilir (CREATE OR ALTER).
-- =============================================================================
SET NOCOUNT ON;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Product_List]
AS
BEGIN
    SELECT
        t1.Id,
        t1.ProductCode,
        t1.ProductName,
        t1.ProductDesc,
        t1.UnitPrice,
        t1.CurrencyId,
        t1.AvailableForSale,
        t1.StockAmount,
        t1.IsReproducible,
        t2.Code AS CurrencyCode,
        t2.Symbol AS CurrencySymbol,
        ISNULL(t3.ImagePath,'') MainImagePath,
        ISNULL(img.ImageCount, 0) AS ImageCount,
        t1.DisplayOrderNo
    FROM Product t1
    LEFT OUTER JOIN Currency t2 ON t1.CurrencyId = t2.Id
    LEFT OUTER JOIN ProductImage t3 ON t1.Id = t3.ProductId AND t3.IsMain = 1
    LEFT OUTER JOIN (
        SELECT ProductId, COUNT(*) AS ImageCount
        FROM ProductImage
        GROUP BY ProductId
    ) img ON img.ProductId = t1.Id
    ORDER BY DisplayOrderNo ASC
END
GO
