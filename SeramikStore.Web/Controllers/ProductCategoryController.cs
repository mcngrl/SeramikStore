using SeramikStore.Web.Filters;

namespace SeramikStore.Web.Controllers
{
    // Yetki burada: .generated.cs yeniden üretilince kaybolmasın
    [RoleAuthorize("Admin")]
    public partial class ProductCategoryController
    {
    }
}
