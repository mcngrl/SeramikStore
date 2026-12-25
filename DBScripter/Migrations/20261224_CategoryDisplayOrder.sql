-- =====================================================================
-- 20261224_CategoryDisplayOrder.sql
-- Kategori gösterim sırası
--
-- * Category.DisplayOrderNo : menülerde / listelerde gösterim sırası (küçük önce)
-- * Mevcut kategoriler bugünkü sıralarıyla (Id) 1, 2, 3 ... olarak numaralanır
-- * sp_Category_List / PagedList DisplayOrderNo'ya göre sıralar
-- * sp_Category_Insert / Update yeni parametreyi isteğe bağlı alır
--   (NULL gelirse: insert'te sona eklenir, update'te mevcut değer korunur)
--
-- Tekrar çalıştırılabilir (idempotent). Kod yayınlanmadan ÖNCE çalıştırın.
-- =====================================================================

SET NOCOUNT ON;
GO

-- ---------------------------------------------------------------------
-- 1) Kolon
-- ---------------------------------------------------------------------
IF COL_LENGTH('dbo.Category', 'DisplayOrderNo') IS NULL
BEGIN
    ALTER TABLE dbo.Category ADD DisplayOrderNo INT NOT NULL
        CONSTRAINT DF_Category_DisplayOrderNo DEFAULT (0);

    -- Mevcut kayıtları bugünkü sıralarıyla numaralandır
    EXEC('
        ;WITH x AS (SELECT DisplayOrderNo, ROW_NUMBER() OVER (ORDER BY Id) AS rn FROM dbo.Category)
        UPDATE x SET DisplayOrderNo = rn;
    ');
END
GO

-- ---------------------------------------------------------------------
-- 2) SP'ler
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE [dbo].[sp_Category_Insert]
    @Name nvarchar(50),
    @DisplayOrderNo int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @DisplayOrderNo IS NULL
        SELECT @DisplayOrderNo = ISNULL(MAX(DisplayOrderNo), 0) + 1
        FROM [dbo].[Category]
        WHERE IsActive = 1;

    INSERT INTO [dbo].[Category]
    ([Name], [IsActive], [DisplayOrderNo])
    VALUES
    (@Name, 1, @DisplayOrderNo);

    SELECT SCOPE_IDENTITY() AS NewId;
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Category_Update]
    @Id int,
    @Name nvarchar(50),
    @DisplayOrderNo int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Category]
    SET
        [Name]           = @Name,
        [DisplayOrderNo] = ISNULL(@DisplayOrderNo, [DisplayOrderNo])
    WHERE [Id] = @Id;
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Category_List]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM [dbo].[Category]
    WHERE IsActive = 1
    ORDER BY [DisplayOrderNo], [Name]
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_Category_PagedList]
    @Page INT,
    @PageSize INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM [dbo].[Category]
    WHERE IsActive = 1
    ORDER BY [DisplayOrderNo], [Name]
    OFFSET (@Page - 1) * @PageSize ROWS
    FETCH NEXT @PageSize ROWS ONLY;

    SELECT COUNT(1) AS TotalCount
    FROM [dbo].[Category]
    WHERE IsActive = 1
END
GO

PRINT '20261224_CategoryDisplayOrder.sql tamamlandı.';
GO
