-- =====================================================================
-- Aşama 2: Doğrulamalı "üye olmadan devam et" (misafir sipariş)
--
-- 1) User.IsGuest: misafir kaydı. Şifresi yoktur, e-postayla yapılan
--    aramalarda (giriş, kayıt, şifremi unuttum, Google) görünmez -> giriş yapamaz.
-- 2) EmailOtp: 6 haneli tek kullanımlık kodlar (hash'li saklanır).
-- 3) sp_User_GetOrCreateGuest: kod doğrulandıktan sonra misafir kaydı açar/bulur.
-- 4) sp_User_MergeGuestIntoMember: aynı e-postayı doğrulayan üyeye misafir
--    siparişlerini/adreslerini taşır.
-- Ön koşul: 20261215_GoogleLogin.sql çalıştırılmış olmalı.
-- Script tekrar çalıştırılabilir (idempotent).
-- =====================================================================

IF COL_LENGTH('dbo.User', 'IsGuest') IS NULL
    ALTER TABLE [dbo].[User] ADD [IsGuest] BIT NOT NULL
        CONSTRAINT [DF_User_IsGuest] DEFAULT (0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_User_Email' AND object_id = OBJECT_ID('dbo.User'))
    CREATE NONCLUSTERED INDEX [IX_User_Email] ON [dbo].[User] ([Email]) INCLUDE ([IsGuest], [IsActive]);
GO

-- ---------------------------------------------------------------------
IF OBJECT_ID('dbo.EmailOtp', 'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[EmailOtp] (
        [Id]           INT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_EmailOtp] PRIMARY KEY,
        [Email]        NVARCHAR(100) NOT NULL,
        [Purpose]      NVARCHAR(30)  NOT NULL,      -- 'GuestCheckout'
        [CodeHash]     NVARCHAR(100) NOT NULL,      -- SHA256(email:kod), düz kod saklanmaz
        [ExpiresAt]    DATETIME NOT NULL,           -- UTC
        [AttemptCount] INT NOT NULL CONSTRAINT [DF_EmailOtp_AttemptCount] DEFAULT (0),
        [IsUsed]       BIT NOT NULL CONSTRAINT [DF_EmailOtp_IsUsed] DEFAULT (0),
        [CreatedAt]    DATETIME NOT NULL,           -- UTC
        [RequestIp]    NVARCHAR(100) NULL
    );
    CREATE NONCLUSTERED INDEX [IX_EmailOtp_Email] ON [dbo].[EmailOtp] ([Email], [Purpose], [CreatedAt]);
    CREATE NONCLUSTERED INDEX [IX_EmailOtp_Ip] ON [dbo].[EmailOtp] ([RequestIp], [CreatedAt]);
END
GO

-- =====================================================================
-- Kullanıcı okuyan SP'ler: IsGuest döndürür.
-- GetByEmail ve IsEmailExists misafirleri HARİÇ tutar (misafir = giriş yapamaz,
-- aynı e-postayla üye olmayı engellemez).
-- =====================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_User_GetByEmail]
    @Email NVARCHAR(100)
AS
BEGIN
    SELECT t1.Id,
	t1.FirstName,
	t1.LastName,
	(t1.FirstName + ' ' + t1.LastName) AS FullName,
    (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
	Email,PasswordHash,PhoneNumber,BirthDate,IsActive,t1.RoleId, t2.Name RoleName,
    t1.IsEmailConfirmed,
	t1.EmailConfirmCode,
	t1.EmailConfirmCodeExpire,
	ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
	t1.EmailConfirmLastSentAt,
	t1.ResetPasswordToken,
	t1.ResetPasswordTokenExpire,
    t1.RememberMeToken,
	t1.RememberMeExpire,
	t1.GoogleId,
	t1.IsGuest
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE Email = @Email
    AND IsActive = 1
    AND IsGuest = 0
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_User_IsEmailExists]
    @Email NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM [User]
        WHERE Email = @Email
        AND IsActive = 1
        AND IsGuest = 0
    )
        SELECT 1;
    ELSE
        SELECT 0;
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_User_GetById]
    @Id INT
