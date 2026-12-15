-- =====================================================================
-- Google ile üyelik / giriş
-- 1) User tablosuna GoogleId kolonu (tekil, NULL olabilir)
-- 2) PasswordHash NULL olabilir (Google ile açılan hesapta şifre yok)
-- 3) Kullanıcı okuyan SP'ler GoogleId döndürür
-- 4) sp_User_Insert opsiyonel @GoogleId alır
-- 5) Yeni: sp_User_GetByGoogleId, sp_User_LinkGoogle
-- Script tekrar çalıştırılabilir (idempotent).
-- =====================================================================

IF COL_LENGTH('dbo.User', 'GoogleId') IS NULL
    ALTER TABLE [dbo].[User] ADD [GoogleId] NVARCHAR(100) NULL;
GO

ALTER TABLE [dbo].[User] ALTER COLUMN [PasswordHash] NVARCHAR(254) NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_User_GoogleId' AND object_id = OBJECT_ID('dbo.User'))
    CREATE UNIQUE NONCLUSTERED INDEX [UX_User_GoogleId]
        ON [dbo].[User] ([GoogleId])
        WHERE [GoogleId] IS NOT NULL;
GO

-- ---------------------------------------------------------------------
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
	t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE Email = @Email
    AND IsActive = 1
END
GO

-- ---------------------------------------------------------------------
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
	t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE t1.Id = @Id
END
GO

-- ---------------------------------------------------------------------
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
	t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE RememberMeToken = @Token
    AND IsActive = 1
END
GO

-- ---------------------------------------------------------------------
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
		t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    ORDER BY t1.Id DESC
END
GO

-- ---------------------------------------------------------------------
-- @PasswordHash Google kullanıcısında NULL gelir, @GoogleId opsiyonel.
CREATE OR ALTER PROCEDURE [dbo].[sp_User_Insert]
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @Email NVARCHAR(100),
    @PasswordHash NVARCHAR(256) = NULL,
    @PhoneNumber NVARCHAR(20),
    @BirthDate DATE,
    @IsActive BIT,
    @RoleId	INT,
    @AcceptMembershipAgreement BIT,
    @AcceptKvkk BIT,
    @AgreementAcceptedIp NVARCHAR(100),
    @IsEmailConfirmed BIT,
    @EmailConfirmCode NVARCHAR(20),
    @EmailConfirmCodeExpire DATETIME,
	@EmailConfirmAttemptCount INT,
	@EmailConfirmLastSentAt DATETIME,
	@GoogleId NVARCHAR(100) = NULL
AS
BEGIN
    INSERT INTO [User]
    (FirstName, LastName, Email, PasswordHash, PhoneNumber, BirthDate,IsActive,
    RoleId ,AcceptMembershipAgreement,AcceptKvkk,AgreementAcceptedAt,AgreementAcceptedIp,
    IsEmailConfirmed,EmailConfirmCode,EmailConfirmCodeExpire,EmailConfirmAttemptCount,EmailConfirmLastSentAt,
    GoogleId)
    VALUES
    (@FirstName, @LastName, @Email, @PasswordHash, @PhoneNumber, @BirthDate,@IsActive,
    @RoleId,@AcceptMembershipAgreement,@AcceptKvkk,getdate(),@AgreementAcceptedIp,
    @IsEmailConfirmed,@EmailConfirmCode,@EmailConfirmCodeExpire,@EmailConfirmAttemptCount,@EmailConfirmLastSentAt,
    @GoogleId)
END
GO

-- ---------------------------------------------------------------------
-- Pasif kullanıcıyı da döndürür: controller "hesap pasif" mesajı verebilsin.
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
	t1.GoogleId
    FROM [User] t1
    LEFT OUTER JOIN [Role] t2 on t1.RoleId = t2.Id
    WHERE t1.GoogleId = @GoogleId
END
GO

-- ---------------------------------------------------------------------
-- Mevcut (e-posta ile kayıtlı) hesabı Google hesabına bağlar.
-- Google e-postayı doğrulanmış gönderdiği için e-posta doğrulandı sayılır.
CREATE OR ALTER PROCEDURE [dbo].[sp_User_LinkGoogle]
    @UserId INT,
    @GoogleId NVARCHAR(100)
AS
BEGIN
    UPDATE [User]
    SET GoogleId = @GoogleId,
        IsEmailConfirmed = 1,
        EmailConfirmCode = NULL,
        EmailConfirmCodeExpire = NULL
    WHERE Id = @UserId
END
GO
