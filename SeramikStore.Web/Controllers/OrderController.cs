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
        private INotificationService _notificationService;
        public OrderController(IOrderService orderService,
            IUserAddressService userAddressService,
            ICartService cartService, 
            IOptions<CompanyOptions> companyOptions,
            IReturnService returnService,
            IOrderReturnManager orderReturnManager,
            INotificationService notificationService)
        {
            _orderService = orderService;
            _userAddressService = userAddressService;
            _cartService = cartService;
            _company = companyOptions.Value;
            _returnService = returnService;
            _orderReturnManager = orderReturnManager;
            _notificationService = notificationService;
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
            return View(orders);
        }


        [HttpGet]
        public IActionResult OrderEditForAdmin(int id)
        {
            var role = HttpContext.Session.GetString("session_RoleName");

            if (role != "Admin")
                RedirectToAction("Index", "Home");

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


        [HttpPost]
        public async Task<IActionResult> CreateOrder(int AddressId, decimal CargoAmount)
        {

            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null)
                return RedirectToAction("Index", "Home");

            var isEmailConfirmed = HttpContext.Session.GetString("session_IsEmailConfirmed");

            if (isEmailConfirmed != "True")
            {
                TempData["Error"] = "Sipariş verebilmek için email adresinizi doğrulamalısınız.";
                return RedirectToAction("Profile", "Account");
            }

            var cart = _cartService.CartListByUserId(userId.Value);
            if (cart.Summary == null)
                return RedirectToAction("Index", "Home");

            OrderCreateDto orderInfo = new OrderCreateDto
            {
                UserId = userId.Value,
                AddressId = AddressId,
                CargoAmount = cart.Summary.CargoAmount      // formdan gelen CargoAmount artık kullanılmıyor
            };


            // 2️⃣ Order oluştur
            OrderCreateResultDto result = _orderService.CreateOrder(orderInfo);

            // 3️⃣ Başarılıysa OrderInfo sayfasına yönlendir
            HttpContext.Session.Remove("CheckoutAddressId");

            var userName = HttpContext.Session.GetString("session_UserFullName");
            var displayName = string.IsNullOrEmpty(userName) ? "Misafir" : userName;

            await _notificationService.SendToAdmin(
                "🛍️ Yeni Sipariş!",
                $"{displayName}, #{result.OrderId} nolu siparişi oluşturdu."
            );

            return RedirectToAction("OrderInfo", new { id = result.OrderId });
        }

        [HttpGet]
        public IActionResult PaymentInfo()
        {
            var userId = HttpContext.Session.GetInt32("session_UserId");
            var cartResult = _cartService.CartListByUserId(userId.Value);

            if (cartResult.Summary == null)
                return RedirectToAction("Index", "Home");


            var addressId = HttpContext.Session.GetInt32("CheckoutAddressId");

            if (addressId == null)
                return RedirectToAction("AddressDetail", "Cart");

            var address = _userAddressService.GetById(addressId.Value);

            if (address == null || address.UserId != userId)
                return RedirectToAction("AddressDetail", "Cart");

    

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
                GrandTotal = cartResult.Summary.GrandTotal,
                CurrencyCode = cartResult.Summary.CurrencyCode,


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

            var cartResult = _cartService.CartListByUserId(userId.Value);
            var addresses = _userAddressService.GetByUserId(userId.Value);

            if (!ModelState.IsValid)
            {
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
                    GrandTotal = cartResult.Summary.GrandTotal,
                    CurrencyCode = cartResult.Summary.CurrencyCode,
                };

                return View("~/Views/Cart/AddressDetail.cshtml", vm);
            }

            var address = _userAddressService.GetById(model.SelectedAddressId.Value);

            if (address == null || address.UserId != userId)
                return RedirectToAction("AddressDetail", "Cart");

            if (model.PaymentMethod == "CreditCard")          // <-- BU BLOK EKLENİYOR
            {
                if (HttpContext.Session.GetString("session_IsEmailConfirmed") != "True")
                {
                    TempData["Error"] = "Sipariş verebilmek için email adresinizi doğrulamalısınız.";
                    return RedirectToAction("Profile", "Account");
                }

                // Kargo tutarı istemciden değil, sunucudaki sepetten alınıyor
                var created = _orderService.CreateOrder(new OrderCreateDto
                {
                    UserId = userId.Value,
                    AddressId = address.Id,
                    CargoAmount = cartResult.Summary.CargoAmount
                });

                HttpContext.Session.Remove("CheckoutAddressId");
                return RedirectToAction("Start", "Payment", new { orderId = created.OrderId });
            }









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
                    Adres = address.Adres
                },
                TotalAmount = cartResult.Summary.TotalAmount,
                CargoAmount = cartResult.Summary.CargoAmount,
                GrandTotal = cartResult.Summary.GrandTotal,
                Iban = _company.BankAccount.IBAN,
                BankName = _company.BankAccount.BankName,
                BankAccountHolder = _company.BankAccount.AccountHolder
            };

            // Session'a kaydet (önemli!)
            HttpContext.Session.SetInt32("CheckoutAddressId", address.Id);

            return RedirectToAction("PaymentInfo");
        }



        [HttpPost]
        public IActionResult UpdateStatus(int orderId, int selectedStatus)
        {

            var userId = HttpContext.Session.GetInt32("session_UserId");

            if (userId is null)
                return RedirectToAction("Index", "Home");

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

        [HttpPost]
        public IActionResult CancelMyOrder(int orderId)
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

            if (userId is null)
                return RedirectToAction("Index", "Home");

            _orderService.CancelLastStatus(new CancelLastStatusRequestDto
            {
                OrderId = orderId,
                UserId = userId.Value
            });

            return RedirectToAction("CustomerOrders", new { highlightId = orderId });
        }
    }


}



