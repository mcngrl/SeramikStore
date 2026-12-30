-- =====================================================================
-- 20261230_OrderStockReservation.sql
-- Stok, sipariş oluşurken düşülür (havale ve kart); sipariş iptal edilince geri eklenir.
--  - OrderHeader.StockReservedAt : stok bu siparişte düşüldü (bu betikten önceki siparişlerde NULL)
--  - OrderHeader.StockReleasedAt : stok iptalle geri eklendi (iptal geri alınınca tekrar NULL)
--  - Admin 10 ve 20 durumundaki siparişi iptal (80) edebilir.
-- Siparişe özel üretilen satırlar (IsMadeToOrder = 1) stoğa dokunmaz.
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20261230_OrderStockReservation.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF @ScriptName LIKE N'YYYYMMDD%'
    THROW 50001, N'Şablon doğrudan çalıştırılamaz: @ScriptName değerini dosya adıyla değiştirin.', 1;
IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

-- sp_Order_Create ve sp_Order_CancelLastStatus bu betikteki sürümden devam ediyor
IF NOT EXISTS (SELECT 1 FROM dbo.SchemaMigration WHERE ScriptName = N'20261227_CouponUsage.sql')
    THROW 50003, N'Önce 20261227_CouponUsage.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ============================ DEĞİŞİKLİKLER ==========================

IF COL_LENGTH('dbo.OrderHeader', 'StockReservedAt') IS NULL
    ALTER TABLE dbo.OrderHeader ADD StockReservedAt DATETIME NULL;

IF COL_LENGTH('dbo.OrderHeader', 'StockReleasedAt') IS NULL
    ALTER TABLE dbo.OrderHeader ADD StockReleasedAt DATETIME NULL;
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Admin ödenmemiş siparişi iptal edebilsin (müşteri zaten 10 ve 20'de iptal edebiliyor)
INSERT INTO dbo.OrderStatusTransition (CurrentStatus, NextStatus)
SELECT v.CurrentStatus, v.NextStatus
FROM (VALUES (10, 80), (20, 80)) v (CurrentStatus, NextStatus)
WHERE NOT EXISTS (SELECT 1 FROM dbo.OrderStatusTransition t
                  WHERE t.CurrentStatus = v.CurrentStatus AND t.NextStatus = v.NextStatus);
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark (20261227_CouponUsage.sql sürümüne göre): stoklu satırlar stoktan düşülür.
-- Stok yetmiyorsa sipariş OLUŞMAZ (hata 51002). Satırlar kilitlendiği için aynı son ürünü iki sipariş alamaz.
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
        IF @CouponCode IS NOT NULL
        BEGIN
            SELECT @CouponId = Id FROM dbo.Coupon WITH (UPDLOCK, HOLDLOCK) WHERE Code = @CouponCode;
            SELECT @DiscountPercent = DiscountPercent FROM dbo.vCoupon WHERE Id = @CouponId AND State = 'FREE';

            IF @DiscountPercent IS NULL
               OR EXISTS (SELECT 1 FROM dbo.[User] WHERE Id = @UserId AND IsGuest = 1)
                THROW 51001, N'Kupon kullanılamıyor.', 1;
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
            IF @DiscountAmount = 0
                THROW 51001, N'Kupon bu sepetteki ürünlerde geçerli değil.', 1;

            UPDATE OrderHeader
            SET DiscountAmount = @DiscountAmount, CouponCode = @CouponCode, DiscountPercent = @DiscountPercent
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

-- Fark: sipariş İptal'e (80) geçerken, stoğu bu siparişte düşülmüş ve henüz geri eklenmemişse stok geri eklenir.
-- StockReleasedAt koşulu stoğun iki kez geri eklenmesini engeller (aynı anda iki iptal gelse bile).
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_UpdateStatus]
    @OrderId INT,
    @NewStatusCode INT,
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CurrentStatus INT;

    -- Son statüyü al
    SELECT TOP 1 @CurrentStatus = StatusCode
    FROM OrderStatus
    WHERE OrderId = @OrderId
    and Iptal = 0
    ORDER BY IslemTarihi DESC;

    IF (@CurrentStatus = @NewStatusCode )
    BEGIN
       SELECT 0 AS RESULT
       RETURN;
    END

    BEGIN TRY
        BEGIN TRAN;

        INSERT INTO OrderStatus (OrderId, StatusCode, IslemTarihi,IslemUserid,Iptal)
        VALUES (@OrderId, @NewStatusCode, GETDATE(),@UserId,0)

        IF @NewStatusCode = 80
        BEGIN
            UPDATE OrderHeader
            SET StockReleasedAt = GETDATE()
            WHERE Id = @OrderId
              AND StockReservedAt IS NOT NULL
              AND StockReleasedAt IS NULL;

            IF @@ROWCOUNT = 1
                UPDATE p
                SET StockAmount = p.StockAmount + n.Quantity
                FROM dbo.Product p
                INNER JOIN (
                    SELECT ProductId, SUM(Quantity) AS Quantity
                    FROM OrderDetail
                    WHERE OrderId = @OrderId
                      AND ISNULL(IsMadeToOrder, 0) = 0
                    GROUP BY ProductId
                ) n ON n.ProductId = p.Id;
        END

        COMMIT;
        SELECT 1 AS RESULT
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark (20261227_CouponUsage.sql sürümüne göre): geri alınan durum İptal ise ve stok iptalle geri eklenmişse
-- stok yeniden düşülür. Result 1: geri alındı, 0: kupon başka siparişte, 2: stok artık yetmiyor.
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_CancelLastStatus]
    @OrderId INT,
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @LastOrderStatusId int, @LastStatusCode int

    SELECT TOP 1
    @LastOrderStatusId = Id,
    @LastStatusCode = StatusCode
    FROM [OrderStatus]
    WHERE OrderId = @OrderId
    and Iptal =0
    ORDER BY IslemTarihi DESC;

    IF @LastStatusCode = 80
       AND EXISTS (
            SELECT 1
            FROM OrderHeader oh
            WHERE oh.Id = @OrderId AND oh.CouponCode IS NOT NULL
              AND NOT EXISTS (SELECT 1 FROM dbo.Coupon c WHERE c.Code = oh.CouponCode AND c.OrderId = oh.Id))
    BEGIN
        SELECT 0 AS Result;
        RETURN;
    END

    BEGIN TRY
        BEGIN TRAN;

        IF @LastStatusCode = 80
        BEGIN
            UPDATE OrderHeader
            SET StockReleasedAt = NULL
            WHERE Id = @OrderId
              AND StockReleasedAt IS NOT NULL;

            IF @@ROWCOUNT = 1
            BEGIN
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
                BEGIN
                    ROLLBACK;
                    SELECT 2 AS Result;
                    RETURN;
                END
            END
        END

        UPDATE OrderStatus
        SET Iptal=1 , IptalTarihi = GETDATE(), IptalUserid =@UserId
        WHERE Id = @LastOrderStatusId

        COMMIT;
        SELECT 1 AS Result;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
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
