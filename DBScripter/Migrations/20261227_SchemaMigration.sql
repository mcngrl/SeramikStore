-- =====================================================================
-- 20261227_SchemaMigration.sql
-- Hangi SQL betiğinin bu veritabanında çalıştığını tutan tablo
--
-- * SchemaMigration tablosunu kurar
-- * Bu düzenden ÖNCEKİ 11 betiği, veritabanında bıraktıkları tablo / kolon / prosedürlere
--   bakarak tespit eder; tamamı bulunanları tabloya kaydeder
-- * Sonuçta her betik için durum listesi gösterir:
--     UYGULANMIŞ : betiğin bütün izleri var
--     EKSİK      : hiçbir izi yok -> çalıştırın
--     YARIM      : bir kısmı yok  -> tekrar çalıştırın (betikler tekrar çalıştırılabilir)
--     BELİRSİZ   : veritabanına bakarak anlaşılamıyor
--
-- EKSİK / YARIM olanları LİSTEDEKİ SIRAYLA çalıştırın, sonra bu betiği yeniden çalıştırın.
-- Eski bir betik, sonraki bir betiğin güncellediği prosedürü eski haline döndürebilir;
-- o durumda sonraki betik YARIM görünür, onu da tekrar çalıştırın. Hiç EKSİK / YARIM kalmayınca iş biter.
--
-- Başka hiçbir tabloya ya da prosedüre dokunmaz. İstediğiniz kadar çalıştırabilirsiniz.
-- Kaydı görmek için:  SELECT * FROM dbo.SchemaMigration ORDER BY AppliedAt, ScriptName
-- =====================================================================

SET NOCOUNT ON;
GO

IF OBJECT_ID('dbo.OrderHeader', 'U') IS NULL OR OBJECT_ID('dbo.Product', 'U') IS NULL
BEGIN
    RAISERROR (N'Yanlış veritabanı seçili (OrderHeader / Product tablosu yok). Hiçbir şey yapılmadı.', 16, 1);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('dbo.SchemaMigration', 'U') IS NULL
    CREATE TABLE dbo.SchemaMigration (
        ScriptName NVARCHAR(200) NOT NULL CONSTRAINT PK_SchemaMigration PRIMARY KEY,
        AppliedAt  DATETIME      NOT NULL CONSTRAINT DF_SchemaMigration_AppliedAt DEFAULT (GETDATE()), -- ilk kayıt
        LastRunAt  DATETIME      NOT NULL CONSTRAINT DF_SchemaMigration_LastRunAt DEFAULT (GETDATE()), -- son çalıştırma
        Note       NVARCHAR(200) NULL
    );
GO

DECLARE @Check TABLE (
    ScriptName NVARCHAR(200) NOT NULL,
    Item       NVARCHAR(200) NOT NULL,
    IsFound    BIT           NOT NULL
);

-- Kolonlar
INSERT INTO @Check (ScriptName, Item, IsFound)
SELECT s, t + '.' + c, CASE WHEN COL_LENGTH('dbo.' + t, c) IS NULL THEN 0 ELSE 1 END
FROM (VALUES
    ('20261215_GoogleLogin.sql',                 'User',            'GoogleId'),
    ('20261216_GuestCheckout.sql',               'User',            'IsGuest'),
    ('20261218_MadeToOrder.sql',                 'Product',         'IsReproducible'),
    ('20261218_MadeToOrder.sql',                 'Product',         'MaxMadeToOrderQty'),
    ('20261218_MadeToOrder.sql',                 'Cart',            'IsMadeToOrder'),
    ('20261218_MadeToOrder.sql',                 'OrderDetail',     'IsMadeToOrder'),
    ('20261218_MadeToOrder.sql',                 'OrderDetail',     'ShipLeadDays'),
    ('20261224_CategoryDisplayOrder.sql',        'Category',        'DisplayOrderNo'),
    ('20261226_ProductCategoryDisplayOrder.sql', 'ProductCategory', 'DisplayOrderNo'),
    ('20261226_OrderPaymentMethod.sql',          'OrderHeader',     'PaymentMethod')
) v (s, t, c);

