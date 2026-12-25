-- =====================================================================
-- 20261225_HomeBanner.sql
-- Ana sayfa banner'ları (carousel) admin panelinden yönetilir.
--
-- * HomeBanner            : resim (masaüstü / mobil), link, sıra, aktif, yayın tarihleri
-- * HomeBannerTranslation : dil başına başlık, açıklama, buton metni (CultureCode: tr, en, bg ...)
--                           Bir dilde kayıt yoksa sitede Türkçe (tr) metin gösterilir.
-- * Seed: kodda sabit duran mevcut 10 banner, resx'teki tr / en / bg çevirileriyle aktarılır
--         (tablo boşsa; tekrar çalıştırıldığında kopya oluşmaz).
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- Script çalışmadan kod yayınlanırsa ana sayfa banner'sız açılır, hata vermez.
-- =====================================================================

SET NOCOUNT ON;
GO

-- ---------------------------------------------------------------------
-- 1) Tablolar
-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.HomeBanner', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.HomeBanner (
        Id              INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_HomeBanner PRIMARY KEY,
        ImagePath       NVARCHAR(300) NOT NULL,
        MobileImagePath NVARCHAR(300) NULL,
        LinkUrl         NVARCHAR(500) NULL,
        DisplayOrder    INT      NOT NULL CONSTRAINT DF_HomeBanner_DisplayOrder DEFAULT (0),
        IsActive        BIT      NOT NULL CONSTRAINT DF_HomeBanner_IsActive DEFAULT (1),
        StartDate       DATETIME NULL,
        EndDate         DATETIME NULL,
        CreatedAt       DATETIME NOT NULL CONSTRAINT DF_HomeBanner_CreatedAt DEFAULT (GETDATE()),
        UpdatedAt       DATETIME NOT NULL CONSTRAINT DF_HomeBanner_UpdatedAt DEFAULT (GETDATE()),
        UpdatedByUserId INT      NULL,
        CONSTRAINT CK_HomeBanner_DateRange CHECK (StartDate IS NULL OR EndDate IS NULL OR StartDate <= EndDate)
    );
END
GO

IF OBJECT_ID('dbo.HomeBannerTranslation', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.HomeBannerTranslation (
        HomeBannerId INT           NOT NULL,
        CultureCode  VARCHAR(10)   NOT NULL,
        Title        NVARCHAR(200) NOT NULL,
        Description  NVARCHAR(500) NULL,
        ButtonText   NVARCHAR(100) NULL,
        CONSTRAINT PK_HomeBannerTranslation PRIMARY KEY (HomeBannerId, CultureCode),
        CONSTRAINT FK_HomeBannerTranslation_HomeBanner FOREIGN KEY (HomeBannerId)
            REFERENCES dbo.HomeBanner (Id) ON DELETE CASCADE
    );
END
GO

-- ---------------------------------------------------------------------
-- 2) Stored procedure'ler
-- ---------------------------------------------------------------------

-- Liste: 1. sonuç banner'lar, 2. sonuç çeviriler. @ActiveOnly = 1 ise sadece aktifler
-- (yayın tarihi kontrolü uygulamada yapılır; sonuç önbelleğe alındığı için).
CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_List
    @ActiveOnly BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, ImagePath, MobileImagePath, LinkUrl, DisplayOrder, IsActive,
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

CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_GetById
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, ImagePath, MobileImagePath, LinkUrl, DisplayOrder, IsActive,
           StartDate, EndDate, CreatedAt, UpdatedAt, UpdatedByUserId
    FROM dbo.HomeBanner
    WHERE Id = @Id;

    SELECT HomeBannerId, CultureCode, Title, Description, ButtonText
    FROM dbo.HomeBannerTranslation
    WHERE HomeBannerId = @Id;
END
GO

-- @Id = 0 ise yeni kayıt (sona eklenir). Kaydın Id'sini döner.
CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_Save
    @Id              INT,
    @ImagePath       NVARCHAR(300),
    @MobileImagePath NVARCHAR(300) = NULL,
    @LinkUrl         NVARCHAR(500) = NULL,
    @IsActive        BIT,
    @StartDate       DATETIME = NULL,
    @EndDate         DATETIME = NULL,
    @UserId          INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Id = 0
    BEGIN
        INSERT INTO dbo.HomeBanner (ImagePath, MobileImagePath, LinkUrl, DisplayOrder, IsActive,
                                    StartDate, EndDate, CreatedAt, UpdatedAt, UpdatedByUserId)
        VALUES (@ImagePath, @MobileImagePath, @LinkUrl,
                ISNULL((SELECT MAX(DisplayOrder) + 1 FROM dbo.HomeBanner), 0),
                @IsActive, @StartDate, @EndDate, GETDATE(), GETDATE(), @UserId);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
        RETURN;
    END

    UPDATE dbo.HomeBanner
    SET ImagePath       = @ImagePath,
        MobileImagePath = @MobileImagePath,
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

