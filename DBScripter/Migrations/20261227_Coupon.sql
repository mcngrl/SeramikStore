-- =====================================================================
-- 20261227_Coupon.sql
-- İndirim kuponları: kupon partileri (CouponBatch), tek kullanımlık kodlar (Coupon)
-- ve yönetici ekranının kullandığı prosedürler
--
-- Yalnızca yeni nesneler ekler. Tekrar çalıştırılabilir. Kod yayınlanmadan ÖNCE çalıştırın.
-- Hata olursa HİÇBİR değişiklik kalmaz ve SchemaMigration'a kaydedilmez.
-- =====================================================================

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @ScriptName NVARCHAR(200) = N'20261227_Coupon.sql';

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

IF OBJECT_ID('dbo.CouponBatch', 'U') IS NULL
    CREATE TABLE dbo.CouponBatch (
        Id              INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CouponBatch PRIMARY KEY,
        Name            NVARCHAR(100) NOT NULL,
        DiscountPercent INT           NOT NULL CONSTRAINT CK_CouponBatch_DiscountPercent CHECK (DiscountPercent BETWEEN 1 AND 90),
        ValidUntil      DATE          NOT NULL, -- bu gün dahil geçerli
        CreatedAt       DATETIME      NOT NULL CONSTRAINT DF_CouponBatch_CreatedAt DEFAULT (GETDATE()),
        CreatedByUserId INT           NOT NULL
    );

IF OBJECT_ID('dbo.Coupon', 'U') IS NULL
    CREATE TABLE dbo.Coupon (
        Id           INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Coupon PRIMARY KEY,
        BatchId      INT      NOT NULL CONSTRAINT FK_Coupon_CouponBatch REFERENCES dbo.CouponBatch (Id),
        Code         CHAR(6)  NOT NULL CONSTRAINT UX_Coupon_Code UNIQUE,
        IsCancelled  BIT      NOT NULL CONSTRAINT DF_Coupon_IsCancelled DEFAULT (0),
        -- Kupon bir siparişte kullanılınca dolar (sepette kullanım adımında)
        OrderId      INT      NULL,
        UsedByUserId INT      NULL,
        UsedAt       DATETIME NULL
    );
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Coupon_BatchId' AND object_id = OBJECT_ID('dbo.Coupon'))
    CREATE INDEX IX_Coupon_BatchId ON dbo.Coupon (BatchId);
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_CouponBatch_Create
    @Name NVARCHAR(100),
    @DiscountPercent INT,
    @ValidUntil DATE,
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.CouponBatch (Name, DiscountPercent, ValidUntil, CreatedByUserId)
    VALUES (@Name, @DiscountPercent, @ValidUntil, @UserId);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- @Codes: 6 karakterlik kodların art arda eklenmiş hali. Daha önce üretilmiş kodlar atlanır,
-- eklenen kod sayısı döner (eksik kalanı servis yeni kodlarla tamamlar).
CREATE OR ALTER PROCEDURE dbo.sp_Coupon_AddCodes
    @BatchId INT,
    @Codes VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH n AS (
        SELECT TOP (LEN(@Codes) / 6) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS i
        FROM sys.all_columns a CROSS JOIN sys.all_columns b
    )
    INSERT INTO dbo.Coupon (BatchId, Code)
    SELECT DISTINCT @BatchId, SUBSTRING(@Codes, n.i * 6 + 1, 6)
    FROM n
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Coupon c WHERE c.Code = SUBSTRING(@Codes, n.i * 6 + 1, 6));

    SELECT @@ROWCOUNT AS InsertedCount;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- @Id NULL ise bütün partiler
CREATE OR ALTER PROCEDURE dbo.sp_CouponBatch_List
    @Id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT b.Id, b.Name, b.DiscountPercent, b.ValidUntil, b.CreatedAt,
           COUNT(c.Id) AS TotalCount,
           COUNT(c.OrderId) AS UsedCount,
           ISNULL(SUM(CASE WHEN c.IsCancelled = 1 AND c.OrderId IS NULL THEN 1 ELSE 0 END), 0) AS CancelledCount
    FROM dbo.CouponBatch b
    LEFT JOIN dbo.Coupon c ON c.BatchId = b.Id
    WHERE @Id IS NULL OR b.Id = @Id
    GROUP BY b.Id, b.Name, b.DiscountPercent, b.ValidUntil, b.CreatedAt
    ORDER BY b.Id DESC;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Coupon_ListByBatch
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Id, Code, IsCancelled, OrderId, UsedAt
    FROM dbo.Coupon
    WHERE BatchId = @BatchId
    ORDER BY Id;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

-- Kullanılmış kupon iptal edilemez. Değişen satır sayısı döner.
CREATE OR ALTER PROCEDURE dbo.sp_Coupon_SetCancelled
    @Id INT,
    @BatchId INT,
    @IsCancelled BIT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Coupon
    SET IsCancelled = @IsCancelled
    WHERE Id = @Id AND BatchId = @BatchId AND OrderId IS NULL;

    SELECT @@ROWCOUNT AS AffectedCount;
END
GO
-- KONTROL
IF @@ERROR <> 0 AND @@TRANCOUNT > 0 ROLLBACK;
IF @@TRANCOUNT = 0 SET NOEXEC ON;
GO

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