INSERT INTO @Check (ScriptName, Item, IsFound)
VALUES ('20261215_GoogleLogin.sql', 'User.PasswordHash NULL olabilir',
        ISNULL(COLUMNPROPERTY(OBJECT_ID('dbo.User'), 'PasswordHash', 'AllowsNull'), 0));

-- Tablolar
INSERT INTO @Check (ScriptName, Item, IsFound)
SELECT s, t, CASE WHEN OBJECT_ID('dbo.' + t, 'U') IS NULL THEN 0 ELSE 1 END
FROM (VALUES
    ('20261216_GuestCheckout.sql', 'EmailOtp'),
    ('20261218_MadeToOrder.sql',   'FulfillmentSetting'),
    ('20261225_HomeBanner.sql',    'HomeBanner'),
    ('20261225_HomeBanner.sql',    'HomeBannerTranslation')
) v (s, t);

-- Prosedürler: txt doluysa prosedürün içinde o ifade de geçmeli (eski sürümü kalmış olabilir)
INSERT INTO @Check (ScriptName, Item, IsFound)
SELECT s, p + CASE WHEN txt = '' THEN '' ELSE ' (güncel sürümü)' END,
       CASE WHEN OBJECT_ID('dbo.' + p, 'P') IS NULL THEN 0
            WHEN txt = '' THEN 1
            WHEN CHARINDEX(txt, OBJECT_DEFINITION(OBJECT_ID('dbo.' + p, 'P'))) > 0 THEN 1
            ELSE 0 END
FROM (VALUES
    ('20261215_GoogleLogin.sql',                 'sp_User_GetByGoogleId',         ''),
    ('20261215_GoogleLogin.sql',                 'sp_User_LinkGoogle',            ''),
    ('20261215_GoogleLogin.sql',                 'sp_User_Insert',                '@GoogleId'),
    ('20261215_GoogleLogin.sql',                 'sp_User_GetByEmail',            'GoogleId'),
    ('20261216_GuestCheckout.sql',               'sp_User_GetOrCreateGuest',      ''),
    ('20261216_GuestCheckout.sql',               'sp_User_MergeGuestIntoMember',  ''),
    ('20261216_GuestCheckout.sql',               'sp_EmailOtp_Create',            ''),
    ('20261216_GuestCheckout.sql',               'sp_EmailOtp_Verify',            ''),
    ('20261216_GuestCheckout.sql',               'sp_User_GetByEmail',            'IsGuest'),
    ('20261216_GuestCheckout.sql',               'sp_User_IsEmailExists',         'IsGuest'),
    ('20261218_MadeToOrder.sql',                 'sp_Cart_GetById',               'IsMadeToOrder'),
    ('20261218_MadeToOrder.sql',                 'sp_CheckStockMyCardId',         'MADE_TO_ORDER_LIMIT'),
    ('20261218_MadeToOrder.sql',                 'sp_Order_Create',               'IsMadeToOrder'),
    ('20261218_MadeToOrder.sql',                 'sp_Order_GetDetailedInfoById',  'ShipLeadDays'),
    ('20261224_CategoryDisplayOrder.sql',        'sp_Category_Insert',            'DisplayOrderNo'),
    ('20261224_CategoryDisplayOrder.sql',        'sp_Category_Update',            'DisplayOrderNo'),
    ('20261224_CategoryDisplayOrder.sql',        'sp_Category_List',              'DisplayOrderNo'),
    ('20261224_CategoryDisplayOrder.sql',        'sp_Category_PagedList',         'DisplayOrderNo'),
    ('20261224_ProductListForAdmin.sql',         'sp_Product_List',               'IsReproducible'),
    ('20261225_HomeBanner.sql',                  'sp_HomeBanner_List',            ''),
    ('20261225_HomeBanner.sql',                  'sp_HomeBanner_GetById',         ''),
    ('20261225_HomeBanner.sql',                  'sp_HomeBanner_Save',            ''),
    ('20261225_HomeBanner.sql',                  'sp_HomeBannerTranslation_Save', ''),
    ('20261225_HomeBanner.sql',                  'sp_HomeBanner_Delete',          ''),
    ('20261225_HomeBanner.sql',                  'sp_HomeBanner_SetActive',       ''),
    ('20261225_HomeBanner.sql',                  'sp_HomeBanner_UpdateOrder',     ''),
    ('20261226_ProductCategoryDisplayOrder.sql', 'sp_Product_ListForSort',        ''),
    ('20261226_ProductCategoryDisplayOrder.sql', 'sp_Product_SaveSort',           ''),
    ('20261226_ProductCategoryDisplayOrder.sql', 'sp_Product_SaveCategories',     'DisplayOrderNo'),
    ('20261226_ProductCategoryDisplayOrder.sql', 'sp_Product_ListForHomePage',    'pc.DisplayOrderNo'),
    ('20261226_OrderPaymentMethod.sql',          'sp_Order_Create',               '@PaymentMethod'),
    ('20261226_OrderPaymentMethod.sql',          'sp_Order_GetDetailedInfoById',  'PaymentMethod'),
    ('20261226_OrderPaymentMethodForAdmin.sql',  'sp_Order_ListAll',              'PaymentMethod'),
    ('20261226_OrderPaymentMethodForAdmin.sql',  'sp_Order_GetDetailedInfoById',  'op.Status'),
    ('20261226_AccountSecurity.sql',             'sp_UserAddress_Update',         'AND UserId = @UserId'),
    ('20261226_AccountSecurity.sql',             'sp_User_Update',                'Eski adrese giden kodla'),
    ('20261226_AccountSecurity.sql',             'sp_User_LinkGoogle',            'PasswordHash'),
    ('20261226_AccountSecurity.sql',             'sp_User_ResetPassword',         'RememberMeToken')
) v (s, p, txt);

