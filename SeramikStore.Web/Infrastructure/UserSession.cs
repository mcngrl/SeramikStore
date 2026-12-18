using SeramikStore.Services.DTOs;

namespace SeramikStore.Web.Infrastructure
{
    /// <summary>
    /// Site oturumu Session ile tutulur. Üye, Google ve misafir girişi aynı anahtarları kullanır.
    /// </summary>
    public static class UserSession
    {
        public const string IsGuestKey = "session_IsGuest";

        public static void Set(ISession session, UserDto user)
        {
            session.SetInt32("session_UserId", user.Id);
            session.SetString("session_UserFullName", (user.FullName ?? "").Trim());
            session.SetString("session_Email", user.Email ?? "");
            session.SetString("session_Avatar", user.Avatar ?? "");
            session.SetString("session_IsEmailConfirmed", user.IsEmailConfirmed.ToString());
            session.SetString("session_RoleName", user.RoleName ?? "");

            if (user.IsGuest)
                session.SetString(IsGuestKey, "True");
            else
                session.Remove(IsGuestKey);
        }

        public static bool IsGuest(ISession session) => session.GetString(IsGuestKey) == "True";
    }
}
