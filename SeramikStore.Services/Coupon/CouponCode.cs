using System.Security.Cryptography;

namespace SeramikStore.Services
{
    /// <summary>6 karakterlik kupon kodu: üretme ve yazım kontrolü.</summary>
    public static class CouponCode
    {
        public const int Length = 6;

        // Elle yazarken karışan karakterler yok: 0/O, 1/I/L
        private const string Alphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";

        /// <summary>Tahmin edilemeyen (kriptografik) rastgele kod.</summary>
        public static string Generate() => RandomNumberGenerator.GetString(Alphabet, Length);

        /// <summary>
        /// Kullanıcının yazdığı kodu standart hale getirir (boşluk ve tire atılır, büyük harf).
        /// Yazım olarak geçerli bir kod değilse null döner; kodun var olup olmadığına bakmaz.
        /// </summary>
        public static string? Normalize(string? input)
        {
            if (string.IsNullOrWhiteSpace(input) || input.Length > 20)
                return null;

            var code = input.Replace(" ", "").Replace("-", "").ToUpperInvariant();
            return code.Length == Length && code.All(Alphabet.Contains) ? code : null;
        }
    }
}
