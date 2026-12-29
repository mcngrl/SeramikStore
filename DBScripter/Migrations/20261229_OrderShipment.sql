-- =====================================================================
-- 20261229_OrderShipment.sql
-- Kargoya verme: kargo firması ve takip no siparişe yazılır, sonradan düzeltilebilir.
-- Tablolara dokunmaz (OrderHeader kargo kolonları zaten var), iki yeni prosedür ekler.
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20261229_OrderShipment.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF @ScriptName LIKE N'YYYYMMDD%'
    THROW 50001, N'Şablon doğrudan çalıştırılamaz: @ScriptName değerini dosya adıyla değiştirin.', 1;
IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ============================ DEĞİŞİKLİKLER ==========================

-- Siparişi kargoya verir: durum satırı ve kargo bilgisi birlikte yazılır.
-- RESULT 1: verildi, 0: siparişin şu anki durumundan kargoya verilemez.
CREATE OR ALTER PROCEDURE dbo.sp_Order_Ship
    @OrderId INT,
    @UserId INT,
    @KargoSirketi NVARCHAR(50),
    @KargoTakipNo NVARCHAR(250)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Shipped INT = 60, @CurrentStatus INT;

    BEGIN TRANSACTION;

    -- Aynı siparişe aynı anda iki istek gelirse ikincisi beklesin
    SELECT TOP 1 @CurrentStatus = StatusCode
    FROM dbo.OrderStatus WITH (UPDLOCK, HOLDLOCK)
    WHERE OrderId = @OrderId AND Iptal = 0
    ORDER BY IslemTarihi DESC, Id DESC;

    IF @CurrentStatus = @Shipped
       OR NOT EXISTS (SELECT 1 FROM dbo.OrderStatusTransition
                      WHERE CurrentStatus = @CurrentStatus AND NextStatus = @Shipped)
    BEGIN
        COMMIT;
        SELECT 0 AS RESULT;
        RETURN;
    END

    UPDATE dbo.OrderHeader
    SET KargoSirketi = @KargoSirketi,
        KargoTakipNo = @KargoTakipNo,
        KargoyaVerilmeTarihi = GETDATE()
    WHERE Id = @OrderId;

    INSERT INTO dbo.OrderStatus (OrderId, StatusCode, IslemTarihi, IslemUserid, Iptal)
    VALUES (@OrderId, @Shipped, GETDATE(), @UserId, 0);

    COMMIT;
    SELECT 1 AS RESULT;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Kargodaki siparişin firma / takip no bilgisini düzeltir; durum ve veriliş tarihi değişmez.
-- RESULT 1: düzeltildi, 0: sipariş "Kargoya Verildi" durumunda değil.
CREATE OR ALTER PROCEDURE dbo.sp_Order_UpdateShipment
    @OrderId INT,
    @KargoSirketi NVARCHAR(50),
    @KargoTakipNo NVARCHAR(250)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE oh
    SET KargoSirketi = @KargoSirketi,
        KargoTakipNo = @KargoTakipNo,
        KargoyaVerilmeTarihi = ISNULL(oh.KargoyaVerilmeTarihi, GETDATE())
    FROM dbo.OrderHeader oh
    WHERE oh.Id = @OrderId
      AND 60 = (SELECT TOP 1 StatusCode FROM dbo.OrderStatus
                WHERE OrderId = oh.Id AND Iptal = 0
                ORDER BY IslemTarihi DESC, Id DESC);

    SELECT CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END AS RESULT;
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