AS
BEGIN
    SELECT t1.Id,FirstName,LastName,
	(t1.FirstName + ' ' + t1.LastName) AS FullName,
    (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
	Email,PasswordHash,PhoneNumber,BirthDate,IsActive,t1.RoleId, t2.Name RoleName,
    t1.IsEmailConfirmed,
	t1.EmailConfirmCode,
	t1.EmailConfirmCodeExpire,
	ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
	t1.EmailConfirmLastSentAt,
	t1.ResetPasswordToken,
	t1.ResetPasswordTokenExpire,
    t1.RememberMeToken, t1.RememberMeExpire,
	t1.GoogleId,
	t1.IsGuest
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE t1.Id = @Id
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_User_GetByRememberMeToken]
    @Token NVARCHAR(200)
AS
BEGIN
    SELECT t1.Id,FirstName,LastName,
	(t1.FirstName + ' ' + t1.LastName) AS FullName,
    (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
	Email,PasswordHash,PhoneNumber,BirthDate,IsActive,t1.RoleId, t2.Name RoleName,
    t1.IsEmailConfirmed,
	t1.EmailConfirmCode,
	t1.EmailConfirmCodeExpire,
	ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
	t1.EmailConfirmLastSentAt,
	t1.ResetPasswordToken,
	t1.ResetPasswordTokenExpire,
    t1.RememberMeToken, t1.RememberMeExpire,
	t1.GoogleId,
	t1.IsGuest
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE RememberMeToken = @Token
    AND IsActive = 1
    AND IsGuest = 0
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_User_GetByGoogleId]
    @GoogleId NVARCHAR(100)
AS
BEGIN
    SELECT t1.Id,FirstName,LastName,
	(t1.FirstName + ' ' + t1.LastName) AS FullName,
    (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
	Email,PasswordHash,PhoneNumber,BirthDate,IsActive,t1.RoleId, t2.Name RoleName,
    t1.IsEmailConfirmed,
	t1.EmailConfirmCode,
	t1.EmailConfirmCodeExpire,
	ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
	t1.EmailConfirmLastSentAt,
	t1.ResetPasswordToken,
	t1.ResetPasswordTokenExpire,
    t1.RememberMeToken, t1.RememberMeExpire,
	t1.GoogleId,
	t1.IsGuest
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE t1.GoogleId = @GoogleId
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_User_List]
AS
BEGIN
    SELECT
        t1.Id,
        FirstName,
        LastName,
		(t1.FirstName + ' ' + t1.LastName) AS FullName,
        (LEFT(t1.FirstName,1) + LEFT(t1.LastName,1)) AS Avatar,
        Email,
        PhoneNumber,
        BirthDate,
        IsActive,t1.RoleId, t2.Name RoleName,
        t1.IsEmailConfirmed,
		t1.EmailConfirmCode,
		t1.EmailConfirmCodeExpire,
		ISNULL(t1.EmailConfirmAttemptCount,0) AS EmailConfirmAttemptCount,
		t1.EmailConfirmLastSentAt,
		t1.ResetPasswordToken,
		t1.ResetPasswordTokenExpire,
        t1.RememberMeToken, t1.RememberMeExpire,
		t1.PasswordHash,
		t1.GoogleId,
		t1.IsGuest
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    ORDER BY t1.Id DESC
END
GO

-- =====================================================================
-- Misafir kaydı: e-posta kodla doğrulandıktan sonra çağrılır.
-- Aynı e-postanın aktif misafir kaydı varsa onu döndürür (önceki
-- siparişleri ve adresleri görünsün), yoksa yenisini açar.
-- =====================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_User_GetOrCreateGuest]
    @Email NVARCHAR(100),
    @Ip NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Id INT;

    BEGIN TRAN;

    SELECT TOP 1 @Id = Id
    FROM [User] WITH (UPDLOCK, HOLDLOCK)
    WHERE Email = @Email AND IsGuest = 1 AND IsActive = 1
    ORDER BY Id DESC;

    IF @Id IS NULL
    BEGIN
        INSERT INTO [User]
        (FirstName, LastName, Email, PasswordHash, PhoneNumber, BirthDate, IsActive,
         RoleId, AcceptMembershipAgreement, AcceptKvkk, AgreementAcceptedAt, AgreementAcceptedIp,
         IsEmailConfirmed, EmailConfirmAttemptCount, IsGuest)
        VALUES
        (N'Misafir', N'', @Email, NULL, NULL, NULL, 1,
         2, 0, 0, GETDATE(), @Ip,
         1, 0, 1);

        SET @Id = SCOPE_IDENTITY();
    END

    COMMIT;

    SELECT @Id AS Id;
