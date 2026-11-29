
// Projesi: SeramikStore.Services
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using SeramikStore.Contracts.Admin;
using System.Data;

namespace SeramikStore.Services
{
    public interface IShippingSettingService
    {
        List<ShippingSettingDto> GetAll();
        void Save(string currencyCode, decimal cargoAmount, int userId);
    }

    public class ShippingSettingService : IShippingSettingService
    {
        private readonly string _connectionString;

        public ShippingSettingService(IConfiguration config)
        {
            _connectionString = config.GetConnectionString("DefaultConnection");
        }

        public List<ShippingSettingDto> GetAll()
        {
            var list = new List<ShippingSettingDto>();

            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_ShippingSetting_GetAll", conn);
            cmd.CommandType = CommandType.StoredProcedure;

            conn.Open();
            using SqlDataReader reader = cmd.ExecuteReader();
            while (reader.Read())
            {
                list.Add(new ShippingSettingDto
                {
                    Id = Convert.ToInt32(reader["Id"]),
                    CurrencyCode = reader["CurrencyCode"].ToString(),
                    CargoAmount = Convert.ToDecimal(reader["CargoAmount"]),
                    UpdatedAt = Convert.ToDateTime(reader["UpdatedAt"]),
                    UpdatedByUserId = reader["UpdatedByUserId"] == DBNull.Value
                        ? null
                        : Convert.ToInt32(reader["UpdatedByUserId"])
                });
            }

            return list;
        }

        public void Save(string currencyCode, decimal cargoAmount, int userId)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_ShippingSetting_Save", conn);
            cmd.CommandType = CommandType.StoredProcedure;

            cmd.Parameters.Add("@CurrencyCode", SqlDbType.NVarChar, 10).Value = currencyCode;
            var amount = cmd.Parameters.Add("@CargoAmount", SqlDbType.Decimal);
            amount.Precision = 9;
            amount.Scale = 2;
            amount.Value = cargoAmount;
            cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;

            conn.Open();
            cmd.ExecuteNonQuery();
        }
    }
}

// Program.cs (diğer AddScoped satırlarının yanına):
// builder.Services.AddScoped<IShippingSettingService, ShippingSettingService>();