#nullable enable
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using SeramikStore.Entities;
using System.Data;

namespace SeramikStore.Services
{
    public interface IProductVideoService
    {
        /// <summary>Ürünün videosu; yoksa ya da migration henüz çalışmamışsa null.</summary>
        ProductVideo? GetByProductId(int productId);

        /// <summary>Ürünün videosunu ekler ya da değiştirir.</summary>
        void Save(ProductVideo video);

        void Delete(int productId);
    }

    public class ProductVideoService : IProductVideoService
    {
        private readonly string _connectionString;

        public ProductVideoService(IConfiguration config)
        {
            _connectionString = config.GetConnectionString("DefaultConnection")
                ?? throw new InvalidOperationException("DefaultConnection connection string is missing.");
        }

        public ProductVideo? GetByProductId(int productId)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_ProductVideo_GetByProductId", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;

            conn.Open();
            try
            {
                using SqlDataReader reader = cmd.ExecuteReader();
                if (!reader.Read())
                    return null;

                return new ProductVideo
                {
                    ProductId = Convert.ToInt32(reader["ProductId"]),
                    VideoPath = reader["VideoPath"].ToString() ?? "",
                    PosterPath = reader["PosterPath"] as string
                };
            }
            catch (SqlException ex) when (ex.Number is 2812 or 208) // SP ya da tablo yok: ürün sayfası videosuz açılsın
            {
                return null;
            }
        }

        public void Save(ProductVideo video)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_ProductVideo_Save", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@ProductId", SqlDbType.Int).Value = video.ProductId;
            cmd.Parameters.Add("@VideoPath", SqlDbType.NVarChar, 300).Value = video.VideoPath;
            cmd.Parameters.Add("@PosterPath", SqlDbType.NVarChar, 300).Value = (object?)video.PosterPath ?? DBNull.Value;

            conn.Open();
            cmd.ExecuteNonQuery();
        }

        public void Delete(int productId)
        {
            using SqlConnection conn = new(_connectionString);
            using SqlCommand cmd = new("sp_ProductVideo_Delete", conn);
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;

            conn.Open();
            cmd.ExecuteNonQuery();
        }
    }
}
