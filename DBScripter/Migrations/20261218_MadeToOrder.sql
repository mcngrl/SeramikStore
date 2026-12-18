-- =====================================================================
-- 20261218_MadeToOrder.sql
-- "Benim için Üret" (yeniden üretim siparişi) ve kargoya verilme süreleri
--
-- * Product.IsReproducible      : stok bitse bile "Benim için Üret" ile sipariş alınabilir
-- * Product.MaxMadeToOrderQty   : ürün başına en fazla kaç adet üretim siparişi verilebilir (varsayılan 10)
-- * Cart.IsMadeToOrder          : sepet satırı stoktan mı, üretimden mi
-- * OrderDetail.IsMadeToOrder / ShipLeadDays : siparişteki satırın türü ve o anki kargoya verilme süresi
-- * FulfillmentSetting (tek satır): stoktaki ürünler (2) ve üretim siparişleri (20) için iş günü
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın:
-- yeni parametreler isteğe bağlı olduğu için eski kod da bu scriptle çalışmaya devam eder.
-- =====================================================================

SET NOCOUNT ON;
GO

-- ---------------------------------------------------------------------
-- 1) Kolonlar
-- ---------------------------------------------------------------------
IF COL_LENGTH('dbo.Product', 'IsReproducible') IS NULL
    ALTER TABLE dbo.Product ADD IsReproducible BIT NOT NULL
        CONSTRAINT DF_Product_IsReproducible DEFAULT (0);
GO
IF COL_LENGTH('dbo.Product', 'MaxMadeToOrderQty') IS NULL
    ALTER TABLE dbo.Product ADD MaxMadeToOrderQty INT NOT NULL
        CONSTRAINT DF_Product_MaxMadeToOrderQty DEFAULT (10);
GO
IF COL_LENGTH('dbo.Cart', 'IsMadeToOrder') IS NULL
    ALTER TABLE dbo.Cart ADD IsMadeToOrder BIT NOT NULL
        CONSTRAINT DF_Cart_IsMadeToOrder DEFAULT (0);
GO
IF COL_LENGTH('dbo.OrderDetail', 'IsMadeToOrder') IS NULL
    ALTER TABLE dbo.OrderDetail ADD IsMadeToOrder BIT NOT NULL
        CONSTRAINT DF_OrderDetail_IsMadeToOrder DEFAULT (0);
GO
IF COL_LENGTH('dbo.OrderDetail', 'ShipLeadDays') IS NULL
    ALTER TABLE dbo.OrderDetail ADD ShipLeadDays INT NULL;
GO

-- ---------------------------------------------------------------------
-- 2) Kargoya verilme süreleri (tek satırlık ayar tablosu)
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.FulfillmentSetting', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.FulfillmentSetting (
        Id                  INT      NOT NULL CONSTRAINT PK_FulfillmentSetting PRIMARY KEY
                                              CONSTRAINT CK_FulfillmentSetting_SingleRow CHECK (Id = 1),
        InStockShipDays     INT      NOT NULL,
        MadeToOrderShipDays INT      NOT NULL,
        UpdatedAt           DATETIME NOT NULL CONSTRAINT DF_FulfillmentSetting_UpdatedAt DEFAULT (GETDATE()),
        UpdatedByUserId     INT      NULL
    );
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.FulfillmentSetting WHERE Id = 1)
    INSERT INTO dbo.FulfillmentSetting (Id, InStockShipDays, MadeToOrderShipDays, UpdatedAt)
    VALUES (1, 2, 20, GETDATE());
GO

CREATE OR ALTER PROCEDURE dbo.sp_FulfillmentSetting_Get
AS
BEGIN
    SET NOCOUNT ON;
    SELECT InStockShipDays, MadeToOrderShipDays, UpdatedAt, UpdatedByUserId
    FROM dbo.FulfillmentSetting
    WHERE Id = 1;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_FulfillmentSetting_Save
    @InStockShipDays     INT,
    @MadeToOrderShipDays INT,
    @UserId              INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.FulfillmentSetting
    SET InStockShipDays     = @InStockShipDays,
        MadeToOrderShipDays = @MadeToOrderShipDays,
        UpdatedAt           = GETDATE(),
        UpdatedByUserId     = @UserId
    WHERE Id = 1;

    IF @@ROWCOUNT = 0
        INSERT INTO dbo.FulfillmentSetting (Id, InStockShipDays, MadeToOrderShipDays, UpdatedAt, UpdatedByUserId)
        VALUES (1, @InStockShipDays, @MadeToOrderShipDays, GETDATE(), @UserId);
END
GO

-- ---------------------------------------------------------------------
-- 3) Ürün SP'leri
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE [dbo].[sp_Product_InfoById]
    @Id INT
