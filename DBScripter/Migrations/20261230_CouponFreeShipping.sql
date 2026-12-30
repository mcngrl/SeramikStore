-- =====================================================================
-- 20261230_CouponFreeShipping.sql
-- Kupon partisine "kargo ücretsiz" seçeneği: kupon hem indirim yapar hem kargoyu sıfırlar.
-- İndirim oranı %0 ise kupon yalnızca kargoyu sıfırlar (%0 ve kargo ücretsiz değil: izin verilmez).
--  - CouponBatch.FreeShipping      : parti kargoyu ücretsiz yapar mı (mevcut partiler: hayır)
--  - OrderHeader.ShippingDiscount  : kuponla silinen kargo tutarı (0 = kargo kuponla silinmedi)
-- Kargo ücretsiz kupon, sepette geçerli ürün olmasa da kargoyu sıfırlar ve kullanılmış sayılır.
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın (eski kod da çalışmaya devam eder).
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20261230_CouponFreeShipping.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF @ScriptName LIKE N'YYYYMMDD%'
    THROW 50001, N'Şablon doğrudan çalıştırılamaz: @ScriptName değerini dosya adıyla değiştirin.', 1;
IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

-- sp_Order_Create bu betikteki sürümden devam ediyor (stok rezervasyonu)
IF NOT EXISTS (SELECT 1 FROM dbo.SchemaMigration WHERE ScriptName = N'20261230_OrderStockReservation.sql')
    THROW 50003, N'Önce 20261230_OrderStockReservation.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ============================ DEĞİŞİKLİKLER ==========================

IF COL_LENGTH('dbo.CouponBatch', 'FreeShipping') IS NULL
    ALTER TABLE dbo.CouponBatch ADD FreeShipping BIT NOT NULL
        CONSTRAINT DF_CouponBatch_FreeShipping DEFAULT (0);

-- Sipariş anında kuponla silinen kargo tutarı; kupon sonradan değişse de sipariş değişmez
IF COL_LENGTH('dbo.OrderHeader', 'ShippingDiscount') IS NULL
    ALTER TABLE dbo.OrderHeader ADD ShippingDiscount DECIMAL(9,2) NOT NULL
        CONSTRAINT DF_OrderHeader_ShippingDiscount DEFAULT (0);
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- İndirim oranı artık %0 olabilir, ama o zaman kupon kargoyu ücretsiz yapmalı (yoksa hiçbir işe yaramaz)
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE name = 'CK_CouponBatch_DiscountPercent' AND parent_object_id = OBJECT_ID('dbo.CouponBatch'))
    ALTER TABLE dbo.CouponBatch DROP CONSTRAINT CK_CouponBatch_DiscountPercent;

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = 'CK_CouponBatch_Benefit' AND parent_object_id = OBJECT_ID('dbo.CouponBatch'))
    ALTER TABLE dbo.CouponBatch ADD CONSTRAINT CK_CouponBatch_Benefit
        CHECK (DiscountPercent BETWEEN 0 AND 90 AND (DiscountPercent > 0 OR FreeShipping = 1));
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark (20261227_CouponUsage.sql sürümüne göre): FreeShipping kolonu eklendi (sona)
CREATE OR ALTER VIEW dbo.vCoupon
AS
SELECT
    c.Id, c.BatchId, c.Code, c.IsCancelled, c.OrderId, c.UsedByUserId, c.UsedAt,
    b.DiscountPercent, b.ValidUntil,
    l.LinkState,
    CASE WHEN l.LinkState = 'USED' THEN 'USED'
         WHEN c.IsCancelled = 1 THEN 'CANCELLED'
         WHEN b.ValidUntil < CAST(GETDATE() AS DATE) THEN 'EXPIRED'
         ELSE l.LinkState END AS State,
    b.FreeShipping
