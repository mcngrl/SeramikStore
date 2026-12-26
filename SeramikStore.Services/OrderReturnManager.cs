using SeramikStore.Contracts.Return;
using SeramikStore.Entities.Enums;
using SeramikStore.Services;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

public class OrderReturnManager : IOrderReturnManager
{
    private readonly IReturnService _returnService;

    public OrderReturnManager(IReturnService returnService)
    {
        _returnService = returnService;
    }

    public bool IsOrderReturnable(int orderId, int userId)
    {
        var result = _returnService.GetOrderForNewReturn(orderId, userId);

        bool IsReturnableByCustomer = true;

        if (result.OrderItems == null || result.OrderItems.Count == 0 || 
            result.theOrderStatusCode != OrderStatusCode.Delivered  || result.IsReturnPeriodValid == false)
        {
            IsReturnableByCustomer = false;
        }


        return IsReturnableByCustomer;
    }


    public bool CanReturnItems(int orderId, int userId, List<(int OrderDetailId, int Quantity)> items)
    {
        if (!IsOrderReturnable(orderId, userId))
            return false;

        var available = _returnService.GetOrderForNewReturn(orderId, userId).OrderItems
            .ToDictionary(x => x.OrderDetailId, x => x.AvaliableQuatityForReturn);

        // Aynı satır iki kez gönderilerek adet sınırı aşılamasın
        if (items.Select(x => x.OrderDetailId).Distinct().Count() != items.Count)
            return false;

        return items.All(x => x.Quantity >= 0
            && available.TryGetValue(x.OrderDetailId, out var max)
            && x.Quantity <= max);
    }

    public void MarkCanceleableReturns(List<ReturnHeaderDto> list)
    {
        bool hasFinalReturn = list.Any(x => x.IsFinalReturnForOrder);

        if (hasFinalReturn)
        {
            foreach (var item in list)
            {
                item.IsCancelable = false;
                if (item.IsFinalReturnForOrder && item.StatusForReturnCode != (int)ReturnStatusCode.Cancelled)
                {
                    item.IsCancelable = true;
                }
            }
        }
        else
        {
            foreach (var item in list)
            {
                item.IsCancelable = false;
                if (item.StatusForReturnCode != (int)ReturnStatusCode.Cancelled)
                {
                    item.IsCancelable = true;
                }
            }
        }

    }

}