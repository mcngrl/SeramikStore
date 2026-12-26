-- =====================================================================
-- 20261226_ProductCategoryDisplayOrder.sql
-- Kategori bazında ürün sırası
--
-- * ProductCategory.DisplayOrderNo : ürünün O KATEGORİDEKİ sırası
-- * Product.DisplayOrderNo         : "Tüm Ürünler" ve ana sayfadaki sıra (değişmedi)
-- * İlk çalıştırmada her kategori bugünkü görünen sırasıyla 1, 2, 3 ... numaralanır
-- * sp_Product_SaveCategories artık değişmeyen kategorilerdeki sırayı korur
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- 20261218_MadeToOrder.sql'den sonra çalıştırılmalıdır.
-- =====================================================================

SET NOCOUNT ON;
GO

-- ---------------------------------------------------------------------
-- 1) Kolon
-- ---------------------------------------------------------------------
IF COL_LENGTH('dbo.ProductCategory', 'DisplayOrderNo') IS NULL
BEGIN
    ALTER TABLE dbo.ProductCategory ADD DisplayOrderNo INT NOT NULL
        CONSTRAINT DF_ProductCategory_DisplayOrderNo DEFAULT (0);

    EXEC('
        ;WITH x AS (
            SELECT pc.DisplayOrderNo,
                   ROW_NUMBER() OVER (PARTITION BY pc.CategoryId ORDER BY p.DisplayOrderNo, p.Id) AS rn
            FROM dbo.ProductCategory pc
            INNER JOIN dbo.Product p ON p.Id = pc.ProductId
        )
        UPDATE x SET DisplayOrderNo = rn;
    ');
END
GO

-- ---------------------------------------------------------------------
-- 2) Site listesi: kategori seçiliyse kategorinin kendi sırası
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE [dbo].[sp_Product_ListForHomePage]
    @CategoryId int = 0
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
        t1.MaxMadeToOrderQty,
        t2.Code AS CurrencyCode,
        t2.Symbol AS CurrencySymbol,
        t3.ImagePath MainImagePath
    FROM Product t1
    LEFT OUTER JOIN Currency t2 ON t1.CurrencyId = t2.Id
    LEFT OUTER JOIN ProductImage t3 ON t1.Id = t3.ProductId AND t3.IsMain = 1
    OUTER APPLY (
        SELECT MIN(pc.DisplayOrderNo) AS DisplayOrderNo
        FROM ProductCategory pc
        WHERE pc.ProductId = t1.Id AND pc.CategoryId = @CategoryId
    ) c
    WHERE
        t1.AvailableForSale = 1
        AND t3.ImagePath IS NOT NULL
        AND (@CategoryId = 0 OR c.DisplayOrderNo IS NOT NULL)
    ORDER BY c.DisplayOrderNo, t1.DisplayOrderNo, t1.Id
END
GO

-- ---------------------------------------------------------------------
-- 3) Ürünün kategorileri: kalanların sırası korunur, yeniler sona eklenir
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE [dbo].[sp_Product_SaveCategories]
    @ProductId INT,
    @CategoryJson NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Hiç kategori seçilmezse kod 'null' gönderir
    SET @CategoryJson = ISNULL(NULLIF(@CategoryJson, N'null'), N'[]');

    DECLARE @Selected TABLE (CategoryId INT PRIMARY KEY);
    INSERT INTO @Selected (CategoryId)
    SELECT DISTINCT CAST(value AS INT) FROM OPENJSON(@CategoryJson);

    BEGIN TRAN;

    DELETE FROM ProductCategory
    WHERE ProductId = @ProductId
      AND CategoryId NOT IN (SELECT CategoryId FROM @Selected);

    INSERT INTO ProductCategory (ProductId, CategoryId, DisplayOrderNo)
    SELECT @ProductId, s.CategoryId,
           ISNULL((SELECT MAX(x.DisplayOrderNo) FROM ProductCategory x WHERE x.CategoryId = s.CategoryId), 0) + 1
    FROM @Selected s
    WHERE NOT EXISTS (
        SELECT 1 FROM ProductCategory pc
        WHERE pc.ProductId = @ProductId AND pc.CategoryId = s.CategoryId
    );

    COMMIT;
END
GO

-- ---------------------------------------------------------------------
-- 4) Sıralama ekranı: liste (@CategoryId = 0 -> tüm ürünler)
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE [dbo].[sp_Product_ListForSort]
    @CategoryId INT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.Id,
        p.ProductCode,
        p.ProductName,
        p.AvailableForSale,
        ISNULL(img.ImagePath, '') AS MainImagePath
    FROM Product p
    OUTER APPLY (
        SELECT TOP (1) i.ImagePath
        FROM ProductImage i
        WHERE i.ProductId = p.Id AND i.IsMain = 1
        ORDER BY i.Id
    ) img
    OUTER APPLY (
        SELECT MIN(pc.DisplayOrderNo) AS DisplayOrderNo
        FROM ProductCategory pc
        WHERE pc.ProductId = p.Id AND pc.CategoryId = @CategoryId
    ) c
    WHERE @CategoryId = 0 OR c.DisplayOrderNo IS NOT NULL
    ORDER BY c.DisplayOrderNo, p.DisplayOrderNo, p.Id
END
GO

-- ---------------------------------------------------------------------
-- 5) Sıralama ekranı: kaydet
--    @ProductIdsJson: istenen sırada ürün Id'leri, ör. [12,5,9]
--    Listede olmayanlar (ekran açıkken eklenen ürün gibi) sona, kendi sıralarıyla gelir
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE [dbo].[sp_Product_SaveSort]
    @CategoryId INT,
    @ProductIdsJson NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Sorted TABLE (ProductId INT PRIMARY KEY, Pos INT NOT NULL);
    INSERT INTO @Sorted (ProductId, Pos)
    SELECT CAST(value AS INT), MIN(CAST([key] AS INT))
    FROM OPENJSON(@ProductIdsJson)
    GROUP BY CAST(value AS INT);

    IF @CategoryId = 0
    BEGIN
        ;WITH x AS (
            SELECT p.DisplayOrderNo,
                   ROW_NUMBER() OVER (
                       ORDER BY CASE WHEN s.Pos IS NULL THEN 1 ELSE 0 END, s.Pos, p.DisplayOrderNo, p.Id) AS rn
            FROM Product p
            LEFT JOIN @Sorted s ON s.ProductId = p.Id
        )
        UPDATE x SET DisplayOrderNo = rn;
    END
    ELSE
    BEGIN
        ;WITH x AS (
            SELECT pc.DisplayOrderNo,
                   ROW_NUMBER() OVER (
                       ORDER BY CASE WHEN s.Pos IS NULL THEN 1 ELSE 0 END, s.Pos, pc.DisplayOrderNo, pc.Id) AS rn
            FROM ProductCategory pc
            LEFT JOIN @Sorted s ON s.ProductId = pc.ProductId
            WHERE pc.CategoryId = @CategoryId
        )
        UPDATE x SET DisplayOrderNo = rn;
    END
END
GO

PRINT '20261226_ProductCategoryDisplayOrder.sql tamamlandı.';
GO