FROM dbo.Coupon c
INNER JOIN dbo.CouponBatch b ON b.Id = c.BatchId
OUTER APPLY (
    SELECT TOP 1 os.StatusCode
    FROM dbo.OrderStatus os
    WHERE os.OrderId = c.OrderId AND os.Iptal = 0
    ORDER BY os.IslemTarihi DESC
) s
CROSS APPLY (
    SELECT CASE
        WHEN c.OrderId IS NULL THEN 'FREE'
        WHEN ISNULL(s.StatusCode, 0) <> 80 THEN 'USED' -- 80 = İptal
        WHEN EXISTS (SELECT 1 FROM dbo.OrderStatus p WHERE p.OrderId = c.OrderId AND p.StatusCode = 30 AND p.Iptal = 0)
          OR EXISTS (SELECT 1 FROM dbo.OrderPayment p WHERE p.OrderId = c.OrderId AND p.Status = 'Success') THEN 'USED'
        WHEN EXISTS (SELECT 1 FROM dbo.OrderPayment p WHERE p.OrderId = c.OrderId AND p.Status = 'Initiated'
                       AND p.CreatedAt > DATEADD(MINUTE, -60, GETDATE())) THEN 'WAIT'
        ELSE 'FREE' END AS LinkState
) l;
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark (20261227_CouponUsage.sql sürümüne göre): FreeShipping de döner
-- Kod yoksa ilk sonuç boş döner
CREATE OR ALTER PROCEDURE dbo.sp_Coupon_CheckForCart
    @UserId INT,
    @Code CHAR(6)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Percent INT, @State VARCHAR(10), @ValidUntil DATE, @FreeShipping BIT;
    SELECT @Percent = DiscountPercent, @State = State, @ValidUntil = ValidUntil, @FreeShipping = FreeShipping
    FROM dbo.vCoupon
    WHERE Code = @Code;

    SELECT @State AS State, @Percent AS DiscountPercent, @ValidUntil AS ValidUntil, @FreeShipping AS FreeShipping
    WHERE @State IS NOT NULL;

    SELECT CartId, DiscountAmount
    FROM dbo.fn_CartCouponDiscount(@UserId, @Percent)
    WHERE @State = 'FREE';
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark (20261227_Coupon.sql sürümüne göre): @FreeShipping (verilmezse 0, eski kod için)
CREATE OR ALTER PROCEDURE dbo.sp_CouponBatch_Create
    @Name NVARCHAR(100),
    @DiscountPercent INT,
    @ValidUntil DATE,
    @UserId INT,
    @FreeShipping BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.CouponBatch (Name, DiscountPercent, ValidUntil, CreatedByUserId, FreeShipping)
    VALUES (@Name, @DiscountPercent, @ValidUntil, @UserId, @FreeShipping);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark (20261227_CouponUsage.sql sürümüne göre): FreeShipping de döner
-- @Id NULL ise bütün partiler
CREATE OR ALTER PROCEDURE dbo.sp_CouponBatch_List
    @Id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT b.Id, b.Name, b.DiscountPercent, b.FreeShipping, b.ValidUntil, b.CreatedAt,
           COUNT(c.Id) AS TotalCount,
           ISNULL(SUM(CASE WHEN c.LinkState <> 'FREE' THEN 1 ELSE 0 END), 0) AS UsedCount,
           ISNULL(SUM(CASE WHEN c.IsCancelled = 1 AND c.LinkState = 'FREE' THEN 1 ELSE 0 END), 0) AS CancelledCount
    FROM dbo.CouponBatch b
    LEFT JOIN dbo.vCoupon c ON c.BatchId = b.Id
    WHERE @Id IS NULL OR b.Id = @Id
    GROUP BY b.Id, b.Name, b.DiscountPercent, b.FreeShipping, b.ValidUntil, b.CreatedAt
    ORDER BY b.Id DESC;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark (20261230_OrderStockReservation.sql sürümüne göre): kupon kargoyu ücretsiz yapıyorsa
