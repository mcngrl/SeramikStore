-- =====================================================================
-- 20261226_OrderPaymentMethod.sql
-- Siparişin hangi ödeme yöntemiyle verildiği
--
-- * OrderHeader.PaymentMethod : 'CreditCard' | 'Transfer'
--   NULL = bu alan eklenmeden önce verilmiş sipariş (yöntem bilinmiyor)
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın:
-- yeni parametre isteğe bağlı olduğu için eski kod da bu scriptle çalışmaya devam eder.
-- =====================================================================

SET NOCOUNT ON;
GO

IF COL_LENGTH('dbo.OrderHeader', 'PaymentMethod') IS NULL
    ALTER TABLE dbo.OrderHeader ADD PaymentMethod NVARCHAR(20) NULL;
GO

-- Tek fark: @PaymentMethod siparişe yazılır
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_Create]
    @UserId INT,
    @AddressId INT,
    @CargoAmount DECIMAL(9,2),
    @PaymentMethod NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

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
            UnitPrice, Quantity, LineTotal, DisplayNo, IsMadeToOrder, ShipLeadDays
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
            CASE WHEN c.IsMadeToOrder = 1 THEN @MadeToOrderShipDays ELSE @InStockShipDays END
        FROM Cart c
        INNER JOIN Product p ON c.ProductId = p.Id
        WHERE c.UserId = @UserId
          AND c.Quantity > 0;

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

-- Tek fark: başlıkta PaymentMethod döner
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
        oh.PaymentMethod,
        (SELECT SUM(LineTotal) FROM OrderDetail WHERE OrderId = oh.Id) AS ProductTotal,
        (SELECT SUM(LineTotal) FROM OrderDetail WHERE OrderId = oh.Id) + oh.CargoAmount AS GrandTotal,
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
        t1.ShipLeadDays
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
