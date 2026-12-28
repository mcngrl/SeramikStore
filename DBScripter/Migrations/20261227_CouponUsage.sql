-- =====================================================================
-- 20261227_CouponUsage.sql
-- İndirim kuponunun sepette ve siparişte kullanılması
--
-- * Product.IsCouponEligible : kupon bu üründe geçerli mi (başta HİÇBİR üründe geçerli değil;
--                              Yönetim Paneli > İndirim Kuponları > Geçerli Ürünler'den seçilir)
-- * OrderHeader / OrderDetail.DiscountAmount : sipariş anındaki indirim
-- * Sipariş, sipariş listesi ve iade prosedürleri indirimi hesaba katar
--
-- Tekrar çalıştırılabilir. Kod yayınlanmadan ÖNCE çalıştırın (eski kod da çalışmaya devam eder).
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20261227_CouponUsage.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

IF NOT EXISTS (SELECT 1 FROM dbo.SchemaMigration WHERE ScriptName = N'20261227_Coupon.sql')
    THROW 50003, N'Önce 20261227_Coupon.sql çalıştırılmalı.', 1;
IF COL_LENGTH('dbo.OrderHeader', 'PaymentMethod') IS NULL
    THROW 50003, N'Önce 20261226_OrderPaymentMethod.sql ve 20261226_OrderPaymentMethodForAdmin.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

IF COL_LENGTH('dbo.Product', 'IsCouponEligible') IS NULL
    ALTER TABLE dbo.Product ADD IsCouponEligible BIT NOT NULL
        CONSTRAINT DF_Product_IsCouponEligible DEFAULT (0);

-- Sipariş anındaki indirim; kupon sonradan değişse de sipariş değişmez
IF COL_LENGTH('dbo.OrderHeader', 'DiscountAmount') IS NULL
    ALTER TABLE dbo.OrderHeader ADD
        DiscountAmount  DECIMAL(9,2) NOT NULL CONSTRAINT DF_OrderHeader_DiscountAmount DEFAULT (0),
        CouponCode      CHAR(6) NULL,
        DiscountPercent INT     NULL;

IF COL_LENGTH('dbo.OrderDetail', 'DiscountAmount') IS NULL
    ALTER TABLE dbo.OrderDetail ADD
        DiscountAmount DECIMAL(9,2) NOT NULL CONSTRAINT DF_OrderDetail_DiscountAmount DEFAULT (0);
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Kuponun durumu siparişten hesaplanır, ayrıca işaretlenmez.
-- LinkState: FREE = boşta | USED = bir siparişte | WAIT = siparişi iptal edildi ama iyzico ödeme sayfası
--            hâlâ açık olabilir (en çok 60 dk); hemen açılsaydı aynı kupon iki siparişte kullanılabilirdi.
-- Ödenmeden iptal edilen siparişin kuponu yeniden FREE olur; ödenmiş siparişinki olmaz.
CREATE OR ALTER VIEW dbo.vCoupon
AS
SELECT
    c.Id, c.BatchId, c.Code, c.IsCancelled, c.OrderId, c.UsedByUserId, c.UsedAt,
    b.DiscountPercent, b.ValidUntil,
    l.LinkState,
    CASE WHEN l.LinkState = 'USED' THEN 'USED'
         WHEN c.IsCancelled = 1 THEN 'CANCELLED'
         WHEN b.ValidUntil < CAST(GETDATE() AS DATE) THEN 'EXPIRED'
         ELSE l.LinkState END AS State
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

-- İndirimin hesaplandığı TEK yer: sepette gösterilen de siparişe yazılan da buradan gelir
CREATE OR ALTER FUNCTION dbo.fn_CartCouponDiscount (@UserId INT, @DiscountPercent INT)
RETURNS TABLE
AS
RETURN
    SELECT c.Id AS CartId,
           CAST(ROUND(p.UnitPrice * c.Quantity * @DiscountPercent / 100.0, 2) AS DECIMAL(9,2)) AS DiscountAmount
    FROM dbo.Cart c
    INNER JOIN dbo.Product p ON p.Id = c.ProductId
    WHERE c.UserId = @UserId
      AND c.Quantity > 0
      AND p.IsCouponEligible = 1;
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Kod yoksa ilk sonuç boş döner
CREATE OR ALTER PROCEDURE dbo.sp_Coupon_CheckForCart
    @UserId INT,
    @Code CHAR(6)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Percent INT, @State VARCHAR(10), @ValidUntil DATE;
    SELECT @Percent = DiscountPercent, @State = State, @ValidUntil = ValidUntil
    FROM dbo.vCoupon
    WHERE Code = @Code;

    SELECT @State AS State, @Percent AS DiscountPercent, @ValidUntil AS ValidUntil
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

-- Yönetici: kuponun geçerli olduğu ürünler. Site: karttan gelen müşteriye geçerli ürünler.
CREATE OR ALTER PROCEDURE dbo.sp_Coupon_ListProducts
AS
BEGIN
    SET NOCOUNT ON;

    SELECT p.Id, p.ProductCode, p.ProductName, p.UnitPrice, cu.Code AS CurrencyCode,
           p.AvailableForSale, p.IsCouponEligible, i.ImagePath
    FROM dbo.Product p
    LEFT JOIN dbo.Currency cu ON cu.Id = p.CurrencyId
    LEFT JOIN dbo.ProductImage i ON i.ProductId = p.Id AND i.IsMain = 1
    ORDER BY p.DisplayOrderNo, p.Id;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- @Ids: JSON dizi, ör. [3,7]. Listede olmayan ürünlerde kupon geçersiz olur.
CREATE OR ALTER PROCEDURE dbo.sp_Coupon_SetProducts
    @Ids NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE p
    SET IsCouponEligible = CASE WHEN j.Id IS NULL THEN 0 ELSE 1 END
    FROM dbo.Product p
    LEFT JOIN (SELECT DISTINCT CAST(value AS INT) AS Id FROM OPENJSON(@Ids)) j ON j.Id = p.Id;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- @Id NULL ise bütün partiler
CREATE OR ALTER PROCEDURE dbo.sp_CouponBatch_List
    @Id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT b.Id, b.Name, b.DiscountPercent, b.ValidUntil, b.CreatedAt,
           COUNT(c.Id) AS TotalCount,
           ISNULL(SUM(CASE WHEN c.LinkState <> 'FREE' THEN 1 ELSE 0 END), 0) AS UsedCount,
           ISNULL(SUM(CASE WHEN c.IsCancelled = 1 AND c.LinkState = 'FREE' THEN 1 ELSE 0 END), 0) AS CancelledCount
    FROM dbo.CouponBatch b
    LEFT JOIN dbo.vCoupon c ON c.BatchId = b.Id
    WHERE @Id IS NULL OR b.Id = @Id
    GROUP BY b.Id, b.Name, b.DiscountPercent, b.ValidUntil, b.CreatedAt
    ORDER BY b.Id DESC;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Coupon_ListByBatch
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, Code, IsCancelled,
           CASE WHEN LinkState <> 'FREE' THEN OrderId END AS OrderId,
           CASE WHEN LinkState <> 'FREE' THEN UsedAt END AS UsedAt
    FROM dbo.vCoupon
    WHERE BatchId = @BatchId
    ORDER BY Id;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Kullanılmış kupon iptal edilemez. Değişen satır sayısı döner.
CREATE OR ALTER PROCEDURE dbo.sp_Coupon_SetCancelled
    @Id INT,
    @BatchId INT,
    @IsCancelled BIT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Coupon
    SET IsCancelled = @IsCancelled
    WHERE Id = @Id AND BatchId = @BatchId
      AND EXISTS (SELECT 1 FROM dbo.vCoupon v WHERE v.Id = @Id AND v.LinkState = 'FREE');

    SELECT @@ROWCOUNT AS AffectedCount;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark: @CouponCode verilirse kupon siparişe bağlanır ve indirim satırlara yazılır.
-- Kupon artık kullanılamıyorsa sipariş OLUŞMAZ (hata 51001).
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

-- Fark: indirim ve kupon kodu döner, genel toplamdan indirim düşülür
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

-- Fark: genel toplamdan indirim düşülür
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_ListAll]
AS
BEGIN
    SET NOCOUNT ON;

