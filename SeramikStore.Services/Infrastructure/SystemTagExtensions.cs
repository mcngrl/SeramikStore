using Microsoft.Extensions.Hosting;

namespace SeramikStore.Services.Infrastructure
{
    public static class SystemTagExtensions
    {
        /// <summary>Yönetici, canlı sistemden gelen bildirimi test sisteminden gelenden ayırabilsin.</summary>
        public static string SystemTag(this IHostEnvironment environment)
            => environment.IsProduction() ? "[CANLI]" : "[TEST]";
    }
}