-- kargo tutarı ShippingDiscount'a taşınır, CargoAmount 0 yazılır. Bunu uygulama değil kupon belirler;
-- @CargoAmount kupondan ÖNCEKİ kargo tutarıdır. Kargo ücretsiz kupon, sepette geçerli ürün olmasa da kullanılır.
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_Create]
    @UserId INT,
    @AddressId INT,
    @CargoAmount DECIMAL(9,2),
    @PaymentMethod NVARCHAR(20) = NULL,
    @CouponCode CHAR(6) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        -- 0) Kupon: satır kilitlenir, aynı kupon aynı anda iki siparişe giremez
        DECLARE @CouponId INT, @DiscountPercent INT, @DiscountAmount DECIMAL(9,2) = 0;
        DECLARE @FreeShipping BIT = 0, @ShippingDiscount DECIMAL(9,2) = 0;
        IF @CouponCode IS NOT NULL
        BEGIN
            SELECT @CouponId = Id FROM dbo.Coupon WITH (UPDLOCK, HOLDLOCK) WHERE Code = @CouponCode;
            SELECT @DiscountPercent = DiscountPercent, @FreeShipping = FreeShipping
            FROM dbo.vCoupon WHERE Id = @CouponId AND State = 'FREE';

            IF @DiscountPercent IS NULL
               OR EXISTS (SELECT 1 FROM dbo.[User] WHERE Id = @UserId AND IsGuest = 1)
                THROW 51001, N'Kupon kullanılamıyor.', 1;

            IF @FreeShipping = 1
            BEGIN
                SET @ShippingDiscount = @CargoAmount;
                SET @CargoAmount = 0;
            END
        END

        DECLARE @CurrencyCode nvarchar(10)
        SELECT TOP 1 @CurrencyCode = t1.CurrencyCode
        FROM [Cart] t1
        WHERE t1.UserId = @UserId
          AND t1.Quantity > 0
        GROUP BY t1.CurrencyCode;

        DECLARE @InStockShipDays INT, @MadeToOrderShipDays INT;
        SELECT @InStockShipDays = InStockShipDays, @MadeToOrderShipDays = MadeToOrderShipDays
        FROM dbo.FulfillmentSetting
        WHERE Id = 1;

        DECLARE @OrderId INT;

        -- 1) OrderHeader
        INSERT INTO OrderHeader (UserId, AddressId, OrderDate, CargoAmount, CurrencyCode, PaymentMethod)
        VALUES (@UserId, @AddressId, GETDATE(), @CargoAmount, @CurrencyCode, @PaymentMethod);

        SET @OrderId = SCOPE_IDENTITY();

        -- 2) OrderDetail (Cart'tan snapshot)
        INSERT INTO OrderDetail
        (
            OrderId, ProductId, ProductCode, ProductName, ProductDesc,
            UnitPrice, Quantity, LineTotal, DisplayNo, IsMadeToOrder, ShipLeadDays, DiscountAmount
        )
        SELECT
            @OrderId,
            p.Id,
            p.ProductCode,
            p.ProductName,
            p.ProductDesc,
            p.UnitPrice,
            c.Quantity,
            p.UnitPrice * c.Quantity,
            ROW_NUMBER() OVER (ORDER BY c.Id),
            c.IsMadeToOrder,
            CASE WHEN c.IsMadeToOrder = 1 THEN @MadeToOrderShipDays ELSE @InStockShipDays END,
            ISNULL(d.DiscountAmount, 0)
        FROM Cart c
        INNER JOIN Product p ON c.ProductId = p.Id
        LEFT JOIN dbo.fn_CartCouponDiscount(@UserId, @DiscountPercent) d ON d.CartId = c.Id
        WHERE c.UserId = @UserId
          AND c.Quantity > 0;

        -- 2b) Stok: stoklu satırlar ürün başına toplanıp düşülür. UPDATE satırı kilitler; aynı anda gelen
        --     ikinci sipariş bekler ve kalan stoğu görür. Yetmeyen ürün varsa hepsi geri alınır.
        DECLARE @StockNeed TABLE (ProductId INT PRIMARY KEY, Quantity INT NOT NULL);
        DECLARE @StockLineCount INT;

        INSERT INTO @StockNeed (ProductId, Quantity)
        SELECT ProductId, SUM(Quantity)
        FROM OrderDetail
        WHERE OrderId = @OrderId
          AND ISNULL(IsMadeToOrder, 0) = 0
        GROUP BY ProductId;
        SET @StockLineCount = @@ROWCOUNT;

        UPDATE p
        SET StockAmount = p.StockAmount - n.Quantity
        FROM dbo.Product p
        INNER JOIN @StockNeed n ON n.ProductId = p.Id
        WHERE p.StockAmount >= n.Quantity;

        IF @@ROWCOUNT < @StockLineCount
            THROW 51002, N'Stok yetersiz.', 1;

        UPDATE OrderHeader SET StockReservedAt = GETDATE() WHERE Id = @OrderId;

        IF @CouponId IS NOT NULL
        BEGIN
            SELECT @DiscountAmount = ISNULL(SUM(DiscountAmount), 0) FROM OrderDetail WHERE OrderId = @OrderId;
            -- Kargo ücretsiz değilse kupon ancak indirim yaptığı sepette kullanılır
            IF @DiscountAmount = 0 AND @FreeShipping = 0
                THROW 51001, N'Kupon bu sepetteki ürünlerde geçerli değil.', 1;

            UPDATE OrderHeader
            SET DiscountAmount = @DiscountAmount, CouponCode = @CouponCode, DiscountPercent = @DiscountPercent,
                ShippingDiscount = @ShippingDiscount
            WHERE Id = @OrderId;

            UPDATE dbo.Coupon
            SET OrderId = @OrderId, UsedByUserId = @UserId, UsedAt = GETDATE()
            WHERE Id = @CouponId;
        END

        -- 3) Cart temizleme
        DELETE FROM Cart WHERE UserId = @UserId;

        INSERT INTO [dbo].[OrderStatus] ([OrderId], [StatusCode], [IslemTarihi], [IslemUserid], [Iptal])
        SELECT @OrderId, 10, GETDATE(), @UserId, 0

        INSERT INTO [dbo].[OrderStatus] ([OrderId], [StatusCode], [IslemTarihi], [IslemUserid], [Iptal])
        SELECT @OrderId, 20, DATEADD(SECOND, 1, GETDATE()), @UserId, 0

        INSERT INTO [dbo].[OrderAddress]
            ([OrderHeaderId], [UserId], [Ad], [Soyad], [Telefon], [Il], [Ilce], [Mahalle], [Adres], [Baslik], [IsDefault])
        SELECT @OrderId, t2.UserId, t2.Ad, t2.Soyad, t2.Telefon, t2.Il, t2.Ilce, t2.Mahalle, t2.Adres, t2.Baslik, t2.IsDefault
        FROM UserAddress t2
        WHERE t2.UserId = @UserId
          AND t2.Id = @AddressId

        COMMIT;

        -- 4) Output
        SELECT
            @OrderId AS OrderId,
            'Siparişiniz oluşturuldu. Ödeme bekleniyor.' AS Message;
    END TRY
    BEGIN CATCH
        ROLLBACK;
        THROW;
    END CATCH
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark (20261227_CouponUsage.sql sürümüne göre): ShippingDiscount (kuponla silinen kargo) de döner
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_GetDetailedInfoById]
    @OrderId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @LastStatuAciklama nvarchar(50)
    DECLARE @LastStatuCode int

    SELECT TOP 1
        @LastStatuAciklama = t2.Aciklama,
        @LastStatuCode = t2.Code
    FROM [OrderStatus] t1
    LEFT JOIN [Status] t2 ON t1.StatusCode = t2.Code
    WHERE t1.OrderId = @OrderId
      AND t1.Iptal = 0
    ORDER BY t1.IslemTarihi DESC;

    -- Header
    SELECT
        oh.Id,
        oh.OrderDate,
        @LastStatuCode AS OrderStatusCode,
        @LastStatuAciklama AS OrderStatus,
        oh.CargoAmount,
        oh.UserId,
        oh.CurrencyCode,
        CASE WHEN EXISTS (SELECT 1 FROM OrderPayment op WHERE op.OrderId = oh.Id AND op.Status = 'Success')
             THEN 'CreditCard' ELSE oh.PaymentMethod END AS PaymentMethod,
        (SELECT SUM(LineTotal) FROM OrderDetail WHERE OrderId = oh.Id) AS ProductTotal,
        (SELECT SUM(LineTotal) FROM OrderDetail WHERE OrderId = oh.Id) + oh.CargoAmount - oh.DiscountAmount AS GrandTotal,
        oh.DiscountAmount,
        oh.DiscountPercent,
        oh.CouponCode,
        oh.ShippingDiscount,
        oh.KargoSirketi,
        oh.KargoyaVerilmeTarihi,
        oh.KargoTakipNo,
        (SELECT TOP 1 IslemTarihi FROM [OrderStatus] t1
         WHERE t1.OrderId = @OrderId
           AND t1.Iptal = 0
           AND t1.StatusCode = 70 -- Teslim Edildi
         ORDER BY t1.IslemTarihi DESC) AS DeliveryDate
    FROM OrderHeader oh
    WHERE oh.Id = @OrderId;

    -- Detail
    SELECT
        t1.ProductCode,
        t1.ProductName,
        t1.ProductDesc,
        t1.UnitPrice,
        t1.Quantity,
        t1.LineTotal,
        t1.DisplayNo,
        t2.ImagePath,
        t1.IsMadeToOrder,
        t1.ShipLeadDays,
        t1.DiscountAmount
    FROM OrderDetail t1
    LEFT OUTER JOIN ProductImage t2 ON t1.ProductId = t2.ProductId AND t2.IsMain = 1
    WHERE OrderId = @OrderId
    ORDER BY DisplayNo;

    -- Teslimat Adresi
    SELECT Ad, Soyad, Telefon, Mahalle, Adres, Ilce, Il
    FROM OrderAddress
    WHERE OrderHeaderId = @OrderId

    -- Aktif Geçmiş Durum Listesi
    SELECT [StatusCode] AS OrderStatusCode, [IslemTarihi], t2.Aciklama, t3.FirstName + ' ' + t3.LastName AS UserNameSurname
    FROM [OrderStatus] t1
    LEFT OUTER JOIN [Status] t2 ON t1.StatusCode = t2.Code
    LEFT OUTER JOIN [User] t3 ON t1.IslemUserid = t3.Id
    WHERE OrderId = @OrderId
      AND t1.Iptal = 0
    ORDER BY IslemTarihi DESC

    -- History Log
    SELECT t1.[StatusCode] AS OrderStatusCode, t1.IslemTarihi, t2.Aciklama, t3.FirstName + ' ' + t3.LastName AS UserNameSurname
    FROM [OrderStatus] t1
    LEFT OUTER JOIN [Status] t2 ON t1.StatusCode = t2.Code
    LEFT OUTER JOIN [User] t3 ON t1.IslemUserid = t3.Id
    WHERE t1.OrderId = @OrderId
    UNION ALL
    SELECT t1.[StatusCode] AS OrderStatusCode, t1.IptalTarihi, t2.Aciklama + ' (Statü geri alındı.)', t3.FirstName + ' ' + t3.LastName AS UserNameSurname
    FROM [OrderStatus] t1
    LEFT OUTER JOIN [Status] t2 ON t1.StatusCode = t2.Code
    LEFT OUTER JOIN [User] t3 ON t1.IptalUserid = t3.Id
    WHERE t1.OrderId = @OrderId AND t1.Iptal = 1
    ORDER BY IslemTarihi ASC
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