SELECT
    oh.Id,
    oh.OrderDate,
    oh.CargoAmount,
    ISNULL(SUM(od.LineTotal),0) AS ProductTotal,
    ISNULL(CargoAmount,0) AS CargoAmount,
    ISNULL(SUM(od.LineTotal),0) + oh.CargoAmount - oh.DiscountAmount AS GrandTotal,
    oh.DiscountAmount,
    os.LastStatusCode AS OrderStatusCode,
    os.LastStatusAciklama AS OrderStatus,
    oh.UserId,
    oh.CurrencyCode,
    CASE WHEN EXISTS (SELECT 1 FROM OrderPayment op WHERE op.OrderId = oh.Id AND op.Status = 'Success')
         THEN 'CreditCard' ELSE oh.PaymentMethod END AS PaymentMethod,
    us.FirstName,
    us.LastName,
    us.Email
FROM OrderHeader oh
LEFT OUTER JOIN OrderDetail od ON oh.Id = od.OrderId
LEFT OUTER JOIN [User] us ON oh.UserId = us.Id

OUTER APPLY (
    SELECT TOP 1 t2.Aciklama AS LastStatusAciklama ,t2.Code AS LastStatusCode
    FROM OrderStatus t1
    LEFT JOIN Status t2 ON t1.StatusCode = t2.Code
    WHERE t1.OrderId = oh.Id
    AND Iptal = 0
    ORDER BY t1.IslemTarihi DESC
) os

