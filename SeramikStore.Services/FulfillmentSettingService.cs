using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using SeramikStore.Contracts.Admin;
using System.Data;

namespace SeramikStore.Services
{
    public interface IFulfillmentSettingService
    {
        /// <summary>Kayıt yoksa (migration çalışmamışsa) varsayılan 2 / 20 iş günü döner.</summary>
        FulfillmentSettingDto Get();
        void Save(int inStockShipDays, int madeToOrderShipDays, int userId);
    }

    public class FulfillmentSettingService : IFulfillmentSettingService
    {
        public const int MinDays = 1;
        public const int MaxDays = 365;

        private readonly string _connectionString;

        public FulfillmentSettingService(IConfiguration config)
        {
            _connectionString = config.GetConnectionString("DefaultConnection");
        }

        public FulfillmentSettingDto Get()
        {
            try
            {
                using SqlConnection conn = new(_connectionString);
                using SqlCommand cmd = new("sp_FulfillmentSetting_Get", conn);
                cmd.CommandType = CommandType.StoredProcedure;

                conn.Open();
                using SqlDataReader reader = cmd.ExecuteReader();
                if (reader.Read())
                {
                    return new FulfillmentSettingDto
                    {
                        InStockShipDays = Convert.ToInt32(reader["InStockShipDays"]),
                        MadeToOrderShipDays = Convert.ToInt32(reader["MadeToOrderShipDays"]),
                        UpdatedAt = Convert.ToDateTime(reader["UpdatedAt"]),
                        UpdatedByUserId = reader["UpdatedByUserId"] == DBNull.Value
                            ? null
                            : Convert.ToInt32(reader["UpdatedByUserId"])
                    };
                }
            }
            catch (SqlException ex) when (ex.Number == 2812) // SP yok: migration henüz çalışmamış
            {
            }

            return new FulfillmentSettingDto();
        }

        public void Save(int inStockShipDays, int madeToOrderShipDays, int userId)
        {
            if (inStockShipDays < MinDays || inStockShipDays > MaxDays)
                throw new ArgumentOutOfRangeException(nameof(inStockShipDays));
            if (madeToOrderShipDays < MinDays || madeToOrderShipDays > MaxDays)
                throw new ArgumentOutOfRangeException(nameof(madeToOrderShipDays));

            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_FulfillmentSetting_Save", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@InStockShipDays", SqlDbType.Int).Value = inStockShipDays;
            cmd.Parameters.Add("@MadeToOrderShipDays", SqlDbType.Int).Value = madeToOrderShipDays;
            cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;

            conn.Open();
            cmd.ExecuteNonQuery();
        }
    }
}
