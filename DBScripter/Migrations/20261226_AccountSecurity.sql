-- =====================================================================
-- 20261226_AccountSecurity.sql
-- Müşteri hesaplarının birbirinden korunması
--
-- * sp_UserAddress_Update : yalnızca adresin sahibi güncelleyebilir
-- * sp_User_Update        : e-posta değişince eski doğrulama kodu her durumda geçersiz olur
-- * sp_User_LinkGoogle    : e-postası doğrulanmamış hesap Google'a bağlanınca eski şifre ve
--                           "beni hatırla" silinir (hesabı e-postanın sahibi olmayan biri açmış olabilir)
-- * sp_User_ResetPassword : şifre sıfırlanınca eski "beni hatırla" oturumu geçersiz olur
--
-- Tekrar çalıştırılabilir (idempotent). Eski kodla da çalışır; parametreler değişmedi.
-- =====================================================================

SET NOCOUNT ON;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_UserAddress_Update]
    @Id INT,
    @UserId INT,
    @Ad NVARCHAR(100),
    @Soyad NVARCHAR(100),
    @Telefon NVARCHAR(20),
    @Il NVARCHAR(50),
    @Ilce NVARCHAR(100),
    @Mahalle NVARCHAR(100),
    @Adres NVARCHAR(MAX),
    @Baslik NVARCHAR(20),
    @IsDefault BIT
AS
BEGIN
    SET NOCOUNT ON;

    -- Eğer bu adres default olacaksa
    IF (@IsDefault = 1)
    BEGIN
        UPDATE UserAddress
        SET IsDefault = 0
        WHERE UserId = @UserId
          AND Id <> @Id;
    END

    UPDATE UserAddress
    SET
        Ad = @Ad,
        Soyad = @Soyad,
        Telefon = @Telefon,
        Il = @Il,
        Ilce = @Ilce,
        Mahalle = @Mahalle,
        Adres = @Adres,
        Baslik = @Baslik,
        IsDefault = @IsDefault
    WHERE Id = @Id
      AND UserId = @UserId;
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_User_Update]
    @Id INT,
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @PhoneNumber NVARCHAR(20),
    @BirthDate DATE,
	@Email NVARCHAR(100)

AS
BEGIN
-- Emaili başka bir kullanıcı kullanıyor mu?
    IF EXISTS (
        SELECT 1
        FROM [User]
        WHERE Email = @Email
        AND IsActive = 1
		AND  Id <> @Id
    )
	BEGIN
        SELECT 0 AS Result, '{0} kullanılıyor. Başka bir email adresi deneyiniz.' AS [Message]
		RETURN
	END

	DECLARE @CurrentEmail NVARCHAR(100)
	SELECT @CurrentEmail =Email FROM [User] WHERE  Id = @Id

	DECLARE @IsCurrenEmailConfirmed BIT
	SELECT @IsCurrenEmailConfirmed =IsEmailConfirmed FROM [User] WHERE  Id = @Id

    IF(@CurrentEmail<>@Email)
	BEGIN
	    IF(@IsCurrenEmailConfirmed = 1)
		BEGIN
			UPDATE [User]
			SET
				FirstName = @FirstName,
				LastName = @LastName,
				PhoneNumber = @PhoneNumber,
				BirthDate = @BirthDate,
				Email = @Email,
				IsEmailConfirmed = 0,
				EmailConfirmCode = NULL,
				EmailConfirmCodeExpire = NULL,
				EmailConfirmAttemptCount =0,
				EmailConfirmLastSentAt = NULL
			WHERE Id = @Id
			SELECT 2 AS Result, 'Güncellendi. Yeni email adresini doğrulayınız.' AS [Message]
		END
		ELSE
		BEGIN
			UPDATE [User]
			SET
				FirstName = @FirstName,
				LastName = @LastName,
				PhoneNumber = @PhoneNumber,
				BirthDate = @BirthDate,
				Email = @Email,
				-- Eski adrese giden kodla yeni adres doğrulanamasın
				EmailConfirmCode = NULL,
				EmailConfirmCodeExpire = NULL
			WHERE Id = @Id
			SELECT 1 AS Result, 'Güncellendi.' AS [Message]
		END

	END
	ELSE
	BEGIN
		UPDATE [User]
		SET
			FirstName = @FirstName,
			LastName = @LastName,
			PhoneNumber = @PhoneNumber,
			BirthDate = @BirthDate
		WHERE Id = @Id
		SELECT 1 AS Result, 'Güncellendi' AS [Message]

	END

END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_User_LinkGoogle]
    @UserId INT,
    @GoogleId NVARCHAR(100)
AS
BEGIN
    UPDATE [User]
    SET GoogleId = @GoogleId,
        PasswordHash     = CASE WHEN IsEmailConfirmed = 1 THEN PasswordHash ELSE NULL END,
        RememberMeToken  = CASE WHEN IsEmailConfirmed = 1 THEN RememberMeToken ELSE NULL END,
        RememberMeExpire = CASE WHEN IsEmailConfirmed = 1 THEN RememberMeExpire ELSE NULL END,
        IsEmailConfirmed = 1,
        EmailConfirmCode = NULL,
        EmailConfirmCodeExpire = NULL
    WHERE Id = @UserId
END
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_User_ResetPassword]
    @UserId INT,
    @PasswordHash NVARCHAR(MAX)
AS
BEGIN
    UPDATE [User]
    SET PasswordHash = @PasswordHash,
        ResetPasswordToken = NULL,
        ResetPasswordTokenExpire = NULL,
        RememberMeToken = NULL,
        RememberMeExpire = NULL
    WHERE Id = @UserId
END
GO