-- Yalnızca veri ekleyen betik: banner sonradan panelden silinmiş olabilir, yoksa "BELİRSİZ"
DECLARE @HasBanner BIT = 0;
IF OBJECT_ID('dbo.HomeBanner', 'U') IS NOT NULL
    EXEC sp_executesql
        N'IF EXISTS (SELECT 1 FROM dbo.HomeBanner WHERE ImagePath = N''/images/banner/yeni2027.webp'') SET @x = 1',
        N'@x BIT OUTPUT', @x = @HasBanner OUTPUT;
INSERT INTO @Check VALUES ('20261225_HomeBanner_Yeni2027.sql', 'yeni2027 banner kaydı', @HasBanner);

DECLARE @Result TABLE (ScriptName NVARCHAR(200) PRIMARY KEY, Status NVARCHAR(20) NOT NULL, Missing NVARCHAR(MAX) NULL);
INSERT INTO @Result (ScriptName, Status, Missing)
SELECT c.ScriptName,
       CASE WHEN MIN(CAST(c.IsFound AS INT)) = 1 THEN N'UYGULANMIŞ'
            WHEN c.ScriptName = '20261225_HomeBanner_Yeni2027.sql' THEN N'BELİRSİZ'
            WHEN MAX(CAST(c.IsFound AS INT)) = 0 THEN N'EKSİK'
            ELSE N'YARIM' END,
       STUFF((SELECT ', ' + m.Item FROM @Check m
              WHERE m.ScriptName = c.ScriptName AND m.IsFound = 0
              FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '')
FROM @Check c
GROUP BY c.ScriptName;

INSERT INTO dbo.SchemaMigration (ScriptName, Note)
SELECT r.ScriptName, N'Sonradan tespit edildi; gerçek çalıştırma tarihi bilinmiyor'
FROM @Result r
WHERE r.Status = N'UYGULANMIŞ'
  AND NOT EXISTS (SELECT 1 FROM dbo.SchemaMigration s WHERE s.ScriptName = r.ScriptName);

UPDATE dbo.SchemaMigration SET LastRunAt = GETDATE() WHERE ScriptName = '20261227_SchemaMigration.sql';
IF @@ROWCOUNT = 0
    INSERT INTO dbo.SchemaMigration (ScriptName) VALUES ('20261227_SchemaMigration.sql');

SELECT DB_NAME() AS Veritabani, ScriptName AS Betik, Status AS Durum, Missing AS Eksikler
FROM @Result
ORDER BY ScriptName;
GO

SET NOEXEC OFF;
GO
