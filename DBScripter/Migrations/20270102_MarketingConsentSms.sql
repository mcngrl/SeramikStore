-- =====================================================================
-- 20270102_MarketingConsentSms.sql
-- Kampanya onaylarına SMS kanalı eklenir. Eski kayıtlar e-posta onayı olarak kalır.
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20270102_MarketingConsentSms.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

IF NOT EXISTS (SELECT 1 FROM dbo.SchemaMigration WHERE ScriptName = N'20270102_MarketingConsent.sql')
    THROW 50003, N'Önce 20270102_MarketingConsent.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ============================ DEĞİŞİKLİKLER ==========================

IF COL_LENGTH('dbo.MarketingConsent', 'Channel') IS NULL
    ALTER TABLE dbo.MarketingConsent ADD
        Channel NVARCHAR(10) NOT NULL
            CONSTRAINT DF_MarketingConsent_Channel DEFAULT (N'Email')
            CONSTRAINT CK_MarketingConsent_Channel CHECK (Channel IN (N'Email', N'Sms'));

IF COL_LENGTH('dbo.MarketingConsent', 'PhoneNumber') IS NULL
    ALTER TABLE dbo.MarketingConsent ADD PhoneNumber NVARCHAR(40) NULL;   -- SMS onayının verildiği numara
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- @Channel verilmezse e-posta sayılır: önceki kod sürümü de çalışmaya devam eder
CREATE OR ALTER PROCEDURE dbo.sp_MarketingConsent_Insert
    @UserId INT,
    @IsGranted BIT,
    @TextVersion NVARCHAR(20),
    @Source NVARCHAR(30),
    @Ip NVARCHAR(100) = NULL,
    @Channel NVARCHAR(10) = N'Email'
AS
BEGIN
    SET NOCOUNT ON;

    -- Adres ve numara dışarıdan alınmaz: onay her zaman hesabın güncel bilgisine yazılır
    INSERT INTO dbo.MarketingConsent (UserId, Email, PhoneNumber, IsGranted, TextVersion, Source, Ip, Channel)
    SELECT Id, Email, CASE WHEN @Channel = N'Sms' THEN PhoneNumber END, @IsGranted, @TextVersion, @Source, @Ip, @Channel
    FROM dbo.[User]
    WHERE Id = @UserId
      AND (@Channel <> N'Sms' OR @IsGranted = 0 OR LTRIM(ISNULL(PhoneNumber, N'')) <> N'');

    IF @@ROWCOUNT = 0
        THROW 50010, N'Onay kaydedilemedi: kullanıcı veya telefon numarası bulunamadı.', 1;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Kanaldaki son kaydı "onay" olan üyeler. Onay adrese/numaraya özeldir: değişince yeniden onay gerekir.
-- Numaranın yalnızca yazım biçimi (boşluk, parantez, tire) değişirse onay geçerli kalır.
-- @UserId verilirse yalnızca o üye döner.
CREATE OR ALTER PROCEDURE dbo.sp_MarketingConsent_ListGranted
    @UserId INT = NULL,
    @Channel NVARCHAR(10) = N'Email'
AS
BEGIN
    SET NOCOUNT ON;

    SELECT u.Id AS UserId, c.CreatedAtUtc
    FROM dbo.[User] u
    CROSS APPLY (SELECT TOP 1 m.Email, m.PhoneNumber, m.IsGranted, m.CreatedAtUtc
                 FROM dbo.MarketingConsent m
                 WHERE m.UserId = u.Id AND m.Channel = @Channel
                 ORDER BY m.Id DESC) c
    WHERE c.IsGranted = 1
      AND (@UserId IS NULL OR u.Id = @UserId)
      AND ((@Channel = N'Email' AND c.Email = u.Email)
        OR (@Channel = N'Sms'
            AND REPLACE(REPLACE(REPLACE(REPLACE(c.PhoneNumber, N' ', N''), N'(', N''), N')', N''), N'-', N'')
              = REPLACE(REPLACE(REPLACE(REPLACE(u.PhoneNumber, N' ', N''), N'(', N''), N')', N''), N'-', N'')));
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