GROUP BY
    oh.Id,
    oh.DiscountAmount,
    oh.OrderDate,
    oh.CargoAmount,
    os.LastStatusCode,
    os.LastStatusAciklama,
    oh.UserId,
    oh.CurrencyCode,
    oh.PaymentMethod,
    us.FirstName,
    us.LastName,
    us.Email

ORDER BY oh.OrderDate DESC;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark: genel toplamdan indirim düşülür
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_ListByUserId]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

SELECT
    oh.Id,
    oh.OrderDate,
    ISNULL(SUM(od.LineTotal),0) AS ProductTotal,
    ISNULL(CargoAmount,0) AS CargoAmount,
    ISNULL(SUM(od.LineTotal),0) + oh.CargoAmount - oh.DiscountAmount AS GrandTotal,
    oh.DiscountAmount,
    os.LastStatusCode AS OrderStatusCode,
    os.LastStatusAciklama AS OrderStatus,
	oh.CurrencyCode
FROM OrderHeader oh
LEFT OUTER JOIN OrderDetail od ON oh.Id = od.OrderId

OUTER APPLY (
    SELECT TOP 1 t2.Aciklama AS LastStatusAciklama,t2.Code AS LastStatusCode
    FROM OrderStatus t1
    LEFT JOIN Status t2 ON t1.StatusCode = t2.Code
    WHERE t1.OrderId = oh.Id
    and t1.Iptal =0
    ORDER BY t1.IslemTarihi DESC
) os

WHERE oh.UserId = @UserId

GROUP BY
    oh.Id,
    oh.DiscountAmount,
    oh.OrderDate,
    oh.CargoAmount,
    os.LastStatusCode,
    os.LastStatusAciklama,
	oh.CurrencyCode


ORDER BY oh.OrderDate DESC;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark: iptal geri alınırken siparişin kuponu başka siparişe geçmişse işlem yapılmaz (Result = 0)
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_CancelLastStatus]
    @OrderId INT,
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @LastOrderStatusId int

    SELECT TOP 1
    @LastOrderStatusId = Id
    FROM [OrderStatus]
    WHERE OrderId = @OrderId
    and Iptal =0
    ORDER BY IslemTarihi DESC;

    IF EXISTS (SELECT 1 FROM OrderStatus WHERE Id = @LastOrderStatusId AND StatusCode = 80)
       AND EXISTS (
            SELECT 1
            FROM OrderHeader oh
            WHERE oh.Id = @OrderId AND oh.CouponCode IS NOT NULL
              AND NOT EXISTS (SELECT 1 FROM dbo.Coupon c WHERE c.Code = oh.CouponCode AND c.OrderId = oh.Id))
    BEGIN
        SELECT 0 AS Result;
        RETURN;
    END

    UPDATE OrderStatus
    SET Iptal=1 , IptalTarihi = GETDATE(), IptalUserid =@UserId
    WHERE Id = @LastOrderStatusId

    SELECT 1 AS Result;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Fark: geri ödenecek tutar indirimli tutardır. Satırın son adedi iade edilirken kalan indirimin
