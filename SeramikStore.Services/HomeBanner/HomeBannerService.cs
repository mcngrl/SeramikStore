using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using SeramikStore.Contracts.HomeBanner;
using SeramikStore.Services.Infrastructure;
using System.Data;

namespace SeramikStore.Services
{
    public interface IHomeBannerService
    {
        /// <summary>
        /// Ana sayfada şu an yayında olan banner'lar, verilen dile çözülmüş olarak.
        /// O dilde metin yoksa Türkçe gösterilir. Tablo yoksa (migration çalışmamışsa) boş liste döner.
        /// </summary>
        List<HomeBannerSlideDto> GetSlides(string cultureCode);

        List<HomeBannerDto> GetAll();
        HomeBannerDto? GetById(int id);

        /// <summary>Kayıt geçerliyse null, değilse kullanıcıya gösterilecek hata mesajı.</summary>
        string? Validate(HomeBannerSaveDto dto);

        /// <summary>Banner'ı ve çevirilerini tek işlemde kaydeder, Id'yi döner.</summary>
        int Save(HomeBannerSaveDto dto, int userId);

        void Delete(int id);
        void SetActive(int id, bool isActive, int userId);

        /// <summary>Banner'ı sırada bir yukarı (-1) ya da aşağı (+1) taşır.</summary>
        void Move(int id, int direction);
    }

    public class HomeBannerService : IHomeBannerService
    {
        public const string DefaultCultureCode = "tr";
        public const int MaxTitleLength = 200;
        public const int MaxDescriptionLength = 500;
        public const int MaxButtonTextLength = 100;
        public const int MaxLinkUrlLength = 500;

        // Ana sayfa her istekte DB'ye gitmesin: aktif banner'lar bellekte tutulur, her kayıtta temizlenir.
        // Süre, DB'de elle yapılan değişikliklerin de en geç bu kadar sürede yansıması için.
        private static readonly TimeSpan CacheDuration = TimeSpan.FromMinutes(10);
        private static readonly object CacheLock = new();
        private static List<HomeBannerDto>? _activeCache;
        private static DateTime _activeCacheExpiresAt;

        private readonly string _connectionString;

        public HomeBannerService(IConfiguration config)
        {
            _connectionString = config.GetConnectionString("DefaultConnection")
                ?? throw new InvalidOperationException("DefaultConnection connection string is missing.");
        }

        public List<HomeBannerSlideDto> GetSlides(string cultureCode)
        {
            var now = DateTime.Now;

            return GetActiveCached()
                .Where(b => b.IsLiveAt(now))
                .Select(b => ToSlide(b, cultureCode))
                .ToList();
        }

        public List<HomeBannerDto> GetAll() => ReadList(activeOnly: false);

        public HomeBannerDto? GetById(int id)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_HomeBanner_GetById", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;

            conn.Open();
            using SqlDataReader reader = cmd.ExecuteReader();
            return ReadBanners(reader).FirstOrDefault();
        }

        public string? Validate(HomeBannerSaveDto dto)
        {
            if (string.IsNullOrWhiteSpace(dto.ImagePath))
                return "Masaüstü resmi zorunludur.";

            if (dto.StartDate.HasValue && dto.EndDate.HasValue && dto.StartDate.Value > dto.EndDate.Value)
                return "Bitiş tarihi, başlangıç tarihinden önce olamaz.";

            if (!string.IsNullOrWhiteSpace(dto.LinkUrl))
            {
                var link = dto.LinkUrl.Trim();
                if (link.Length > MaxLinkUrlLength)
                    return $"Link en fazla {MaxLinkUrlLength} karakter olabilir.";
                if (!IsSafeLink(link))
                    return "Link, site içi bir adres (/ ile başlayan, örn. /Home/Category/3) ya da http(s):// ile başlayan bir adres olmalıdır.";
            }

            var tr = dto.Translations.FirstOrDefault(t => t.CultureCode == DefaultCultureCode);
            if (string.IsNullOrWhiteSpace(tr?.Title))
                return "Türkçe başlık zorunludur. Diğer diller boş bırakılırsa Türkçe metin gösterilir.";

            foreach (var t in dto.Translations)
            {
                if (string.IsNullOrWhiteSpace(t.CultureCode) || t.CultureCode.Length > 10)
                    return "Geçersiz dil kodu.";
                if ((t.Title?.Trim().Length ?? 0) > MaxTitleLength)
                    return $"Başlık en fazla {MaxTitleLength} karakter olabilir ({t.CultureCode}).";
                if ((t.Description?.Trim().Length ?? 0) > MaxDescriptionLength)
                    return $"Açıklama en fazla {MaxDescriptionLength} karakter olabilir ({t.CultureCode}).";
                if ((t.ButtonText?.Trim().Length ?? 0) > MaxButtonTextLength)
                    return $"Buton metni en fazla {MaxButtonTextLength} karakter olabilir ({t.CultureCode}).";
            }

            return null;
        }

