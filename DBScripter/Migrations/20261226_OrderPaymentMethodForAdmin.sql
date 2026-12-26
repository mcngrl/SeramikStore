-- =====================================================================
-- 20261226_OrderPaymentMethodForAdmin.sql
-- Yönetici sipariş listesi ve sipariş detayında ödeme yöntemi
--
-- Başarılı kart ödemesi olan sipariş 'CreditCard' döner: havaleyle verilip sonra
-- kartla ödenen siparişler ve ödeme yöntemi kaydedilmeden önceki kartlı siparişler de doğru görünür.
--
-- Tekrar çalıştırılabilir (idempotent). 20261226_OrderPaymentMethod.sql'den SONRA,
-- kod yayınlanmadan ÖNCE çalıştırın.
-- =====================================================================

SET NOCOUNT ON;
GO

-- Tek fark: PaymentMethod döner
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
    ISNULL(SUM(od.LineTotal),0) + oh.CargoAmount AS GrandTotal,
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

-- Tek fark: PaymentMethod başarılı kart ödemesini dikkate alır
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
