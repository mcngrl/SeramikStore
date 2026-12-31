-- =====================================================================
-- 20261231_ProductCodeAuto.sql
-- Ürün kodunu sistem verir: 'DC' + ürün numarası (örnek DC3045).
--  - Mevcut tüm ürünlerin kodu bu biçime çevrilir; açık sepetlerdeki kod da güncellenir.
--    Siparişlerdeki (OrderDetail) kodlar o günün kaydı olduğu için değiştirilmez.
--  - ProductCode benzersiz olur (UX_Product_ProductCode).
--  - sp_Product_Insert kodu kendisi verir, sp_Product_Update kodu değiştirmez.
--    @ProductCode parametresi eski kod çalışsın diye kalır ama yok sayılır.
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20261231_ProductCodeAuto.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF @ScriptName LIKE N'YYYYMMDD%'
    THROW 50001, N'Şablon doğrudan çalıştırılamaz: @ScriptName değerini dosya adıyla değiştirin.', 1;
IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

-- sp_Product_Insert / sp_Product_Update bu betikteki sürümden devam eder
IF NOT EXISTS (SELECT 1 FROM dbo.SchemaMigration WHERE ScriptName = N'20261218_MadeToOrder.sql')
    THROW 50003, N'Önce 20261218_MadeToOrder.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ============================ DEĞİŞİKLİKLER ==========================

-- 1) Mevcut ürünlerin kodu: DC + Id
--    Elle girilmiş bir kod tesadüfen başka ürünün yeni koduna eşitse (örn. 'DC3045')
--    tek UPDATE yine doğru sonuç verir; benzersizlik indeksi henüz yok.
UPDATE dbo.Product
SET ProductCode = N'DC' + CAST(Id AS NVARCHAR(20))
WHERE ProductCode <> N'DC' + CAST(Id AS NVARCHAR(20));

-- Açık sepetlerde de yeni kod görünsün
UPDATE c
SET c.ProductCode = p.ProductCode
FROM dbo.Cart c
INNER JOIN dbo.Product p ON p.Id = c.ProductId
WHERE c.ProductCode <> p.ProductCode;
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- 2) Benzersizlik
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE object_id = OBJECT_ID('dbo.Product') AND name = 'UX_Product_ProductCode')
    CREATE UNIQUE NONCLUSTERED INDEX UX_Product_ProductCode ON dbo.Product (ProductCode);
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- 3) Ürün ekleme: kodu sistem verir (@ProductCode yok sayılır)
CREATE OR ALTER PROCEDURE [dbo].[sp_Product_Insert]
(
    @ProductCode NVARCHAR(50) = NULL,   -- kullanılmaz; eski kod gönderebilsin diye duruyor
    @ProductName NVARCHAR(255),
    @ProductDesc NVARCHAR(MAX),
    @UnitPrice DECIMAL(9,2),
    @CurrencyId INT,
    @StockAmount INT,
    @AvailableForSale BIT,
    @IsReproducible BIT = NULL,
    @MaxMadeToOrderQty INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @DisplayOrderNo INT, @NewId INT;

    BEGIN TRAN;

    SELECT @DisplayOrderNo = ISNULL((SELECT MAX(DisplayOrderNo) FROM Product), 0) + 1;

    -- Id kayıttan sonra belli olur: önce benzersiz geçici kodla eklenir, hemen DC + Id yapılır
    INSERT INTO Product
    (
        ProductCode, ProductName, ProductDesc,
        UnitPrice, CurrencyId, AvailableForSale, StockAmount, DisplayOrderNo,
        IsReproducible, MaxMadeToOrderQty
    )
    VALUES
    (
        N'TMP' + CONVERT(NVARCHAR(36), NEWID()), @ProductName, @ProductDesc,
        @UnitPrice, @CurrencyId, @AvailableForSale, @StockAmount, @DisplayOrderNo,
        ISNULL(@IsReproducible, 0), ISNULL(@MaxMadeToOrderQty, 10)
    );

    SET @NewId = SCOPE_IDENTITY();

    UPDATE Product SET ProductCode = N'DC' + CAST(@NewId AS NVARCHAR(20)) WHERE Id = @NewId;

    COMMIT;

    SELECT @NewId;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- 4) Ürün güncelleme: kod değiştirilemez (@ProductCode yok sayılır)
CREATE OR ALTER PROCEDURE [dbo].[sp_Product_Update]
(
    @Id INT,
    @ProductCode NVARCHAR(50) = NULL,   -- kullanılmaz; eski kod gönderebilsin diye duruyor
    @ProductName NVARCHAR(255),
    @ProductDesc NVARCHAR(MAX),
    @UnitPrice DECIMAL(9,2),
    @CurrencyId INT,
    @StockAmount INT,
    @AvailableForSale BIT,
    @IsReproducible BIT = NULL,
    @MaxMadeToOrderQty INT = NULL
)
AS
BEGIN
    UPDATE Product
    SET
        ProductName       = @ProductName,
        ProductDesc       = @ProductDesc,
        UnitPrice         = @UnitPrice,
        CurrencyId        = @CurrencyId,
        AvailableForSale  = @AvailableForSale,
        StockAmount       = @StockAmount,
        IsReproducible    = ISNULL(@IsReproducible, IsReproducible),
        MaxMadeToOrderQty = ISNULL(@MaxMadeToOrderQty, MaxMadeToOrderQty)
    WHERE Id = @Id

    SELECT @@ROWCOUNT
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ========================== DEĞİŞİKLİKLER SONU =======================

-- Kayıt: buraya yalnızca her bölüm hatasız bittiyse gelinir
UPDATE s SET LastRunAt = GETDATE()
FROM dbo.SchemaMigration s INNER JOIN #Migration m ON m.ScriptName = s.ScriptName;
IF @@ROWCOUNT = 0
    INSERT INTO dbo.SchemaMigration (ScriptName) SELECT ScriptName FROM #Migration;
UPDATE #Migration SET IsDone = 1;
COMMIT;
GO

SET NOEXEC OFF;
SET XACT_ABORT OFF;
GO
IF @@TRANCOUNT > 0 ROLLBACK;
SELECT DB_NAME() AS Veritabani, ScriptName AS Betik,
       CASE WHEN IsDone = 1 THEN N'BAŞARILI: kaydedildi'
            ELSE N'HATA: hiçbir değişiklik yapılmadı, Messages sekmesine bakın' END AS Sonuc
FROM #Migration;
GO