END
GO

-- =====================================================================
-- Misafir verilerini aynı e-postayı DOĞRULAMIŞ üyeye taşır.
-- Güvenli: misafir e-postayı kodla, üye de e-postayı (kod/Google ile)
-- doğruladığı için ikisi aynı kişidir.
-- Taşınanlar: siparişler, sipariş adresleri, iadeler, adres defteri, sepet.
-- Misafir kaydı pasife alınır. Dönen değer: taşınan sipariş sayısı.
-- =====================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_User_MergeGuestIntoMember]
    @Email NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @MemberId INT;

    SELECT TOP 1 @MemberId = Id
    FROM [User]
    WHERE Email = @Email AND IsGuest = 0 AND IsActive = 1 AND IsEmailConfirmed = 1
    ORDER BY Id;

    IF @MemberId IS NULL
    BEGIN
        SELECT 0 AS MovedOrderCount;
        RETURN;
    END

    DECLARE @Guests TABLE (Id INT PRIMARY KEY);
    INSERT INTO @Guests (Id)
    SELECT Id FROM [User] WHERE Email = @Email AND IsGuest = 1 AND IsActive = 1;

    IF NOT EXISTS (SELECT 1 FROM @Guests)
    BEGIN
        SELECT 0 AS MovedOrderCount;
        RETURN;
    END

    DECLARE @Moved INT;

    BEGIN TRAN;

    UPDATE [OrderHeader]  SET UserId = @MemberId WHERE UserId IN (SELECT Id FROM @Guests);
    SET @Moved = @@ROWCOUNT;

    UPDATE [OrderAddress] SET UserId = @MemberId WHERE UserId IN (SELECT Id FROM @Guests);
    UPDATE [ReturnHeader] SET UserId = @MemberId WHERE UserId IN (SELECT Id FROM @Guests);
    UPDATE [Cart]         SET UserId = @MemberId WHERE UserId IN (SELECT Id FROM @Guests);

    -- Üyenin varsayılan adresi varsa taşınan adresler varsayılan olmasın
    UPDATE [UserAddress]
    SET UserId = @MemberId,
        IsDefault = CASE WHEN EXISTS (SELECT 1 FROM [UserAddress] WHERE UserId = @MemberId AND IsDefault = 1)
                         THEN 0 ELSE IsDefault END
    WHERE UserId IN (SELECT Id FROM @Guests);

    UPDATE [User] SET IsActive = 0 WHERE Id IN (SELECT Id FROM @Guests);

    COMMIT;

    SELECT @Moved AS MovedOrderCount;
END
GO