AS
BEGIN
    -- Product info
    SELECT
        t1.Id,
        t1.ProductCode,
        t1.ProductName,
        t1.ProductDesc,
        t1.UnitPrice,
        t1.CurrencyId,
        t1.AvailableForSale,
        t1.StockAmount,
        t1.DisplayOrderNo,
        t1.IsReproducible,
        t1.MaxMadeToOrderQty,
        t2.Code AS CurrencyCode,
        t2.Symbol AS CurrencySymbol
    FROM [dbo].[Product] t1
    LEFT JOIN [dbo].[Currency] t2 ON t1.CurrencyId = t2.Id
    WHERE t1.Id = @Id;

    -- Kategoriler (çoklu)
    SELECT CategoryId
    FROM ProductCategory
    WHERE ProductId = @Id;
END
GO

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
    WHERE
        t1.AvailableForSale = 1
        AND t3.ImagePath IS NOT NULL
        AND (t1.Id IN (SELECT ProductId FROM ProductCategory WHERE CategoryId = @CategoryId) OR @CategoryId = 0)
    ORDER BY DisplayOrderNo ASC
END
GO

-- Yeni parametreler NULL gelirse (eski kod) mevcut değer / varsayılan korunur
CREATE OR ALTER PROCEDURE [dbo].[sp_Product_Insert]
(
    @ProductCode NVARCHAR(50),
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
    DECLARE @DisplayOrderNo INT
    SELECT @DisplayOrderNo = ISNULL((SELECT MAX(DisplayOrderNo) FROM Product), 0) + 1

    INSERT INTO Product
    (
        ProductCode, ProductName, ProductDesc,
        UnitPrice, CurrencyId, AvailableForSale, StockAmount, DisplayOrderNo,
        IsReproducible, MaxMadeToOrderQty
    )
    VALUES
    (
        @ProductCode, @ProductName, @ProductDesc,
        @UnitPrice, @CurrencyId, @AvailableForSale, @StockAmount, @DisplayOrderNo,
        ISNULL(@IsReproducible, 0), ISNULL(@MaxMadeToOrderQty, 10)
    )

    SELECT SCOPE_IDENTITY()
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Product_Update]
(
    @Id INT,
    @ProductCode NVARCHAR(50),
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
        ProductCode       = @ProductCode,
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

-- ---------------------------------------------------------------------
-- 4) Sepet SP'leri
-- ---------------------------------------------------------------------

