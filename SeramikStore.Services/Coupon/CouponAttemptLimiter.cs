using System.Collections.Concurrent;

namespace SeramikStore.Services
{
    /// <summary>
    /// Kupon kodunun deneme yanılmayla bulunmasını engeller: üye başına 5 hatalı koddan sonra 15 dakika bekletir.
    /// Sayaç bellekte tutulur. Singleton kaydedilmelidir.
    /// </summary>
    public class CouponAttemptLimiter
    {
        public const int MaxFailures = 5;
        public static readonly TimeSpan BlockDuration = TimeSpan.FromMinutes(15);

        private readonly ConcurrentDictionary<int, (int Failures, DateTime LastFailure)> _failures = new();

        public bool IsBlocked(int userId)
            => _failures.TryGetValue(userId, out var x)
               && x.Failures >= MaxFailures
               && DateTime.UtcNow - x.LastFailure < BlockDuration;

        public void RegisterFailure(int userId)
            => _failures.AddOrUpdate(userId, (1, DateTime.UtcNow),
                (_, x) => (DateTime.UtcNow - x.LastFailure < BlockDuration ? x.Failures + 1 : 1, DateTime.UtcNow));
    }
}
