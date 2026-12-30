using Microsoft.AspNetCore.Cors.Infrastructure;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Build.Tasks.Deployment.Bootstrapper;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;
using SeramikStore.Contracts.Order;
using SeramikStore.Contracts.Return;
using SeramikStore.Entities;
using SeramikStore.Entities.Enums;
using SeramikStore.Services;
using SeramikStore.Web.Infrastructure;
using SeramikStore.Web.Options;
using SeramikStore.Web.ViewModels;
using System.Globalization;

namespace SeramikStore.Web.Controllers
{
    public class OrderController : Controller
    {

        private readonly IOrderService _orderService;
        private readonly IUserAddressService _userAddressService;
        private readonly ICartService _cartService;
        private readonly CompanyOptions _company;
        private readonly IReturnService _returnService;
        private readonly IOrderReturnManager _orderReturnManager;
        private readonly OrderNotifier _orderNotifier;
        private readonly CheckoutCoupon _checkoutCoupon;
        private readonly IPaymentDeadlineService _paymentDeadline;
        public OrderController(IOrderService orderService,
            IUserAddressService userAddressService,
            ICartService cartService, 
            IOptions<CompanyOptions> companyOptions,
            IReturnService returnService,
            IOrderReturnManager orderReturnManager,
            OrderNotifier orderNotifier,
            CheckoutCoupon checkoutCoupon,
            IPaymentDeadlineService paymentDeadline)
        {
            _paymentDeadline = paymentDeadline;
            _checkoutCoupon = checkoutCoupon;
            _orderService = orderService;
            _userAddressService = userAddressService;
            _cartService = cartService;
            _company = companyOptions.Value;
            _returnService = returnService;
            _orderReturnManager = orderReturnManager;
            _orderNotifier = orderNotifier;
        }

        [HttpGet]
        public IActionResult OrderList()
        {



            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null)
                return RedirectToAction("Index", "Home");

            var orders = _orderService.GetOrdersByUserId(userId.Value);
            return View(orders);
        }

        [HttpGet]
        public IActionResult CustomerOrders()
        {
            var role = HttpContext.Session.GetString("session_RoleName");

            if (role != "Admin" )
                return RedirectToAction("Index", "Home");

            var orders = _orderService.GetAllOrders();
            _paymentDeadline.MarkOverduePayments(orders);
            return View(orders);
        }


        [HttpGet]
        public IActionResult OrderEditForAdmin(int id)
        {
            var role = HttpContext.Session.GetString("session_RoleName");

            if (role != "Admin")
                return RedirectToAction("Index", "Home");

            {
                var userId = HttpContext.Session.GetInt32("session_UserId");

                var order = _orderService.GetDetailedOrderById(id);

                if (order == null)
                    return RedirectToAction("Index", "Home");

    
                return View(order);
            }
        } 
        [HttpGet]
        public IActionResult OrderInfo(int id)
        {
            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null)
                return RedirectToAction("Index", "Home");

            var order = _orderService.GetDetailedOrderById(id);
            order.ThisOrderIsReturnableByCustomer = _orderReturnManager.IsOrderReturnable(id, userId.Value);

            if (order == null)
                return RedirectToAction("Index", "Home");

            if (order.UserId != userId)
                return RedirectToAction("Index","Home");

            var returns = _returnService.GetReturnsByOrderId(id, (int)userId);

            _orderReturnManager.MarkCanceleableReturns(returns);

            var m = new ReturnList();
            m.OrderId = id;
            m.Headers = returns;

            order.returnList = m; // order nesnesine