-- Başlık boşsa o dilin çevirisi silinir (sitede Türkçe gösterilir).
CREATE OR ALTER PROCEDURE dbo.sp_HomeBannerTranslation_Save
    @HomeBannerId INT,
    @CultureCode  VARCHAR(10),
    @Title        NVARCHAR(200) = NULL,
    @Description  NVARCHAR(500) = NULL,
    @ButtonText   NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@Title)), '') IS NULL
    BEGIN
        DELETE FROM dbo.HomeBannerTranslation
        WHERE HomeBannerId = @HomeBannerId AND CultureCode = @CultureCode;
        RETURN;
    END

    UPDATE dbo.HomeBannerTranslation
    SET Title = @Title, Description = @Description, ButtonText = @ButtonText
    WHERE HomeBannerId = @HomeBannerId AND CultureCode = @CultureCode;

    IF @@ROWCOUNT = 0
        INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description, ButtonText)
        VALUES (@HomeBannerId, @CultureCode, @Title, @Description, @ButtonText);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_Delete
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.HomeBanner WHERE Id = @Id; -- çeviriler CASCADE ile silinir
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_SetActive
    @Id       INT,
    @IsActive BIT,
    @UserId   INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.HomeBanner
    SET IsActive = @IsActive, UpdatedAt = GETDATE(), UpdatedByUserId = @UserId
    WHERE Id = @Id;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_HomeBanner_UpdateOrder
    @Id           INT,
    @DisplayOrder INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.HomeBanner SET DisplayOrder = @DisplayOrder WHERE Id = @Id;
END
GO

-- ---------------------------------------------------------------------
-- 3) Seed: koddaki mevcut 10 banner (sadece tablo boşsa)
-- ---------------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.HomeBanner)
BEGIN
    DECLARE @Id INT;
    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/sunumluk.webp', 0, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'El Yapımı Stoneware Ürünler', N'Şimdi keşfedin, özel tasarımlar sizi bekliyor');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Handmade Stoneware Products', N'Discover now, unique designs are waiting for you');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Ръчно изработени каменни изделия', N'Открийте сега, уникални дизайни ви очакват');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/sunumluk2.webp', 1, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'Her Parça Bir Hikaye', N'El işçiliği ile üretilen benzersiz stoneware koleksiyonu');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Every Piece Tells a Story', N'A unique stoneware collection crafted by hand');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Всяко парче разказва история', N'Уникална колекция от каменни изделия, изработени на ръка');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/limonluk.webp', 2, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'Her Damlasında El Emeği', N'El yapımı seramik limon sıkacağıyla doğallığı ve işlevselliği mutfağınıza taşıyın.');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/zeytin.webp', 3, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'Her Parça Eşsizdir', N'El yapımı olduğu için her ürün kendine özgü bir karakter taşır');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Each Piece is Unique', N'Every product has its own unique character as it is handmade');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Всяко изделие е уникално', N'Всеки продукт има собствен характер, тъй като е ръчно изработен');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/denizati.webp', 4, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'Sofranıza Değer Katın', N'Özgün tasarımlar ile fark yaratan sunumlar');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Add Value to Your Table', N'Make a difference with unique designs');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Добавете стойност към трапезата си', N'Открояващи се презентации с оригинални дизайни');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/kabuk2.webp', 5, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'Doğadan İlham Alan Tasarımlar', N'Doğal dokular ve formlar ile tasarlanmış özel stoneware ürünler');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Nature-Inspired Designs', N'Natural textures and forms used to design unique stoneware products');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Дизайни, вдъхновени от природата', N'Специални stoneware продукти, създадени с естествени текстури и форми  ');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/kopekli.webp', 6, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'El İşçiliğinin Zarafeti', N'Her biri ustalıkla elde şekillendirilen benzersiz parçalar');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Elegance of Handcraft', N'Each piece is uniquely shaped by skilled craftsmanship');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Елегантност на ръчната изработка  ', N'Всяко изделие е уникално оформено с майсторство  ');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/mavikuyruk.webp', 7, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'Minimal ve Şık', N'Sade tasarım anlayışıyla modern sofralara uyum sağlar');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Minimal and Stylish', N'Fits modern tables with a simple design approach');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Минималистичен и стилен  ', N'Подходящ за модерни маси със семпъл дизайн  ');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/salyangoz.webp', 8, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'Dayanıklılık ve Estetik', N'Yüksek ısıda üretilen uzun ömürlü stoneware ürünler');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Durability and Aesthetics', N'Long-lasting stoneware products fired at high temperatures');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Издръжливост и естетика  ', N'Дълготрайни stoneware продукти, изпечени при висока температура  ');

    INSERT INTO dbo.HomeBanner (ImagePath, DisplayOrder, IsActive) VALUES (N'/images/banner/yengec.webp', 9, 1);
    SET @Id = SCOPE_IDENTITY();
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'tr', N'Günlük Kullanıma Uygun', N'Hem şık hem pratik ürünlerle her gün keyifli kullanım');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'en', N'Suitable for Daily Use', N'Stylish and practical products for everyday enjoyment');
    INSERT INTO dbo.HomeBannerTranslation (HomeBannerId, CultureCode, Title, Description) VALUES (@Id, 'bg', N'Подходящ за ежедневна употреба  ', N'Стилни и практични продукти за всекидневна употреба');

END
GO