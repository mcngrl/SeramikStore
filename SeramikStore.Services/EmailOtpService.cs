using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using System.Data;
using System.Security.Cryptography;
using System.Text;

namespace SeramikStore.Services
{
    public enum OtpRequestStatus
    {
        Sent = 1,
        TooSoon = 2,          // WaitSeconds kadar beklenmeli
        EmailLimit = 3,       // bu e-posta için saatlik sınır
        IpLimit = 4           // bu IP için saatlik sınır
    }

    public enum OtpVerifyStatus
    {
        NoActiveCode = 0,
        Success = 1,
        Expired = 2,
        TooManyAttempts = 3,
        WrongCode = 4
    }

    public class OtpRequestResult
    {
        public OtpRequestStatus Status { get; set; }
        /// <summary>Sadece Status == Sent iken dolu: e-postayla gönderilecek düz kod.</summary>
        public string? Code { get; set; }
        public int WaitSeconds { get; set; }
    }

    public class OtpVerifyResult
    {
        public OtpVerifyStatus Status { get; set; }
        public int RemainingAttempts { get; set; }
    }

    public interface IEmailOtpService
    {
        OtpRequestResult RequestCode(string email, string purpose, string? ip);
        OtpVerifyResult Verify(string email, string purpose, string code);
    }

    /// <summary>
    /// E-postaya gönderilen 6 haneli tek kullanımlık kod.
    /// Kod veritabanında hash'li tutulur; sınırlar ve sayaçlar SP içinde atomik kontrol edilir.
    /// </summary>
    public class EmailOtpService : IEmailOtpService
    {
        public const string PurposeGuestCheckout = "GuestCheckout";

        public static readonly TimeSpan CodeLifetime = TimeSpan.FromMinutes(10);
        public const int MaxAttempts = 5;            // kod başına yanlış deneme
        public const int CooldownSeconds = 60;       // iki gönderim arası
        public const int MaxPerEmailPerHour = 5;
        public const int MaxPerIpPerHour = 20;

        private readonly string _connectionString;

        public EmailOtpService(IConfiguration configuration)
        {
            _connectionString = configuration.GetConnectionString("DefaultConnection");
        }

        public static string Normalize(string email) => (email ?? "").Trim().ToLowerInvariant();

        public OtpRequestResult RequestCode(string email, string purpose, string? ip)
        {
            email = Normalize(email);

            // Kriptografik rastgele, baştaki sıfırlar korunur (000123 gibi)
            var code = RandomNumberGenerator.GetInt32(0, 1_000_000).ToString("D6");
            var now = DateTime.UtcNow;

            using SqlConnection con = new(_connectionString);
            using SqlCommand cmd = new("sp_EmailOtp_Create", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@Email", email);
            cmd.Parameters.AddWithValue("@Purpose", purpose);
            cmd.Parameters.AddWithValue("@CodeHash", Hash(email, code));
            cmd.Parameters.AddWithValue("@ExpiresAt", now.Add(CodeLifetime));
            cmd.Parameters.AddWithValue("@Now", now);
            cmd.Parameters.AddWithValue("@Ip", (object?)ip ?? DBNull.Value);
            cmd.Parameters.AddWithValue("@CooldownSeconds", CooldownSeconds);
            cmd.Parameters.AddWithValue("@MaxPerEmailPerHour", MaxPerEmailPerHour);
            cmd.Parameters.AddWithValue("@MaxPerIpPerHour", MaxPerIpPerHour);

            con.Open();
            using var dr = cmd.ExecuteReader();
            dr.Read();

            var status = (OtpRequestStatus)Convert.ToInt32(dr["Result"]);
            return new OtpRequestResult
            {
                Status = status,
                Code = status == OtpRequestStatus.Sent ? code : null,
                WaitSeconds = Math.Max(0, Convert.ToInt32(dr["WaitSeconds"]))
            };
        }

        public OtpVerifyResult Verify(string email, string purpose, string code)
        {
            email = Normalize(email);
            code = new string((code ?? "").Where(char.IsDigit).ToArray());

            using SqlConnection con = new(_connectionString);
            using SqlCommand cmd = new("sp_EmailOtp_Verify", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@Email", email);
            cmd.Parameters.AddWithValue("@Purpose", purpose);
            cmd.Parameters.AddWithValue("@CodeHash", Hash(email, code));
            cmd.Parameters.AddWithValue("@Now", DateTime.UtcNow);
            cmd.Parameters.AddWithValue("@MaxAttempts", MaxAttempts);

            con.Open();
            using var dr = cmd.ExecuteReader();
            dr.Read();

            return new OtpVerifyResult
            {
                Status = (OtpVerifyStatus)Convert.ToInt32(dr["Result"]),
                RemainingAttempts = Convert.ToInt32(dr["RemainingAttempts"])
            };
        }

        private static string Hash(string email, string code)
        {
            var bytes = SHA256.HashData(Encoding.UTF8.GetBytes($"{email}:{code}"));
            return Convert.ToHexString(bytes);
        }
    }
}
