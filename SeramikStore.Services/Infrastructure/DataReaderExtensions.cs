using System.Data;

namespace SeramikStore.Services.Infrastructure
{
    /// <summary>
    /// Migration henüz çalışmamışsa (kolon yoksa) çökmeden varsayılan değer döndürür.
    /// </summary>
    public static class DataReaderExtensions
    {
        public static bool HasColumn(this IDataRecord reader, string name)
        {
            for (int i = 0; i < reader.FieldCount; i++)
                if (string.Equals(reader.GetName(i), name, StringComparison.OrdinalIgnoreCase))
                    return true;
            return false;
        }

        public static bool GetBoolOrDefault(this IDataRecord reader, string name, bool defaultValue = false)
            => reader.HasColumn(name) && reader[name] != DBNull.Value ? Convert.ToBoolean(reader[name]) : defaultValue;

        public static int GetIntOrDefault(this IDataRecord reader, string name, int defaultValue = 0)
            => reader.HasColumn(name) && reader[name] != DBNull.Value ? Convert.ToInt32(reader[name]) : defaultValue;

        public static decimal GetDecimalOrDefault(this IDataRecord reader, string name, decimal defaultValue = 0)
            => reader.HasColumn(name) && reader[name] != DBNull.Value ? Convert.ToDecimal(reader[name]) : defaultValue;

        public static int? GetNullableInt(this IDataRecord reader, string name)
            => reader.HasColumn(name) && reader[name] != DBNull.Value ? Convert.ToInt32(reader[name]) : null;
    }
}