        public int Save(HomeBannerSaveDto dto, int userId)
        {
            var error = Validate(dto);
            if (error != null)
                throw new ArgumentException(error, nameof(dto));

            using SqlConnection conn = new(_connectionString);
            conn.Open();
            using SqlTransaction tx = conn.BeginTransaction();

            int id;
            using (SqlCommand cmd = new("sp_HomeBanner_Save", conn, tx))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@Id", SqlDbType.Int).Value = dto.Id;
                cmd.Parameters.Add("@ImagePath", SqlDbType.NVarChar, 300).Value = dto.ImagePath;
                cmd.Parameters.Add("@MobileImagePath", SqlDbType.NVarChar, 300).Value = DbValue(dto.MobileImagePath);
                // Parametre varsayılanı NULL: video yoksa gönderilmez, 20261228_HomeBannerVideo.sql öncesinde de çalışır
                if (!string.IsNullOrEmpty(dto.VideoPath))
                    cmd.Parameters.Add("@VideoPath", SqlDbType.NVarChar, 300).Value = dto.VideoPath;
                cmd.Parameters.Add("@LinkUrl", SqlDbType.NVarChar, MaxLinkUrlLength).Value = DbValue(dto.LinkUrl);
                cmd.Parameters.Add("@IsActive", SqlDbType.Bit).Value = dto.IsActive;
                cmd.Parameters.Add("@StartDate", SqlDbType.DateTime).Value = (object?)dto.StartDate ?? DBNull.Value;
                cmd.Parameters.Add("@EndDate", SqlDbType.DateTime).Value = (object?)dto.EndDate ?? DBNull.Value;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                id = Convert.ToInt32(cmd.ExecuteScalar());
            }

            foreach (var t in dto.Translations)
            {
                using SqlCommand cmd = new("sp_HomeBannerTranslation_Save", conn, tx);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@HomeBannerId", SqlDbType.Int).Value = id;
                cmd.Parameters.Add("@CultureCode", SqlDbType.VarChar, 10).Value = t.CultureCode;
                cmd.Parameters.Add("@Title", SqlDbType.NVarChar, MaxTitleLength).Value = DbValue(t.Title);
                cmd.Parameters.Add("@Description", SqlDbType.NVarChar, MaxDescriptionLength).Value = DbValue(t.Description);
                cmd.Parameters.Add("@ButtonText", SqlDbType.NVarChar, MaxButtonTextLength).Value = DbValue(t.ButtonText);
                cmd.ExecuteNonQuery();
            }

