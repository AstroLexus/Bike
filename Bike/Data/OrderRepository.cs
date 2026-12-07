using Bike;
using Bike.Data;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity;
using System.Linq;
using VeloDrive.Models;
using OrderDto = VeloDrive.Models.OrderItem;

namespace VeloDrive.Data

{
    public static class OrderRepository
    {
        private static IQueryable<CustomerOrder> OrdersQuery() => Core.Context.CustomerOrder.Include(x => x.PickupPoint).Include(x => x.UserAccount).Include(x => x.OrderStatus).Include(x => x.OrderItem.Select(i => i.Product));
        public static List<OrderDto> GetAll() => OrdersQuery().OrderBy(x => x.CustomerOrderId).ToList().Select(ToItem).ToList();
        public static OrderDto GetById(int orderId) { CustomerOrder o=OrdersQuery().FirstOrDefault(x=>x.CustomerOrderId==orderId); return o==null?null:ToItem(o); }

        public static string Save(OrderDto item)
        {
            var connection = Core.Context.Database.Connection;

            bool wasClosed = connection.State == ConnectionState.Closed;

            if (wasClosed)
                connection.Open();

            using (var tx = connection.BeginTransaction())
            {
                try
                {
                    var grouped = item.Lines
                        .GroupBy(x => x.Article)
                        .Select(g => new
                        {
                            Article = g.Key,
                            Quantity = g.Sum(x => x.Quantity)
                        })
                        .ToList();

                    var articles = grouped.Select(x => x.Article).ToList();

                    var products = Core.Context.Product
                        .Where(x => articles.Contains(x.Article))
                        .ToList()
                        .ToDictionary(x => x.Article);

                    string missing = articles.FirstOrDefault(
                        x => !products.ContainsKey(x));

                    if (missing != null)
                    {
                        tx.Rollback();
                        return "Товар с артикулом " + missing +
                            " не найден в каталоге. Проверьте артикул в списке товаров.";
                    }

                    CustomerOrder order;

                    if (item.OrderId == 0)
                    {
                        int receiveCode =
                            (Core.Context.CustomerOrder
                            .Select(x => (int?)x.ReceiveCode)
                            .Max() ?? 900) + 1;

                        order = new CustomerOrder
                        {
                            OrderDate = item.OrderDate.Date,
                            DeliveryDate = item.DeliveryDate.Date,
                            PickupPointId = item.PickupPointId,
                            UserAccountId = item.ClientId,
                            ReceiveCode = receiveCode,
                            OrderStatusId = item.StatusId
                        };

                        Core.Context.CustomerOrder.Add(order);
                    }
                    else
                    {
                        order = Core.Context.CustomerOrder
                            .Include(x => x.OrderItem)
                            .FirstOrDefault(x =>
                                x.CustomerOrderId == item.OrderId);

                        if (order == null)
                        {
                            tx.Rollback();
                            return "Заказ не найден.";
                        }

                        order.OrderDate = item.OrderDate.Date;
                        order.DeliveryDate = item.DeliveryDate.Date;
                        order.PickupPointId = item.PickupPointId;
                        order.UserAccountId = item.ClientId;
                        order.OrderStatusId = item.StatusId;

                        foreach (var oldItem in order.OrderItem.ToList())
                        {
                            Core.Context.OrderItem.Remove(oldItem);
                        }
                    }

                    Core.Context.SaveChanges();

                    foreach (var line in grouped)
                    {
                        Core.Context.OrderItem.Add(new Bike.OrderItem
                        {
                            CustomerOrderId = order.CustomerOrderId,
                            ProductId = products[line.Article].ProductId,
                            Quantity = line.Quantity
                        });
                    }

                    Core.Context.SaveChanges();

                    tx.Commit();

                    item.OrderId = order.CustomerOrderId;
                    item.ReceiveCode = order.ReceiveCode;

                    return null;
                }
                catch
                {
                    tx.Rollback();
                    throw;
                }
                finally
                {
                    if (wasClosed)
                        connection.Close();
                }
            }
        }

        public static void Delete(int orderId) { CustomerOrder o=Core.Context.CustomerOrder.Find(orderId); if(o!=null){ Core.Context.CustomerOrder.Remove(o); Core.Context.SaveChanges(); } }
        private static OrderDto ToItem(CustomerOrder o) => new OrderDto { OrderId=o.CustomerOrderId, OrderDate=o.OrderDate, DeliveryDate=o.DeliveryDate, PickupPointId=o.PickupPointId, PickupAddress=o.PickupPoint.Address, ClientId=o.UserAccountId, ClientName=o.UserAccount.FullName, ReceiveCode=o.ReceiveCode, StatusId=o.OrderStatusId, StatusName=o.OrderStatus.OrderStatusName, Lines=o.OrderItem.OrderBy(x=>x.OrderItemId).Select(x=>new OrderLine { Article=x.Product.Article, Quantity=x.Quantity }).ToList() };
    }
}
