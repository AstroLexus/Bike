using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using VeloDrive.Data.Entities;
using VeloDrive.Models;
using OrderDto = VeloDrive.Models.OrderItem;
namespace VeloDrive.Data
{
    public static class OrderRepository
    {
        private static IQueryable<CustomerOrder> OrdersQuery() => Core.Context.CustomerOrder.Include(x => x.PickupPoint).Include(x => x.UserAccount).Include(x => x.OrderStatus).Include(x => x.OrderItems.Select(i => i.Product));
        public static List<OrderDto> GetAll() => OrdersQuery().OrderBy(x => x.CustomerOrderId).ToList().Select(ToItem).ToList();
        public static OrderDto GetById(int orderId) { CustomerOrder o=OrdersQuery().FirstOrDefault(x=>x.CustomerOrderId==orderId); return o==null?null:ToItem(o); }
        public static string Save(OrderDto item)
        {
            using (var tx=Core.Context.Database.BeginTransaction())
            {
                try
                {
                    var grouped=item.Lines.GroupBy(x=>x.Article).Select(g=>new { Article=g.Key, Quantity=g.Sum(x=>x.Quantity) }).ToList();
                    var articles=grouped.Select(x=>x.Article).ToList();
                    var products=Core.Context.Product.Where(x=>articles.Contains(x.Article)).ToList().ToDictionary(x=>x.Article);
                    string missing=articles.FirstOrDefault(x=>!products.ContainsKey(x));
                    if(missing!=null) return "Товар с артикулом "+missing+" не найден в каталоге. Проверьте артикул в списке товаров.";
                    CustomerOrder order;
                    if(item.OrderId==0)
                    {
                        int receiveCode=(Core.Context.CustomerOrder.Select(x=>(int?)x.ReceiveCode).Max() ?? 900)+1;
                        order=new CustomerOrder { OrderDate=item.OrderDate.Date, DeliveryDate=item.DeliveryDate.Date, PickupPointId=item.PickupPointId, UserAccountId=item.ClientId, ReceiveCode=receiveCode, OrderStatusId=item.StatusId };
                        Core.Context.CustomerOrder.Add(order);
                    }
                    else
                    {
                        order=Core.Context.CustomerOrder.Include(x=>x.OrderItems).FirstOrDefault(x=>x.CustomerOrderId==item.OrderId);
                        if(order==null) return "Заказ не найден.";
                        order.OrderDate=item.OrderDate.Date; order.DeliveryDate=item.DeliveryDate.Date; order.PickupPointId=item.PickupPointId; order.UserAccountId=item.ClientId; order.OrderStatusId=item.StatusId;
                        Core.Context.OrderItem.RemoveRange(order.OrderItems.ToList());
                    }
                    Core.Context.SaveChanges();
                    foreach(var line in grouped) Core.Context.OrderItem.Add(new Entities.OrderItem { CustomerOrderId=order.CustomerOrderId, ProductId=products[line.Article].ProductId, Quantity=line.Quantity });
                    Core.Context.SaveChanges(); tx.Commit(); item.OrderId=order.CustomerOrderId; item.ReceiveCode=order.ReceiveCode; return null;
                }
                catch { tx.Rollback(); throw; }
            }
        }
        public static void Delete(int orderId) { CustomerOrder o=Core.Context.CustomerOrder.Find(orderId); if(o!=null){ Core.Context.CustomerOrder.Remove(o); Core.Context.SaveChanges(); } }
        private static OrderDto ToItem(CustomerOrder o) => new OrderDto { OrderId=o.CustomerOrderId, OrderDate=o.OrderDate, DeliveryDate=o.DeliveryDate, PickupPointId=o.PickupPointId, PickupAddress=o.PickupPoint.Address, ClientId=o.UserAccountId, ClientName=o.UserAccount.FullName, ReceiveCode=o.ReceiveCode, StatusId=o.OrderStatusId, StatusName=o.OrderStatus.OrderStatusName, Lines=o.OrderItems.OrderBy(x=>x.OrderItemId).Select(x=>new OrderLine { Article=x.Product.Article, Quantity=x.Quantity }).ToList() };
    }
}
