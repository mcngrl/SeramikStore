-- =====================================================================
-- YYYYMMDD_KisaAd.sql
-- (Bir cümleyle: bu betik ne yapıyor?)
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
--
-- ŞABLON KULLANIMI
--  1) Bu dosyayı YYYYMMDD_KisaAd.sql adıyla kopyalayın.
--  2) Aşağıdaki @ScriptName değerini dosya adıyla birebir aynı yapın.
--  3) Değişiklikleri işaretli bölüme yazın. Her GO'dan sonra "KONTROL" bloğunu tekrarlayın.
--  4) Bilerek hata vermek için THROW kullanın; RAISERROR betiği durdurmaz, hatalı betik kaydedilir.
--     Bölümlerin içinde ayrıca BEGIN TRAN / COMMIT / ROLLBACK kullanmayın.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'YYYYMMDD_KisaAd.sql';

IF OBJECT_ID('tempdb..#Migration') IS NOT NULL DROP TABLE #Migration;
CREATE TABLE #Migration (ScriptName NVARCHAR(200) NOT NULL, IsDone BIT NOT NULL);
INSERT INTO #Migration VALUES (@ScriptName, 0);

IF @ScriptName LIKE N'YYYYMMDD%'
    THROW 50001, N'Şablon doğrudan çalıştırılamaz: @ScriptName değerini dosya adıyla değiştirin.', 1;
IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    THROW 50002, N'SchemaMigration tablosu yok. Doğru veritabanında mısınız? Önce 20261227_SchemaMigration.sql çalıştırılmalı.', 1;

-- Başka bir betiğe bağlıysa açın:
-- IF NOT EXISTS (SELECT 1 FROM dbo.SchemaMigration WHERE ScriptName = N'YYYYMMDD_OncekiBetik.sql')
--     THROW 50003, N'Önce YYYYMMDD_OncekiBetik.sql çalıştırılmalı.', 1;

BEGIN TRANSACTION;
GO
-- KONTROL (her GO'dan sonra aynen tekrarlanır)
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- ============================ DEĞİŞİKLİKLER ==========================

-- Örnek kolon:
-- IF COL_LENGTH('dbo.Tablo', 'Kolon') IS NULL
--     ALTER TABLE dbo.Tablo ADD Kolon INT NULL;
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Örnek prosedür (kendi GO bölümünde ilk komut olmalı):
-- CREATE OR ALTER PROCEDURE dbo.sp_Ornek AS BEGIN SET NOCOUNT ON; SELECT 1; END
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
