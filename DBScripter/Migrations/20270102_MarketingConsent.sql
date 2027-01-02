-- =====================================================================
-- 20270102_MarketingConsent.sql
-- Ticari elektronik ileti (kampanya e-postası) onaylarının kaydı.
-- Her onay ve vazgeçme ayrı satırdır; satırlar değiştirilmez ve silinmez (ispat için).
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20270102_MarketingConsent.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ============================ DEĞİŞİKLİKLER ==========================

IF OBJECT_ID('dbo.MarketingConsent', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.MarketingConsent (
        Id          INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_MarketingConsent PRIMARY KEY,
        UserId      INT           NOT NULL,
        Email       NVARCHAR(100) NOT NULL,   -- onayın verildiği adres
        IsGranted   BIT           NOT NULL,   -- 1 = onay, 0 = vazgeçme
        TextVersion NVARCHAR(20)  NOT NULL,   -- hangi onay metni gösterildi
        Source      NVARCHAR(30)  NOT NULL,   -- Register, GoogleRegister, Profile
        Ip          NVARCHAR(100) NULL,
        CreatedAtUtc DATETIME2(0) NOT NULL CONSTRAINT DF_MarketingConsent_CreatedAtUtc DEFAULT (SYSUTCDATETIME())
    );
    CREATE NONCLUSTERED INDEX IX_MarketingConsent_UserId ON dbo.MarketingConsent (UserId, Id);
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_MarketingConsent_Insert
    @UserId INT,
    @IsGranted BIT,
    @TextVersion NVARCHAR(20),
    @Source NVARCHAR(30),
    @Ip NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- E-posta dışarıdan alınmaz: onay her zaman hesabın güncel adresine yazılır
    INSERT INTO dbo.MarketingConsent (UserId, Email, IsGranted, TextVersion, Source, Ip)
    SELECT Id, Email, @IsGranted, @TextVersion, @Source, @Ip
    FROM dbo.[User]
    WHERE Id = @UserId;

    IF @@ROWCOUNT = 0
        THROW 50010, N'Onay kaydedilemedi: kullanıcı bulunamadı.', 1;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Son kaydı "onay" olan üyeler. Onay adrese özeldir: e-posta değişince yeniden onay gerekir.
-- @UserId verilirse yalnızca o üye döner.
CREATE OR ALTER PROCEDURE dbo.sp_MarketingConsent_ListGranted
    @UserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT u.Id AS UserId, c.CreatedAtUtc
    FROM dbo.[User] u
    CROSS APPLY (SELECT TOP 1 m.Email, m.IsGranted, m.CreatedAtUtc
                 FROM dbo.MarketingConsent m
                 WHERE m.UserId = u.Id
                 ORDER BY m.Id DESC) c
    WHERE c.IsGranted = 1
      AND c.Email = u.Email
      AND (@UserId IS NULL OR u.Id = @UserId);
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
