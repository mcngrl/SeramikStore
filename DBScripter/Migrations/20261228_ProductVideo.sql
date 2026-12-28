-- =====================================================================
-- 20261228_ProductVideo.sql
-- Ürün videosu: ürün başına bir video (MP4) ve isteğe bağlı kapak resmi.
-- ProductImage tablosuna dokunmaz; liste, sepet ve teklif resimleri aynen çalışır.
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20261228_ProductVideo.sql';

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

IF OBJECT_ID('dbo.ProductVideo', 'U') IS NULL
    CREATE TABLE dbo.ProductVideo (
        ProductId  INT           NOT NULL CONSTRAINT PK_ProductVideo PRIMARY KEY, -- ürün başına tek video
        VideoPath  NVARCHAR(300) NOT NULL,
        PosterPath NVARCHAR(300) NULL,
        UpdatedAt  DATETIME      NOT NULL CONSTRAINT DF_ProductVideo_UpdatedAt DEFAULT (GETDATE()),
        CONSTRAINT FK_ProductVideo_Product FOREIGN KEY (ProductId)
            REFERENCES dbo.Product (Id) ON DELETE CASCADE
    );
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ProductVideo_GetByProductId
    @ProductId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ProductId, VideoPath, PosterPath
    FROM dbo.ProductVideo
    WHERE ProductId = @ProductId;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Ürünün videosu yoksa ekler, varsa değiştirir.
CREATE OR ALTER PROCEDURE dbo.sp_ProductVideo_Save
    @ProductId  INT,
    @VideoPath  NVARCHAR(300),
    @PosterPath NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.ProductVideo
    SET VideoPath = @VideoPath, PosterPath = @PosterPath, UpdatedAt = GETDATE()
    WHERE ProductId = @ProductId;

    IF @@ROWCOUNT = 0
        INSERT INTO dbo.ProductVideo (ProductId, VideoPath, PosterPath)
        VALUES (@ProductId, @VideoPath, @PosterPath);
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ProductVideo_Delete
    @ProductId INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.ProductVideo WHERE ProductId = @ProductId;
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
