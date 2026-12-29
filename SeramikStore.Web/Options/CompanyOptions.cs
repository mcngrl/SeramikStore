namespace SeramikStore.Web.Options
{
    public class CompanyOptions
    {
        public string Name { get; set; }
        public string Address { get; set; }
        public string Phone { get; set; }
        public string Email { get; set; }
        /// <summary>Yeni sipariş e-postasının gideceği yönetici adresleri (virgülle ayrılmış). Boşsa Email kullanılır.</summary>
        public string? OrderNotificationEmails { get; set; }
        public string LogoUrl { get; set; }
        public string LogoUrlForEmail { get; set; }       
        public string IconUrl { get; set; }
        public string Description { get; set; }
        public string WebsiteUrl { get; set; }

        public string ContactPerson { get; set; }

        public SocialMediaOptions SocialMedia { get; set; }
        public BankAccountOptions BankAccount { get; set; }
    }
}
