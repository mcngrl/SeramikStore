using SeramikStore.Contracts.Order;
using SeramikStore.Entities;
using SeramikStore.Entities.Enums;
using SeramikStore.Services.DTOs;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SeramikStore.Services
{
    public interface IOrderService
    {
        OrderCreateResultDto CreateOrder(OrderCreateDto orderInfo);
        OrderDetailedDto GetDetailedOrderById(int orderId);
        List<OrderHeaderItemDto> GetOrdersByUserId(int userId);
        List<OrderAdminListItemDto> GetAllOrders();

        List<StatusOptionDto> GetNextStatusesForUpdate(int orderId);
        OrderStatusUpdateResultDto UpdateOrderStatus(int orderId, int newStatusCode, int userId);
        /// <summary>Siparişi kargoya verir. Siparişin şu anki durumu uygun değilse false.</summary>
        bool ShipOrder(OrderShipmentDto shipment, int userId);
        /// <summary>Kargodaki siparişin firma / takip no bilgisini düzeltir. Sipariş kargoda değilse false.</summary>
        bool UpdateShipment(OrderShipmentDto shipment);
        /// <summary>
        /// Son durumu geri alır. İptal geri alınırken kupon başka siparişte kullanılmışsa ya da iptalle
        /// stoğa dönen ürünlerin stoğu artık yetmiyorsa geri almaz; hiçbir şey değişmez.
        /// </summary>
        CancelLastStatusResult CancelLastStatus(CancelLastStatusRequestDto request);
        List<OrderStatusProcessDto> GetStatusProcess(int orderId);
        List<OrderStatusHistoryDto> GetStatusHistory(int orderId);

        bool OrderCanCancelbyCustomer(OrderStatusCode status);

        List<OrderByProductDto> GetByProductId(int productId);
        bool IsProductInOrder(int productId);



    }
}