             return View(order);
        }


        /// <summary>
        /// Özet ekranındaki "Siparişi Oluştur" / "Kredi Kartı ile Öde" düğmesi. Sipariş iki yöntemde de burada oluşur.
        /// </summary>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> CreateOrder(OrderCreatePostModel model)
        {

            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null)
                return RedirectToAction("Index", "Home");

            if (!ModelState.IsValid)
                return RedirectToAction("AddressDetail", "Cart");

            var isEmailConfirmed = HttpContext.Session.GetString("session_IsEmailConfirmed");

            if (isEmailConfirmed != "True")
            {
                TempData["Error"] = "Sipariş verebilmek için email adresinizi doğrulamalısınız.";
                return RedirectToAction("Profile", "Account");
            }

            var cart = _cartService.CartListByUserId(userId.Value);
            if (cart.Summary == null)
                return RedirectToAction("Index", "Home");

            var address = _userAddressService.GetById(model.AddressId!.Value);
            if (address == null || address.UserId != userId)
                return RedirectToAction("AddressDetail", "Cart");

            // Özet ekranı açıkken stok değişmiş olabilir
            if (_cartService.FindStockProblem(cart) is { } stockProblem)
            {
                TempData.SetStockError(stockProblem);
                return RedirectToAction("Summary", "Cart");
            }

            _checkoutCoupon.Apply(cart);

            // Özet ekranı açıkken fiyat değişmiş ya da kupon kullanılamaz olmuş olabilir: yeni tutarı görmeden sipariş verilmesin
            if (model.DisplayedTotal != OrderCreatePostModel.FormatTotal(cart.Summary.GrandTotal))
                return TotalChanged();

            OrderCreateResultDto result;
            try
            {
                result = _orderService.CreateOrder(new OrderCreateDto
                {
                    UserId = userId.Value,
                    AddressId = address.Id,
                    CargoAmount = cart.Summary.CargoBeforeCoupon,   // tutarlar formdan değil, sunucudaki sepetten; kargo ücretsiz kuponu prosedür yeniden uygular
                    PaymentMethod = model.PaymentMethod,
                    CouponCode = cart.Coupon is { IsApplied: true } coupon ? coupon.Code : null
                });
            }
            catch (CouponUnavailableException)
            {
                return TotalChanged();
            }
            catch (StockUnavailableException)
            {
                // Kontrolden sonra, sipariş kaydedilirken başka bir sipariş son ürünü almış olabilir
                var problem = _cartService.FindStockProblem(_cartService.CartListByUserId(userId.Value));
                if (problem != null)
                    TempData.SetStockError(problem);
                else
                    TempData["Error"] = "Sepetinizdeki bir ürünün stoğu tükendi. Lütfen sepetinizi kontrol edin.";

                return RedirectToAction("Summary", "Cart");
            }

            if (cart.Coupon is { IsApplied: true })
                _checkoutCoupon.Forget();

            HttpContext.Session.Remove("CheckoutAddressId");
            HttpContext.Session.Remove("CheckoutPaymentMethod");

            // Kartla ödeme alınınca PaymentController ayrıca bildirim gönderir
            await _orderNotifier.OrderCreatedAsync(result.OrderId);

            if (model.PaymentMethod == PaymentMethods.CreditCard)
                return RedirectToAction("Start", "Payment", new { orderId = result.OrderId });

            return RedirectToAction("OrderInfo", new { id = result.OrderId });
        }

        private IActionResult TotalChanged()
        {
            TempData["Error"] = "Sipariş tutarınız değişti. Lütfen yeni tutarı kontrol edip tekrar onaylayın.";
            return RedirectToAction(nameof(PaymentInfo));
        }

        [HttpGet]
        public IActionResult PaymentInfo()
        {
            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null)
                return RedirectToAction("Index", "Home");

            var cartResult = _cartService.CartListByUserId(userId.Value);

            if (cartResult.Summary == null)
                return RedirectToAction("Index", "Home");


            var addressId = HttpContext.Session.GetInt32("CheckoutAddressId");

            if (addressId == null)
                return RedirectToAction("AddressDetail", "Cart");

            var address = _userAddressService.GetById(addressId.Value);

            if (address == null || address.UserId != userId)
                return RedirectToAction("AddressDetail", "Cart");

            _checkoutCoupon.Apply(cartResult);

            var vmPayment = new OrderPaymentInfoViewModel
            {
                Items = cartResult.Items.Select(item => new CartItem
                {
                    ProductId = item.ProductId,
                    ProductName = item.ProductName,
                    ProductCode = item.ProductCode,
                    Quantity = item.Quantity,
                    UnitPrice = item.UnitPrice,
                    LineTotal = item.LineTotal,
                    CurrencyCode = item.CurrencyCode,

                }).ToList(),
                Address = new UserAddressViewModel
                {
                    Id = address.Id,
                    Baslik = address.Baslik,
                    Ad = address.Ad,
                    Soyad = address.Soyad,
                    Adres = address.Adres,
                    Il = address.Il,
                    Ilce =address.Ilce,
                    Telefon = address.Telefon


                },
                TotalAmount = cartResult.Summary.TotalAmount,
                CargoAmount = cartResult.Summary.CargoAmount,
                ShippingDiscount = cartResult.Summary.ShippingDiscount,
                DiscountAmount = cartResult.Summary.DiscountAmount,
                CouponCode = cartResult.Coupon is { IsApplied: true } coupon ? coupon.Code : null,
                GrandTotal = cartResult.Summary.GrandTotal,
                CurrencyCode = cartResult.Summary.CurrencyCode,
                PaymentMethod = HttpContext.Session.GetString("CheckoutPaymentMethod") ?? PaymentMethods.Transfer,

                Iban = _company.BankAccount.IBAN,
                BankName = _company.BankAccount.BankName,
                BankAccountHolder = _company.BankAccount.AccountHolder
            };



            return View("PaymentInfo", vmPayment);
        }


        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult PaymentInfo(AddressSelectPostModel model)
        {
            //POST içinde asla return View(...) kullanma.

            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null)
                return RedirectToAction("Index", "Home");

            var cartResult = _cartService.CartListByUserId(userId.Value);

            if (cartResult.Summary == null)
                return RedirectToAction("Index", "Home");

            var addresses = _userAddressService.GetByUserId(userId.Value);

            if (!ModelState.IsValid)
            {
                _checkoutCoupon.Apply(cartResult);

                var vm = new AddressSelectViewModel
                {
                    PaymentMethod = model.PaymentMethod,
                    Addresses = addresses.Select(a => new UserAddressViewModel
                    {
                        Id = a.Id,
                        Ad = a.Ad,
                        Soyad = a.Soyad,
                        Telefon = a.Telefon,
                        Il = a.Il,
                        Ilce = a.Ilce,
                        Mahalle = a.Mahalle,
                        Adres = a.Adres,
                        Baslik = a.Baslik,
                        IsDefault = a.IsDefault
                    }).ToList(),
                    TotalAmount = cartResult.Summary.TotalAmount,
                    CargoAmount = cartResult.Summary.CargoAmount,
                    ShippingDiscount = cartResult.Summary.ShippingDiscount,
                    DiscountAmount = cartResult.Summary.DiscountAmount,
                    GrandTotal = cartResult.Summary.GrandTotal,
                    CurrencyCode = cartResult.Summary.CurrencyCode,
                };

                return View("~/Views/Cart/AddressDetail.cshtml", vm);
            }

            var address = _userAddressService.GetById(model.SelectedAddressId.Value);

            if (address == null || address.UserId != userId)
                return RedirectToAction("AddressDetail", "Cart");

            // Özet ekranı (GET PaymentInfo) seçimi buradan okur; sipariş henüz oluşmaz
            HttpContext.Session.SetInt32("CheckoutAddressId", address.Id);
            HttpContext.Session.SetString("CheckoutPaymentMethod", model.PaymentMethod);

            return RedirectToAction("PaymentInfo");
        }



        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult UpdateStatus(int orderId, int selectedStatus)
        {

            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null || HttpContext.Session.GetString("session_RoleName") != "Admin")
                return RedirectToAction("Index", "Home");

            // Kargoya verme takip no ister, kendi adımından geçer
            if (selectedStatus == (int)OrderStatusCode.Shipped)
            {
                TempData["Error"] = "Kargo bilgisi, Kargo Bilgisi bölümünden kaydedilir.";
                return RedirectToAction("OrderEditForAdmin", new { id = orderId });
            }

            var rRes = _orderService.UpdateOrderStatus(orderId, selectedStatus, userId.Value);
            if (rRes.IsSuccess)
            {
                TempData["Success"] = "Durum güncellendi.";
                return RedirectToAction("CustomerOrders", new { highlightId = orderId });
            }
            else
            {
                TempData["Info"] = "Herhangi bir değişiklik yapılmadı.";
                return RedirectToAction("OrderEditForAdmin", new { id = orderId });
            }

        }

        /// <summary>Siparişi "Kargoya Verildi" yapar, takip bilgisini kaydeder ve müşteriye e-posta gönderir.</summary>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public Task<IActionResult> ShipOrder(OrderShipmentPostModel model) => SaveShipment(model, isCorrection: false);

        /// <summary>Kargodaki siparişin takip bilgisini düzeltir ve müşteriye yeniden e-posta gönderir.</summary>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public Task<IActionResult> UpdateShipment(OrderShipmentPostModel model) => SaveShipment(model, isCorrection: true);

        private async Task<IActionResult> SaveShipment(OrderShipmentPostModel model, bool isCorrection)
        {
            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null || HttpContext.Session.GetString("session_RoleName") != "Admin")
                return RedirectToAction("Index", "Home");

            if (model.OrderId is not int orderId)
                return RedirectToAction("CustomerOrders");

            if (!ModelState.IsValid)
            {
                TempData["Error"] = "Kargo firması ve takip numarası girilmelidir.";
                return RedirectToAction("OrderEditForAdmin", new { id = orderId });
            }

            var shipment = new OrderShipmentDto
            {
                OrderId = orderId,
                CargoCompany = model.CargoCompany!.Trim(),
                TrackingNo = model.TrackingNo!.Trim()
            };

            var saved = isCorrection
                ? _orderService.UpdateShipment(shipment)
                : _orderService.ShipOrder(shipment, userId.Value);

            if (!saved)
            {
                TempData["Error"] = "Kargo bilgisi kaydedilemedi: siparişin şu anki durumu buna uygun değil.";
                return RedirectToAction("OrderEditForAdmin", new { id = orderId });
            }

            if (await _orderNotifier.OrderShippedAsync(orderId, isCorrection))
                TempData["Success"] = "Kargo bilgisi kaydedildi ve müşteriye e-posta gönderildi.";
            else
                TempData["Error"] = "Kargo bilgisi kaydedildi ama müşteriye e-posta gönderilemedi. Kargo Bilgisi bölümünden tekrar gönderebilirsiniz.";

            return RedirectToAction("OrderEditForAdmin", new { id = orderId });
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> CancelMyOrder(int orderId)
        {
           
            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null)
                return RedirectToAction("Index", "Home");

            var order = _orderService.GetDetailedOrderById(orderId);

            if (order == null)
                return RedirectToAction("Index", "Home");

            if (order.UserId != userId)
                return RedirectToAction("Index", "Home");

            var cancancel = _orderService.OrderCanCancelbyCustomer((OrderStatusCode)order.OrderStatusCode);

            if (cancancel == false)
            {
                TempData["Info"] = "Herhangi bir değişiklik yapılmadı.";
                return RedirectToAction("OrderInfo", new { id = orderId });
            }


            var rRes = _orderService.UpdateOrderStatus(orderId, (int)OrderStatusCode.Cancelled, (int)userId);
            if (rRes.IsSuccess)
            {
                await _orderNotifier.OrderCancelledByCustomerAsync(orderId);
                TempData["Success"] = "Sipariş İptal Edildi";
            }
            else
            {
                TempData["Info"] = "Sipariş İptal Edilemez.";
               
            }
            return RedirectToAction("OrderInfo", new { id = orderId });
        }



        [HttpPost]
        [ValidateAntiForgeryToken]
        public IActionResult CancelLastStatus(int orderId)
        {

            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null || HttpContext.Session.GetString("session_RoleName") != "Admin")
                return RedirectToAction("Index", "Home");

            var reverted = _orderService.CancelLastStatus(new CancelLastStatusRequestDto
            {
                OrderId = orderId,
                UserId = userId.Value
            });

            if (reverted != CancelLastStatusResult.Reverted)
            {
                TempData["Error"] = reverted == CancelLastStatusResult.OutOfStock
                    ? "İptal geri alınamaz: siparişteki ürünlerin stoğu artık yetmiyor. Önce ürün stoğunu güncelleyin."
                    : "İptal geri alınamaz: bu siparişin kuponu başka bir siparişte kullanıldı.";
                return RedirectToAction("OrderEditForAdmin", new { id = orderId });
            }

            return RedirectToAction("CustomerOrders", new { highlightId = orderId });
        }
    }


}



