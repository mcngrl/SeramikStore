using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SeramikStore.Contracts.Admin
{
    public class ShippingSettingDto
    {
        public int Id { get; set; }
        public string CurrencyCode { get; set; }
        public decimal CargoAmount { get; set; }
        public DateTime UpdatedAt { get; set; }
        public int? UpdatedByUserId { get; set; }
    }
}
