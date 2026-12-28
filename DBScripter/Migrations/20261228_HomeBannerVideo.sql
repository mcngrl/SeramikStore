-- =====================================================================
-- 20261228_HomeBannerVideo.sql
-- Ana sayfa banner'ına isteğe bağlı video (HomeBanner.VideoPath).
-- Resim zorunlu kalır: video hazır olana kadar ve videonun oynatılmadığı cihazlarda gösterilir.
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20261228_HomeBannerVideo.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF @ScriptName LIKE N'YYYYMMDD%'
    THROW 50001, N'Şablon doğrudan çalıştırılamaz: @ScriptName değerini dosya adıyla değiştirin.', 1;
IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

IF NOT EXISTS (SELECT 1 FROM dbo.SchemaMigration WHERE ScriptName = N'20261225_HomeBanner.sql')
    THROW 50003, N'Önce 20261225_HomeBanner.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ============================ DEĞİŞİKLİKLER ==========================

IF COL_LENGTH('dbo.HomeBanner', 'VideoPath') IS NULL
    ALTER TABLE dbo.HomeBanner ADD VideoPath NVARCHAR(300) NULL;
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_List
    @ActiveOnly BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, ImagePath, MobileImagePath, VideoPath, LinkUrl, DisplayOrder, IsActive,
           StartDate, EndDate, CreatedAt, UpdatedAt, UpdatedByUserId
    FROM dbo.HomeBanner
    WHERE @ActiveOnly = 0 OR IsActive = 1
    ORDER BY DisplayOrder, Id;

    SELECT t.HomeBannerId, t.CultureCode, t.Title, t.Description, t.ButtonText
    FROM dbo.HomeBannerTranslation t
    INNER JOIN dbo.HomeBanner b ON b.Id = t.HomeBannerId
    WHERE @ActiveOnly = 0 OR b.IsActive = 1;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_GetById
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, ImagePath, MobileImagePath, VideoPath, LinkUrl, DisplayOrder, IsActive,
           StartDate, EndDate, CreatedAt, UpdatedAt, UpdatedByUserId
    FROM dbo.HomeBanner
    WHERE Id = @Id;

    SELECT HomeBannerId, CultureCode, Title, Description, ButtonText
    FROM dbo.HomeBannerTranslation
    WHERE HomeBannerId = @Id;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- @Id = 0 ise yeni kayıt (sona eklenir). Kaydın Id'sini döner.
-- @VideoPath varsayılanlıdır: parametreyi bilmeyen eski kod da çalışır.
CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_Save
    @Id              INT,
    @ImagePath       NVARCHAR(300),
    @MobileImagePath NVARCHAR(300) = NULL,
    @LinkUrl         NVARCHAR(500) = NULL,
    @IsActive        BIT,
    @StartDate       DATETIME = NULL,
    @EndDate         DATETIME = NULL,
    @UserId          INT,
    @VideoPath       NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Id = 0
    BEGIN
        INSERT INTO dbo.HomeBanner (ImagePath, MobileImagePath, VideoPath, LinkUrl, DisplayOrder, IsActive,
                                    StartDate, EndDate, CreatedAt, UpdatedAt, UpdatedByUserId)
        VALUES (@ImagePath, @MobileImagePath, @VideoPath, @LinkUrl,
                ISNULL((SELECT MAX(DisplayOrder) + 1 FROM dbo.HomeBanner), 0),
                @IsActive, @StartDate, @EndDate, GETDATE(), GETDATE(), @UserId);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
        RETURN;
    END

    UPDATE dbo.HomeBanner
    SET ImagePath       = @ImagePath,
        MobileImagePath = @MobileImagePath,
        VideoPath       = @VideoPath,
        LinkUrl         = @LinkUrl,
        IsActive        = @IsActive,
        StartDate       = @StartDate,
        EndDate         = @EndDate,
        UpdatedAt       = GETDATE(),
        UpdatedByUserId = @UserId
    WHERE Id = @Id;

    SELECT @Id AS Id;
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
