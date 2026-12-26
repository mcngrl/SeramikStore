using System.Collections.Concurrent;

namespace SeramikStore.Services
{
    /// <summary>
    /// Üyelik e-posta doğrulama kodunun deneme yanılmayla bulunmasını engeller (kod başına en fazla 5 hatalı deneme).
    /// Sayaç bellekte tutulur, yeni kod istenince sıfırlanır. Singleton kaydedilmelidir.
    /// </summary>
    public class EmailConfirmAttemptLimiter
    {
        public const int MaxFailures = 5;

        private readonly ConcurrentDictionary<int, (string Code, int Failures)> _failures = new();

        public bool IsBlocked(int userId, string currentCode)
            => _failures.TryGetValue(userId, out var x) && x.Code == currentCode && x.Failures >= MaxFailures;

        public void RegisterFailure(int userId, string currentCode)
            => _failures.AddOrUpdate(userId, (currentCode, 1),
                (_, x) => x.Code == currentCode ? (currentCode, x.Failures + 1) : (currentCode, 1));
    }
}
