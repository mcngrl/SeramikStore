-- =====================================================================
-- 20261225_HomeBanner_Yeni2027.sql
-- "Yeni Yılın En Sıcak Hâli" banner'ı (commit e713304'te koddaki sabit listeye eklenmişti;
-- banner'lar artık veritabanından geldiği için buraya taşındı).
--
-- * Listenin en başına eklenir, diğer banner'lar bir sıra aşağı kayar.
-- * Sadece Türkçe metin eklenir; diğer diller admin panelinden girilebilir
--   (girilmezse sitede Türkçe gösterilir).
--
-- 20261225_HomeBanner.sql'den SONRA çalıştırın. Tekrar çalıştırılabilir (idempotent).
-- =====================================================================

SET NOCOUNT ON;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.HomeBanner WHERE ImagePath = N'/images/banner/yeni2027.webp')
BEGIN
    BEGIN TRANSACTION;

    UPDATE dbo.HomeBanner SET DisplayOrder = DisplayOrder + 1;

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive)
    VALUES (N'/images/banner/yeni2027.webp', 0, 1);

    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description)
    VALUES (SCOPE_IDENTITY(), 'tr', N'Yeni Yılın En Sıcak Hâli',
            N'Yeni başlangıçlara, sıcacık anlara ve unutulmaz küçük mutluluklara...');

    COMMIT TRANSACTION;
END
GO