-- tamamı düşülür; böylece parça parça iadede kuruş farkı oluşmaz.
CREATE OR ALTER PROCEDURE [dbo].[sp_Return_Create]
(
    @OrderId INT,
    @UserId INT,
	@ReasonId INT,
    @ReasonDesc NVARCHAR(500),
    @Items NVARCHAR(MAX), -- JSON
	@BankName NVARCHAR(500),
	@IBAN NVARCHAR(500),
	@AccountHolderName NVARCHAR(500)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- 1️⃣ Sipariş kontrolü (user + status)
    IF NOT EXISTS (
        SELECT 1
        FROM OrderHeader
        WHERE Id = @OrderId
          AND UserId = @UserId

    )
    BEGIN
        SELECT -1 AS Result, N'Sipariş bulunamadı veya iade edilemez.' AS Message;
        RETURN;
    END

    -- 2️⃣ En az 1 ürün seçilmiş mi
    IF NOT EXISTS (
        SELECT 1
        FROM OPENJSON(@Items)
        WITH (
            OrderDetailId INT,
            ReturnQuantity INT
        )
        WHERE ReturnQuantity > 0
    )
    BEGIN
        SELECT -2 AS Result, N'İade edilecek ürün seçmelisiniz.' AS Message;
        RETURN;
    END

    -- 3️⃣ Quantity kontrol (EN KRİTİK NOKTA)
    IF EXISTS (
        SELECT 1
        FROM OPENJSON(@Items)
        WITH (
            OrderDetailId INT,
            ReturnQuantity INT
        ) j
        INNER JOIN OrderDetail od ON od.Id = j.OrderDetailId
        LEFT JOIN (
            SELECT OrderDetailId, SUM(ReturnQuantity) TotalReturned
            FROM [vReturnDetail]
			WHERE LastStatus <> 180
            GROUP BY OrderDetailId
        ) r ON r.OrderDetailId = od.Id
        WHERE j.ReturnQuantity + ISNULL(r.TotalReturned,0) > od.Quantity
    )
    BEGIN
        SELECT -3 AS Result, N'İade miktarı sipariş miktarını aşıyor.' AS Message;
        RETURN;
    END

    -- 4️⃣ HEADER INSERT
    DECLARE @ReturnId INT;

    INSERT INTO ReturnHeader (UserId, ReturnRequestDate, OrderId, ReasonId,ReasonDesc,BankName,IBAN,AccountHolderName)
    VALUES (@UserId, GETDATE(), @OrderId, @ReasonId, @ReasonDesc,@BankName,@IBAN,@AccountHolderName);

    SET @ReturnId = SCOPE_IDENTITY();


	INSERT INTO [dbo].[ReturnHeaderStatus]
	(
		[OrderId],
		[ReturnHeaderId],
		[StatusForReturnCode],
		[IslemTarihi],
		[IslemUserid],
		[Iptal],
		[IptalTarihi],
		[IptalUserid]
	)
	VALUES
	(
		@OrderId,
		@ReturnId,
		110,			  -- 110 İade kargosu bekleniyor
		GETDATE(),
		@UserId,          -- IslemUserid
		0,                -- Iptal (0 = aktif, 1 = iptal)
		NULL,             -- IptalTarihi
		NULL              -- IptalUserid
	);



    -- 5️⃣ DETAIL INSERT
    INSERT INTO ReturnDetail
    (
        ReturnId,
        OrderDetailId,
        ProductId,
        ReturnUnitPrice,
        ReturnQuantity,
		ReturnLineTotal
    )
    SELECT
        @ReturnId,
        j.OrderDetailId,
        od.ProductId,
        CAST(ROUND(n.LineNet / j.ReturnQuantity, 2) AS DECIMAL(9,2)),
        j.ReturnQuantity,
        n.LineNet
    FROM OPENJSON(@Items)
    WITH (
        OrderDetailId INT,
        ReturnQuantity INT
    ) j
    INNER JOIN OrderDetail od ON od.Id = j.OrderDetailId
    OUTER APPLY (
        SELECT SUM(v.ReturnQuantity) AS Qty,
               SUM(v.ReturnLineTotal) AS Net
        FROM vReturnDetail v
        WHERE v.OrderDetailId = od.Id AND v.LastStatus <> 180
    ) r
    CROSS APPLY (
        SELECT CAST(od.UnitPrice * j.ReturnQuantity
            - CASE WHEN ISNULL(r.Qty, 0) + j.ReturnQuantity >= od.Quantity
                   THEN od.DiscountAmount - (od.UnitPrice * ISNULL(r.Qty, 0) - ISNULL(r.Net, 0))
                   ELSE ROUND(od.DiscountAmount * j.ReturnQuantity / od.Quantity, 2) END AS DECIMAL(9,2)) AS LineNet
    ) n
    WHERE j.ReturnQuantity > 0;

    -- 6️⃣ SUCCESS
    SELECT @ReturnId AS Result, N'' + CONVERT(NVARCHAR(10),@ReturnId) + ' Nolu iade talebi oluşturuldu.' AS Message;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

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
