using SeramikStore.Contracts.Return;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SeramikStore.Services
{
    public interface IOrderReturnManager
    {
        bool IsOrderReturnable(int orderId, int userId);

        /// <summary>Kalemlerin hepsi kullanıcının bu siparişine ait mi ve adetleri iade edilebilir sınırda mı?</summary>
        bool CanReturnItems(int orderId, int userId, List<(int OrderDetailId, int Quantity)> items);

        void MarkCanceleableReturns(List<ReturnHeaderDto> list);

    }
}