-- Aynı ürün stoktan ve üretimden ayrı satırlar olarak tutulur
CREATE OR ALTER PROCEDURE [dbo].[sp_Cart_Save]
    @ProductId int,
    @ProductCode nvarchar(50),
    @ProductName nvarchar(255),
    @UnitPrice decimal(9,2),
    @Quantity int,
    @TotalAmount decimal(9,2),
    @UserId int = NULL,
    @cart_id_token nvarchar(200) = NULL,
    @CurrencyCode nvarchar(10),
    @IsMadeToOrder bit = 0
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ExistingCartId INT;

    SELECT @ExistingCartId = Id
    FROM Cart
    WHERE ProductId = @ProductId
      AND IsActive = 1
      AND IsMadeToOrder = ISNULL(@IsMadeToOrder, 0)
      AND (
            (@UserId IS NOT NULL AND UserId = @UserId)
         OR (@UserId IS NULL AND cart_id_token = @cart_id_token)
      );

    IF @ExistingCartId IS NOT NULL
    BEGIN
        UPDATE Cart
        SET
            Quantity = Quantity + @Quantity,
            TotalAmount = (Quantity + @Quantity) * @UnitPrice
        WHERE Id = @ExistingCartId;

        SELECT @ExistingCartId AS CartId;
    END
    ELSE
    BEGIN
        SELECT @TotalAmount = @Quantity * @UnitPrice

        INSERT INTO Cart
        (
            ProductId, ProductCode, ProductName, UnitPrice, Quantity, TotalAmount,
            UserId, InsertDate, IsActive, cart_id_token, CurrencyCode, IsMadeToOrder
        )
        VALUES
        (
            @ProductId, @ProductCode, @ProductName, @UnitPrice, @Quantity, @TotalAmount,
            @UserId, GETDATE(), 1, @cart_id_token, @CurrencyCode, ISNULL(@IsMadeToOrder, 0)
        );

        SELECT SCOPE_IDENTITY() AS CartId;
    END
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Cart_GetById]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, ProductId, ProductCode, ProductName, UnitPrice, Quantity, TotalAmount,
           UserId, cart_id_token, CurrencyCode, IsMadeToOrder
    FROM [dbo].[Cart]
    WHERE [Id] = @Id
      AND IsActive = 1
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Cart_GetById_withImage]
    @Id int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t1.Id, t1.ProductId, t1.ProductCode, t1.ProductName, t1.UnitPrice, t1.Quantity, t1.TotalAmount,
           t1.UserId, t1.cart_id_token, t1.CurrencyCode, t1.IsMadeToOrder,
           t2.ImagePath AS MainImagePath
    FROM [dbo].[Cart] t1
    LEFT OUTER JOIN [dbo].[ProductImage] t2 ON t1.ProductId = t2.ProductId AND t2.IsMain = 1
    WHERE t1.[Id] = @Id
      AND IsActive = 1
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Cart_ListByCartToken]
    @cart_id_token NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    -- Cart items
    SELECT
        t1.Id,
        t1.ProductId,
        t2.ProductCode,
        t2.ProductName,
        t2.UnitPrice,
        ISNULL(t2.StockAmount, 0) AS StockAmount,
        t1.Quantity,
        t2.UnitPrice * t1.Quantity AS LineTotal,
        UserId,
        t1.cart_id_token,
        t1.CurrencyCode,
        t3.ImagePath MainImagePath,
        t1.IsMadeToOrder,
        ISNULL(t2.IsReproducible, 0) AS IsReproducible,
        ISNULL(t2.MaxMadeToOrderQty, 0) AS MaxMadeToOrderQty
    FROM [Cart] t1
    LEFT OUTER JOIN [Product] t2 ON t1.ProductId = t2.Id
    LEFT OUTER JOIN [ProductImage] t3 ON t1.ProductId = t3.ProductId AND t3.IsMain = 1
    WHERE t1.cart_id_token = @cart_id_token
      AND t1.Quantity > 0;

    -- Summary
    SELECT
        SUM(t2.UnitPrice * t1.Quantity) AS TotalAmount,
        CAST(ISNULL(MAX(s.CargoAmount), 0) AS decimal(18,2)) AS CargoAmount,
        SUM(t2.UnitPrice * t1.Quantity) + CAST(ISNULL(MAX(s.CargoAmount), 0) AS decimal(18,2)) AS GrandTotal,
        t1.CurrencyCode
    FROM [Cart] t1
    INNER JOIN [Product] t2 ON t1.ProductId = t2.Id
    LEFT OUTER JOIN [ShippingSetting] s ON s.CurrencyCode = t1.CurrencyCode
    WHERE t1.cart_id_token = @cart_id_token
      AND t1.Quantity > 0
    GROUP BY t1.CurrencyCode;
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Cart_ListByUserId]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Cart items
    SELECT
        t1.Id,
        t1.ProductId,
        t2.ProductCode,
        t2.ProductName,
        t2.UnitPrice,
        ISNULL(t2.StockAmount, 0) AS StockAmount,
        t1.Quantity,
        t2.UnitPrice * t1.Quantity AS LineTotal,
        UserId,
        t1.cart_id_token,
        t1.CurrencyCode,
        t3.ImagePath MainImagePath,
        t1.IsMadeToOrder,
        ISNULL(t2.IsReproducible, 0) AS IsReproducible,
        ISNULL(t2.MaxMadeToOrderQty, 0) AS MaxMadeToOrderQty
    FROM [Cart] t1
    LEFT OUTER JOIN [Product] t2 ON t1.ProductId = t2.Id
    LEFT OUTER JOIN [ProductImage] t3 ON t1.ProductId = t3.ProductId AND t3.IsMain = 1
    WHERE t1.UserId = @UserId
      AND t1.Quantity > 0;

    -- Summary
    SELECT
        SUM(t2.UnitPrice * t1.Quantity) AS TotalAmount,
        ISNULL(MAX(s.CargoAmount), 0)   AS CargoAmount,
        SUM(t2.UnitPrice * t1.Quantity) + ISNULL(MAX(s.CargoAmount), 0) AS GrandTotal,
        t1.CurrencyCode
    FROM [Cart] t1
    INNER JOIN [Product] t2 ON t1.ProductId = t2.Id
    LEFT OUTER JOIN [ShippingSetting] s ON s.CurrencyCode = t1.CurrencyCode
    WHERE t1.UserId = @UserId
      AND t1.Quantity > 0
    GROUP BY t1.CurrencyCode;
END
GO

