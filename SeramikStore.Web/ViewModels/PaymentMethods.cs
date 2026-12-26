namespace SeramikStore.Web.ViewModels
{
    /// <summary>Ödeme ekranlarında formdan gelen ödeme yöntemi değerleri.</summary>
    public static class PaymentMethods
    {
        public const string CreditCard = "CreditCard";
        public const string Transfer = "Transfer";
        public const string Pattern = "^(" + CreditCard + "|" + Transfer + ")$";
    }
}
