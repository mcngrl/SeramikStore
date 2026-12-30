using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using SeramikStore.Contracts.Coupon;
using SeramikStore.Services.DTOs;
using SeramikStore.Services.Infrastructure;
using System.Data;
using System.Text.Json;

namespace SeramikStore.Services
{
    public interface ICouponService
    {
        List<CouponBatchDto> GetBatches();
        CouponBatchDto? GetBatch(int id);
        List<CouponDto> GetCoupons(int batchId);

        /// <summary>Hata varsa kullanıcıya gösterilecek mesaj, yoksa null.</summary>
        string? Validate(CouponBatchCreateDto dto);

        /// <summary>Partiyi ve kodlarını tek işlemde oluşturur, parti numarasını döner.</summary>
        int CreateBatch(CouponBatchCreateDto dto, int userId);

        /// <summary>Kullanılmamış kuponu iptal eder ya da iptali geri alır. Kupon kullanılmışsa false.</summary>
        bool SetCancelled(int batchId, int couponId, bool isCancelled);

        /// <summary>Bütün ürünler, kuponun geçerli olup olmadığıyla birlikte.</summary>
        List<CouponProductDto> GetProducts();

        /// <summary>Kuponun geçerli olduğu ürünleri belirler; listede olmayanlarda geçersiz olur.</summary>
        void SetEligibleProducts(IEnumerable<int> productIds);

        /// <summary>
        /// Kodu üyenin sepetine uygular: satır indirimlerini ve özetteki toplamları doldurur, sonucu cart.Coupon'a yazar.
        /// Hatalı kodlar sayılır (<see cref="CouponAttemptLimiter"/>).
        /// </summary>
        void ApplyToCart(CartResultDto cart, int userId, string code);
    }

    public class CouponService : ICouponService
    {
        public const int MaxQuantity = 1000;
        public const int MaxDiscountPercent = 90;
        public const int MaxNameLength = 100;

        private readonly string _connectionString;
        private readonly CouponAttemptLimiter _attemptLimiter;

        public CouponService(IConfiguration config, CouponAttemptLimiter attemptLimiter)
        {
            _attemptLimiter = attemptLimiter;
            _connectionString = config.GetConnectionString("DefaultConnection")
                ?? throw new InvalidOperationException("DefaultConnection connection string is missing.");
        }

        public List<CouponBatchDto> GetBatches() => ReadBatches(null);

        public CouponBatchDto? GetBatch(int id) => ReadBatches(id).FirstOrDefault();

        public List<CouponDto> GetCoupons(int batchId)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_Coupon_ListByBatch", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@BatchId", SqlDbType.Int).Value = batchId;

