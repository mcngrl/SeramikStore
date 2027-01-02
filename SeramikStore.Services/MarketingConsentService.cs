using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using System.Data;

namespace SeramikStore.Services
{
    public enum MarketingChannel { Email, Sms }

    /// <summary>Kampanya (ticari elektronik ileti) onayları; e-posta ve SMS ayrı tutulur. Kayıtlar silinmez, her değişiklik yeni satırdır.</summary>
    public interface IMarketingConsentService
    {
        void Save(int userId, MarketingChannel channel, bool isGranted, string source, string? ip);

        /// <summary>Kayıt sırasında kullanılır: onay yazılamazsa üyelik bozulmaz, hata loglanır.</summary>
        Task TryGrantAsync(int userId, MarketingChannel channel, string source, string? ip);

        bool IsGranted(int userId, MarketingChannel channel);

        /// <summary>Onayı geçerli üyeler: kullanıcı Id -> onay zamanı (UTC).</summary>
        Dictionary<int, DateTime> GetGranted(MarketingChannel channel);
    }

    public class MarketingConsentService : IMarketingConsentService
    {
        /// <summary>Views/Home/TicariIleti.*.cshtml metni değişirse bu sürüm de değiştirilir.</summary>
        public const string TextVersion = "2027-01-02-sms";

        private const int ProcedureNotFound = 2812;
        private const int TooManyArguments = 8144;

        private readonly string _connectionString;
        private readonly IAppLogService _appLogService;

        public MarketingConsentService(IConfiguration configuration, IAppLogService appLogService)
        {
            _connectionString = configuration.GetConnectionString("DefaultConnection")!;
            _appLogService = appLogService;
        }

        public void Save(int userId, MarketingChannel channel, bool isGranted, string source, string? ip)
        {
            using SqlConnection con = new(_connectionString);
            using SqlCommand cmd = new("sp_MarketingConsent_Insert", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@UserId", userId);
            cmd.Parameters.AddWithValue("@Channel", channel.ToString());
            cmd.Parameters.AddWithValue("@IsGranted", isGranted);
            cmd.Parameters.AddWithValue("@TextVersion", TextVersion);
            cmd.Parameters.AddWithValue("@Source", source);
            cmd.Parameters.AddWithValue("@Ip", (object?)ip ?? DBNull.Value);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        public async Task TryGrantAsync(int userId, MarketingChannel channel, string source, string? ip)
        {
            try
            {
                Save(userId, channel, true, source, ip);
            }
            catch (Exception ex)
            {
                await _appLogService.ErrorAsync("MarketingConsent", source,
                    $"Kampanya onayı kaydedilemedi. UserId: {userId}, Kanal: {channel}", ex);
            }
        }

        public bool IsGranted(int userId, MarketingChannel channel) => ReadGranted(userId, channel).ContainsKey(userId);

        public Dictionary<int, DateTime> GetGranted(MarketingChannel channel) => ReadGranted(null, channel);

        private Dictionary<int, DateTime> ReadGranted(int? userId, MarketingChannel channel)
        {
            var granted = new Dictionary<int, DateTime>();

            using SqlConnection con = new(_connectionString);
            using SqlCommand cmd = new("sp_MarketingConsent_ListGranted", con);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddWithValue("@UserId", (object?)userId ?? DBNull.Value);
            cmd.Parameters.AddWithValue("@Channel", channel.ToString());

            try
            {
                con.Open();
                using SqlDataReader dr = cmd.ExecuteReader();
                while (dr.Read())
                    granted[Convert.ToInt32(dr["UserId"])] = Convert.ToDateTime(dr["CreatedAtUtc"]);
            }
            catch (SqlException ex) when (ex.Number is ProcedureNotFound or TooManyArguments)
            {
                // Betikler henüz çalıştırılmamış: profil ve müşteri listesi açılmaya devam etsin
            }
            return granted;
        }
    }
}
