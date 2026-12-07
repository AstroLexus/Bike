using Bike.Data;
using System.Collections.Generic;
using System.Linq;
using VeloDrive.Models;
namespace VeloDrive.Data
{
    public static class ReferenceRepository
    {
        public static List<LookupItem> GetCategories() => Core.Context.Category.OrderBy(x => x.CategoryName).ToList().Select(x => new LookupItem { Id = x.CategoryId, Name = x.CategoryName }).ToList();
        public static List<LookupItem> GetSuppliers() => Core.Context.Supplier.OrderBy(x => x.SupplierName).ToList().Select(x => new LookupItem { Id = x.SupplierId, Name = x.SupplierName }).ToList();
        public static List<LookupItem> GetOrderStatuses() => Core.Context.OrderStatus.OrderBy(x => x.OrderStatusId).ToList().Select(x => new LookupItem { Id = x.OrderStatusId, Name = x.OrderStatusName }).ToList();
        public static List<LookupItem> GetPickupPoints() => Core.Context.PickupPoint.OrderBy(x => x.PickupPointId).ToList().Select(x => new LookupItem { Id = x.PickupPointId, Name = x.Address }).ToList();
        public static List<LookupItem> GetClients() => Core.Context.UserAccount.OrderBy(x => x.FullName).ToList().Select(x => new LookupItem { Id = x.UserAccountId, Name = x.FullName }).ToList();
    }
}