-- Stok satırı stokla, üretim satırı ürünün üretim üst sınırıyla sınırlanır
CREATE OR ALTER PROCEDURE [dbo].[sp_Cart_IncreaseQuantity]
    @CartId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CurrentQty INT, @ProductId INT, @IsMadeToOrder BIT, @Limit INT;

    SELECT @CurrentQty = Quantity, @ProductId = ProductId, @IsMadeToOrder = IsMadeToOrder
    FROM Cart
    WHERE Id = @CartId AND IsActive = 1;

    SELECT @Limit = CASE WHEN @IsMadeToOrder = 1 THEN MaxMadeToOrderQty ELSE StockAmount END
    FROM Product
    WHERE Id = @ProductId;

    IF @CurrentQty < @Limit
    BEGIN
        UPDATE Cart
        SET Quantity = Quantity + 1,
            TotalAmount = (Quantity + 1) * UnitPrice
        WHERE Id = @CartId AND IsActive = 1;
    END
END
GO

-- Ödemeye geçmeden önce satır kontrolü
-- Stok satırı : adet <= stok
-- Üretim satırı: ürün hâlâ yeniden üretilebilir ve adet <= üretim üst sınırı
CREATE OR ALTER PROCEDURE [dbo].[sp_CheckStockMyCardId]
    @CartId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IsMadeToOrder BIT, @Qty INT, @ProductId INT;
    DECLARE @ProductCode NVARCHAR(50), @ProductName NVARCHAR(255);
    DECLARE @Stock INT, @IsReproducible BIT, @MaxQty INT;

    SELECT @IsMadeToOrder = c.IsMadeToOrder, @Qty = c.Quantity, @ProductId = c.ProductId,
           @ProductCode = p.ProductCode, @ProductName = p.ProductName,
           @Stock = p.StockAmount, @IsReproducible = p.IsReproducible, @MaxQty = p.MaxMadeToOrderQty
    FROM Cart c
    INNER JOIN Product p ON c.ProductId = p.Id
    WHERE c.Id = @CartId
      AND c.Quantity > 0;

    IF @ProductId IS NOT NULL AND @IsMadeToOrder = 1 AND @IsReproducible = 0
    BEGIN
        SELECT 0 AS IsSuccess, 'MADE_TO_ORDER_UNAVAILABLE' AS ErrorCode,
               @ProductName + ' ürünü artık üretim siparişine açık değil.' AS [Message],
               @CartId AS CartId, @ProductId AS ProductId, @ProductCode AS ProductCode, @ProductName AS ProductName,
               @Qty AS CartQuantity, @MaxQty AS StockAmount;
        RETURN;
    END

    IF @ProductId IS NOT NULL AND @IsMadeToOrder = 1 AND @Qty > @MaxQty
    BEGIN
        SELECT 0 AS IsSuccess, 'MADE_TO_ORDER_LIMIT' AS ErrorCode,
               @ProductName + ' için en fazla ' + CAST(@MaxQty AS NVARCHAR) + ' adet üretim siparişi verilebilir.' AS [Message],
               @CartId AS CartId, @ProductId AS ProductId, @ProductCode AS ProductCode, @ProductName AS ProductName,
               @Qty AS CartQuantity, @MaxQty AS StockAmount;
        RETURN;
    END

    IF @ProductId IS NOT NULL AND @IsMadeToOrder = 0 AND @Qty > @Stock
    BEGIN
        SELECT 0 AS IsSuccess, 'INSUFFICIENT_STOCK' AS ErrorCode,
               @ProductName + ' ürününde yeterli stok yok. Sepetteki adet: ' + CAST(@Qty AS NVARCHAR)
                   + ', Mevcut stok: ' + CAST(@Stock AS NVARCHAR) AS [Message],
               @CartId AS CartId, @ProductId AS ProductId, @ProductCode AS ProductCode, @ProductName AS ProductName,
               @Qty AS CartQuantity, @Stock AS StockAmount;
        RETURN;
    END

    SELECT 1 AS IsSuccess, 'OK' AS ErrorCode, 'Stok kontrolü başarılı.' AS Message,
           NULL AS CartId, NULL AS ProductId, NULL AS ProductCode, NULL AS ProductName,
           NULL AS CartQuantity, NULL AS StockAmount;
END
GO

-- ---------------------------------------------------------------------
-- 5) Sipariş SP'leri
-- ---------------------------------------------------------------------

-- Tek fark: OrderDetail'e satır türü (IsMadeToOrder) ve o anki kargoya verilme süresi yazılır
CREATE OR ALTER PROCEDURE [dbo].[sp_Order_Create]
    @UserId INT,
    @AddressId INT,
    @CargoAmount DECIMAL(9,2)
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
        INSERT INTO OrderHeader (UserId, AddressId, OrderDate, CargoAmount, CurrencyCode)
        VALUES (@UserId, @AddressId, GETDATE(), @CargoAmount, @CurrencyCode);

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

-- Tek fark: detay satırlarına IsMadeToOrder ve ShipLeadDays eklendi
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

PRINT '20261218_MadeToOrder.sql tamamlandı.';
GO