            conn.Open();
            using SqlDataReader reader = cmd.ExecuteReader();
            var list = new List<CouponDto>();
            while (reader.Read())
            {
                list.Add(new CouponDto
                {
                    Id = (int)reader["Id"],
                    Code = (string)reader["Code"],
                    IsCancelled = (bool)reader["IsCancelled"],
                    OrderId = reader["OrderId"] as int?,
                    UsedAt = reader["UsedAt"] as DateTime?
                });
            }
            return list;
        }

        public string? Validate(CouponBatchCreateDto dto)
        {
            var name = dto.Name?.Trim() ?? "";
            if (name.Length == 0)
                return "Parti adı zorunludur.";
            if (name.Length > MaxNameLength)
                return $"Parti adı en fazla {MaxNameLength} karakter olabilir.";
            if (dto.Quantity < 1 || dto.Quantity > MaxQuantity)
                return $"Kupon adedi 1 ile {MaxQuantity} arasında olmalıdır.";
            if (dto.DiscountPercent < 0 || dto.DiscountPercent > MaxDiscountPercent)
                return $"İndirim oranı %0 ile %{MaxDiscountPercent} arasında olmalıdır.";
            if (dto.DiscountPercent == 0 && !dto.FreeShipping)
                return "İndirim oranı %0 ise \"Kargo ücretsiz\" seçilmelidir; yoksa kupon hiçbir şey sağlamaz.";
            if (dto.ValidUntil.Date < DateTime.Today)
                return "Son geçerlilik tarihi bugünden önce olamaz.";
            if (dto.ValidUntil.Date > DateTime.Today.AddYears(2))
                return "Son geçerlilik tarihi en fazla 2 yıl sonrası olabilir.";
            return null;
        }

        public int CreateBatch(CouponBatchCreateDto dto, int userId)
        {
            var error = Validate(dto);
            if (error != null)
                throw new ArgumentException(error, nameof(dto));

            using SqlConnection conn = new(_connectionString);
            conn.Open();
            using SqlTransaction tx = conn.BeginTransaction();

            int batchId;
            using (SqlCommand cmd = new("sp_CouponBatch_Create", conn, tx))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@Name", SqlDbType.NVarChar, MaxNameLength).Value = dto.Name.Trim();
                cmd.Parameters.Add("@DiscountPercent", SqlDbType.Int).Value = dto.DiscountPercent;
                cmd.Parameters.Add("@ValidUntil", SqlDbType.Date).Value = dto.ValidUntil.Date;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                cmd.Parameters.Add("@FreeShipping", SqlDbType.Bit).Value = dto.FreeShipping;
                batchId = Convert.ToInt32(cmd.ExecuteScalar());
            }

            // Aynı kod daha önce üretilmişse eklenmez; eksik kalanlar yeni kodlarla tamamlanır
            var remaining = dto.Quantity;
            for (var attempt = 0; remaining > 0; attempt++)
            {
                if (attempt == 10)
                    throw new InvalidOperationException("Yeterli sayıda benzersiz kupon kodu üretilemedi.");

                using SqlCommand cmd = new("sp_Coupon_AddCodes", conn, tx);
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@BatchId", SqlDbType.Int).Value = batchId;
                cmd.Parameters.Add("@Codes", SqlDbType.VarChar, -1).Value =
                    string.Concat(Enumerable.Range(0, remaining).Select(_ => CouponCode.Generate()));
                remaining -= Convert.ToInt32(cmd.ExecuteScalar());
            }

            tx.Commit();
            return batchId;
        }

        public bool SetCancelled(int batchId, int couponId, bool isCancelled)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_Coupon_SetCancelled", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@Id", SqlDbType.Int).Value = couponId;
            cmd.Parameters.Add("@BatchId", SqlDbType.Int).Value = batchId;
            cmd.Parameters.Add("@IsCancelled", SqlDbType.Bit).Value = isCancelled;

            conn.Open();
            return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
        }

        public List<CouponProductDto> GetProducts()
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_Coupon_ListProducts", conn);
            cmd.CommandType = CommandType.StoredProcedure;

            conn.Open();
            using SqlDataReader reader = cmd.ExecuteReader();
            var list = new List<CouponProductDto>();
            while (reader.Read())
            {
                list.Add(new CouponProductDto
                {
                    Id = (int)reader["Id"],
                    ProductCode = reader["ProductCode"] as string ?? "",
                    ProductName = reader["ProductName"] as string ?? "",
                    UnitPrice = Convert.ToDecimal(reader["UnitPrice"]),
                    CurrencyCode = reader["CurrencyCode"] as string ?? "",
                    AvailableForSale = reader["AvailableForSale"] is true,
                    IsCouponEligible = (bool)reader["IsCouponEligible"],
                    ImagePath = reader["ImagePath"] as string
                });
            }
            return list;
        }

        public void SetEligibleProducts(IEnumerable<int> productIds)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_Coupon_SetProducts", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@Ids", SqlDbType.NVarChar, -1).Value = JsonSerializer.Serialize(productIds);

            conn.Open();
            cmd.ExecuteNonQuery();
        }

        public void ApplyToCart(CartResultDto cart, int userId, string code)
        {
            var coupon = new CartCouponDto { Code = code };
            cart.Coupon = coupon;

            if (_attemptLimiter.IsBlocked(userId))
            {
                coupon.Status = CartCouponStatus.Blocked;
                return;
            }

            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_Coupon_CheckForCart", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
            cmd.Parameters.Add("@Code", SqlDbType.Char, CouponCode.Length).Value = code;

            conn.Open();
            using SqlDataReader reader = cmd.ExecuteReader();

            if (!reader.Read())
            {
                _attemptLimiter.RegisterFailure(userId);
                coupon.Status = CartCouponStatus.NotFound;
                return;
            }

            coupon.DiscountPercent = (int)reader["DiscountPercent"];
            coupon.FreeShipping = reader.GetBoolOrDefault("FreeShipping");
            coupon.ValidUntil = (DateTime)reader["ValidUntil"];
            coupon.Status = (string)reader["State"] switch
            {
                "FREE" => CartCouponStatus.Applied,
                "WAIT" => CartCouponStatus.Waiting,
                "CANCELLED" => CartCouponStatus.Cancelled,
                "EXPIRED" => CartCouponStatus.Expired,
                _ => CartCouponStatus.Used
            };

            if (!coupon.IsApplied)
                return;

            reader.NextResult();
            while (reader.Read())
            {
                var item = cart.Items.FirstOrDefault(i => i.Id == (int)reader["CartId"]);
                if (item != null)
                    item.CouponDiscount = (decimal)reader["DiscountAmount"];
            }

            // Kargo ücretsiz kupon, sepette geçerli ürün olmasa da kargoyu sıfırlar
            var discount = cart.Items.Sum(i => i.CouponDiscount);
            if (discount <= 0 && !coupon.FreeShipping)
            {
                coupon.Status = CartCouponStatus.NoEligibleItem;
                return;
            }

            cart.Summary.DiscountAmount = discount;
            cart.Summary.GrandTotal -= discount;

            // Aynı kural sp_Order_Create'te de uygulanır; burada yalnızca müşteriye gösterilecek tutar hesaplanır
            if (coupon.FreeShipping)
            {
                cart.Summary.ShippingDiscount = cart.Summary.CargoAmount;
                cart.Summary.GrandTotal -= cart.Summary.CargoAmount;
                cart.Summary.CargoAmount = 0;
            }
        }

        private List<CouponBatchDto> ReadBatches(int? id)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_CouponBatch_List", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@Id", SqlDbType.Int).Value = (object?)id ?? DBNull.Value;

            conn.Open();
            using SqlDataReader reader = cmd.ExecuteReader();
            var list = new List<CouponBatchDto>();
            while (reader.Read())
            {
                list.Add(new CouponBatchDto
                {
                    Id = (int)reader["Id"],
                    Name = (string)reader["Name"],
                    DiscountPercent = (int)reader["DiscountPercent"],
                    FreeShipping = reader.GetBoolOrDefault("FreeShipping"),
                    ValidUntil = (DateTime)reader["ValidUntil"],
                    CreatedAt = (DateTime)reader["CreatedAt"],
                    TotalCount = (int)reader["TotalCount"],
                    UsedCount = (int)reader["UsedCount"],
                    CancelledCount = (int)reader["CancelledCount"]
                });
            }
            return list;
        }
    }
}