            tx.Commit();
            InvalidateCache();
            return id;
        }

        public void Delete(int id)
        {
            ExecuteNonQuery("sp_HomeBanner_Delete", cmd =>
                cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id);
            InvalidateCache();
        }

        public void SetActive(int id, bool isActive, int userId)
        {
            ExecuteNonQuery("sp_HomeBanner_SetActive", cmd =>
            {
                cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;
                cmd.Parameters.Add("@IsActive", SqlDbType.Bit).Value = isActive;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
            });
            InvalidateCache();
        }

        public void Move(int id, int direction)
        {
            var list = GetAll(); // DisplayOrder, Id sırasında gelir
            var index = list.FindIndex(b => b.Id == id);
            var target = index + Math.Sign(direction);
            if (index < 0 || direction == 0 || target < 0 || target >= list.Count)
                return;

            (list[index], list[target]) = (list[target], list[index]);

            // Sıraları 0..n-1 olarak yeniden yaz (eşit ya da boşluklu sıralar da düzelir)
            for (int i = 0; i < list.Count; i++)
            {
                if (list[i].DisplayOrder == i)
                    continue;

                var bannerId = list[i].Id;
                var order = i;
                ExecuteNonQuery("sp_HomeBanner_UpdateOrder", cmd =>
                {
                    cmd.Parameters.Add("@Id", SqlDbType.Int).Value = bannerId;
                    cmd.Parameters.Add("@DisplayOrder", SqlDbType.Int).Value = order;
                });
            }

            InvalidateCache();
        }

        /// <summary>Site içi yol (/...) ya da http(s) adresi. "//başka-site" ve javascript: gibi adresler reddedilir.</summary>
        public static bool IsSafeLink(string link)
        {
            if (link.StartsWith('/'))
                return !link.StartsWith("//") && !link.StartsWith("/\\");

            return Uri.TryCreate(link, UriKind.Absolute, out var uri)
                   && (uri.Scheme == Uri.UriSchemeHttp || uri.Scheme == Uri.UriSchemeHttps);
        }

        // ------------------------------------------------------------------

        private List<HomeBannerDto> GetActiveCached()
        {
            lock (CacheLock)
            {
                if (_activeCache != null && DateTime.UtcNow < _activeCacheExpiresAt)
                    return _activeCache;
            }

            List<HomeBannerDto> list;
            try
            {
                list = ReadList(activeOnly: true);
            }
            catch (SqlException ex) when (ex.Number is 2812 or 208) // SP ya da tablo yok: migration henüz çalışmamış
            {
                list = new List<HomeBannerDto>();
            }

            lock (CacheLock)
            {
                _activeCache = list;
                _activeCacheExpiresAt = DateTime.UtcNow.Add(CacheDuration);
            }

            return list;
        }

        private static void InvalidateCache()
        {
            lock (CacheLock)
            {
                _activeCache = null;
            }
        }

        private static HomeBannerSlideDto ToSlide(HomeBannerDto banner, string cultureCode)
        {
            var local = banner.GetTranslation(cultureCode);
            var fallback = banner.GetTranslation(DefaultCultureCode);

            // Alan bazında: o dilde boş bırakılan alan Türkçeden gelir
            static string? Pick(string? value, string? fallbackValue) =>
                string.IsNullOrWhiteSpace(value) ? fallbackValue : value;

            return new HomeBannerSlideDto
            {
                Id = banner.Id,
                ImagePath = banner.ImagePath,
                MobileImagePath = banner.MobileImagePath,
                VideoPath = banner.VideoPath,
                LinkUrl = banner.LinkUrl,
                Title = Pick(local?.Title, fallback?.Title) ?? "",
                Description = Pick(local?.Description, fallback?.Description),
                ButtonText = Pick(local?.ButtonText, fallback?.ButtonText)
            };
        }

        private List<HomeBannerDto> ReadList(bool activeOnly)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_HomeBanner_List", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@ActiveOnly", SqlDbType.Bit).Value = activeOnly;

            conn.Open();
            using SqlDataReader reader = cmd.ExecuteReader();
            return ReadBanners(reader);
        }

        /// <summary>1. sonuç kümesi banner'lar, 2. sonuç kümesi çeviriler.</summary>
        private static List<HomeBannerDto> ReadBanners(SqlDataReader reader)
        {
            // Migration henüz çalışmamışsa kolon yoktur: banner'lar videosuz gösterilir
            var hasVideoColumn = Enumerable.Range(0, reader.FieldCount)
                .Any(i => string.Equals(reader.GetName(i), "VideoPath", StringComparison.OrdinalIgnoreCase));

            var list = new List<HomeBannerDto>();
            while (reader.Read())
            {
                list.Add(new HomeBannerDto
                {
                    Id = Convert.ToInt32(reader["Id"]),
                    ImagePath = reader["ImagePath"].ToString() ?? "",
                    MobileImagePath = reader["MobileImagePath"] as string,
                    VideoPath = hasVideoColumn ? reader["VideoPath"] as string : null,
                    LinkUrl = reader["LinkUrl"] as string,
                    DisplayOrder = Convert.ToInt32(reader["DisplayOrder"]),
                    IsActive = Convert.ToBoolean(reader["IsActive"]),
                    StartDate = reader["StartDate"] == DBNull.Value ? null : Convert.ToDateTime(reader["StartDate"]),
                    EndDate = reader["EndDate"] == DBNull.Value ? null : Convert.ToDateTime(reader["EndDate"]),
                    CreatedAt = Convert.ToDateTime(reader["CreatedAt"]),
                    UpdatedAt = Convert.ToDateTime(reader["UpdatedAt"]),
                    UpdatedByUserId = reader.GetNullableInt("UpdatedByUserId")
                });
            }

            if (reader.NextResult())
            {
                var byId = list.ToDictionary(b => b.Id);
                while (reader.Read())
                {
                    if (!byId.TryGetValue(Convert.ToInt32(reader["HomeBannerId"]), out var banner))
                        continue;

                    banner.Translations.Add(new HomeBannerTranslationDto
                    {
                        CultureCode = reader["CultureCode"].ToString() ?? "",
                        Title = reader["Title"].ToString() ?? "",
                        Description = reader["Description"] as string,
                        ButtonText = reader["ButtonText"] as string
                    });
                }
            }

            return list;
        }

        private void ExecuteNonQuery(string procedure, Action<SqlCommand> addParameters)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new(procedure, conn);
            cmd.CommandType = CommandType.StoredProcedure;
            addParameters(cmd);

            conn.Open();
            cmd.ExecuteNonQuery();
        }

        private static object DbValue(string? value) =>
            string.IsNullOrWhiteSpace(value) ? DBNull.Value : value.Trim();
    }
}