-- =====================================================================
-- Kod oluşturma. Sınırlar parametreyle gelir (kod tarafında sabit).
-- Result: 1 = oluşturuldu
--         2 = çok sık istendi (WaitSeconds kadar bekle)
--         3 = bu e-posta için saatlik sınır doldu
--         4 = bu IP için saatlik sınır doldu
-- Yeni kod üretilince aynı e-postanın eski kodları geçersiz olur.
-- =====================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmailOtp_Create]
    @Email NVARCHAR(100),
    @Purpose NVARCHAR(30),
    @CodeHash NVARCHAR(100),
    @ExpiresAt DATETIME,
    @Now DATETIME,
    @Ip NVARCHAR(100),
    @CooldownSeconds INT,
    @MaxPerEmailPerHour INT,
    @MaxPerIpPerHour INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Last DATETIME;

    BEGIN TRAN;

    SELECT @Last = MAX(CreatedAt)
    FROM [EmailOtp] WITH (UPDLOCK, HOLDLOCK)
    WHERE Email = @Email AND Purpose = @Purpose;

    IF @Last IS NOT NULL AND DATEADD(SECOND, @CooldownSeconds, @Last) > @Now
    BEGIN
        COMMIT;
        SELECT 2 AS Result, DATEDIFF(SECOND, @Now, DATEADD(SECOND, @CooldownSeconds, @Last)) AS WaitSeconds;
        RETURN;
    END

    IF (SELECT COUNT(*) FROM [EmailOtp]
        WHERE Email = @Email AND Purpose = @Purpose AND CreatedAt > DATEADD(HOUR, -1, @Now)) >= @MaxPerEmailPerHour
    BEGIN
        COMMIT;
        SELECT 3 AS Result, 0 AS WaitSeconds;
        RETURN;
    END

    IF @Ip IS NOT NULL AND
       (SELECT COUNT(*) FROM [EmailOtp]
        WHERE RequestIp = @Ip AND CreatedAt > DATEADD(HOUR, -1, @Now)) >= @MaxPerIpPerHour
    BEGIN
        COMMIT;
        SELECT 4 AS Result, 0 AS WaitSeconds;
        RETURN;
    END

    UPDATE [EmailOtp] SET IsUsed = 1
    WHERE Email = @Email AND Purpose = @Purpose AND IsUsed = 0;

    INSERT INTO [EmailOtp] (Email, Purpose, CodeHash, ExpiresAt, AttemptCount, IsUsed, CreatedAt, RequestIp)
    VALUES (@Email, @Purpose, @CodeHash, @ExpiresAt, 0, 0, @Now, @Ip);

    COMMIT;

    SELECT 1 AS Result, 0 AS WaitSeconds;
END
GO

-- =====================================================================
-- Kod doğrulama (atomik: aynı anda gelen denemeler sayacı atlatamaz).
-- Result: 1 = doğru (kod artık kullanılamaz)
--         0 = geçerli kod yok (hiç istenmemiş / kullanılmış)
--         2 = süresi dolmuş
--         3 = deneme hakkı bitti (kod iptal edildi)
--         4 = yanlış kod (RemainingAttempts kadar hak kaldı)
-- =====================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_EmailOtp_Verify]
    @Email NVARCHAR(100),
    @Purpose NVARCHAR(30),
    @CodeHash NVARCHAR(100),
    @Now DATETIME,
    @MaxAttempts INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Id INT, @Hash NVARCHAR(100), @Exp DATETIME, @Att INT;

    BEGIN TRAN;

    SELECT TOP 1 @Id = Id, @Hash = CodeHash, @Exp = ExpiresAt, @Att = AttemptCount
    FROM [EmailOtp] WITH (UPDLOCK, ROWLOCK)
    WHERE Email = @Email AND Purpose = @Purpose AND IsUsed = 0
    ORDER BY Id DESC;

    IF @Id IS NULL
    BEGIN
        COMMIT;
        SELECT 0 AS Result, 0 AS RemainingAttempts;
        RETURN;
    END

    IF @Exp < @Now
    BEGIN
        UPDATE [EmailOtp] SET IsUsed = 1 WHERE Id = @Id;
        COMMIT;
        SELECT 2 AS Result, 0 AS RemainingAttempts;
        RETURN;
    END

    IF @Att >= @MaxAttempts
    BEGIN
        UPDATE [EmailOtp] SET IsUsed = 1 WHERE Id = @Id;
        COMMIT;
        SELECT 3 AS Result, 0 AS RemainingAttempts;
        RETURN;
    END

    IF @Hash <> @CodeHash
    BEGIN
        UPDATE [EmailOtp]
        SET AttemptCount = AttemptCount + 1,
            IsUsed = CASE WHEN AttemptCount + 1 >= @MaxAttempts THEN 1 ELSE 0 END
        WHERE Id = @Id;
        COMMIT;

        IF @Att + 1 >= @MaxAttempts
            SELECT 3 AS Result, 0 AS RemainingAttempts;
        ELSE
            SELECT 4 AS Result, @MaxAttempts - (@Att + 1) AS RemainingAttempts;
        RETURN;
    END

    UPDATE [EmailOtp] SET IsUsed = 1 WHERE Id = @Id;
    COMMIT;

    SELECT 1 AS Result, 0 AS RemainingAttempts;
END
GO
