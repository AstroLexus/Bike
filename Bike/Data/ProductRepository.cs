using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using VeloDrive.Data.Entities;
using VeloDrive.Models;

namespace VeloDrive.Data
{
    public static class ProductRepository
    {
        public static List<ProductItem> GetAll()
        {
            return Core.Context.Product.Include(x => x.Unit).Include(x => x.Supplier).Include(x => x.Manufacturer).Include(x => x.Category)
                .OrderBy(x => x.ProductId).ToList().Select(ToItem).ToList();
        }
        public static ProductItem GetById(int productId)
        {
            Product p = Core.Context.Product.Include(x => x.Unit).Include(x => x.Supplier).Include(x => x.Manufacturer).Include(x => x.Category)
                .FirstOrDefault(x => x.ProductId == productId);
            return p == null ? null : ToItem(p);
        }
        public static bool ArticleExists(string article, int excludeProductId) => Core.Context.Product.Any(x => x.Article == article && x.ProductId != excludeProductId);
        public static int? GetIdByArticle(string article) { Product p = Core.Context.Product.FirstOrDefault(x => x.Article == article); return p == null ? (int?)null : p.ProductId; }
        public static bool IsInOrder(int productId) => Core.Context.OrderItem.Any(x => x.ProductId == productId);
        public static int Insert(ProductItem item)
        {
            using (var tx = Core.Context.Database.BeginTransaction())
            {
                Unit unit = Core.Context.Unit.FirstOrDefault(x => x.UnitName == item.UnitName);
                if (unit == null) { unit = new Unit { UnitName = item.UnitName }; Core.Context.Unit.Add(unit); }
                Manufacturer manufacturer = Core.Context.Manufacturer.FirstOrDefault(x => x.ManufacturerName == item.ManufacturerName);
                if (manufacturer == null) { manufacturer = new Manufacturer { ManufacturerName = item.ManufacturerName }; Core.Context.Manufacturer.Add(manufacturer); }
                Core.Context.SaveChanges();
                Product p = FromItem(item); p.UnitId = unit.UnitId; p.ManufacturerId = manufacturer.ManufacturerId;
                Core.Context.Product.Add(p); Core.Context.SaveChanges(); tx.Commit(); return p.ProductId;
            }
        }
        public static void Update(ProductItem item)
        {
            using (var tx = Core.Context.Database.BeginTransaction())
            {
                Product p = Core.Context.Product.Find(item.ProductId);
                if (p == null) return;
                Unit unit = Core.Context.Unit.FirstOrDefault(x => x.UnitName == item.UnitName);
                if (unit == null) { unit = new Unit { UnitName = item.UnitName }; Core.Context.Unit.Add(unit); }
                Manufacturer manufacturer = Core.Context.Manufacturer.FirstOrDefault(x => x.ManufacturerName == item.ManufacturerName);
                if (manufacturer == null) { manufacturer = new Manufacturer { ManufacturerName = item.ManufacturerName }; Core.Context.Manufacturer.Add(manufacturer); }
                Core.Context.SaveChanges();
                Copy(item, p); p.UnitId = unit.UnitId; p.ManufacturerId = manufacturer.ManufacturerId;
                Core.Context.SaveChanges(); tx.Commit();
            }
        }
        public static void Delete(int productId) { Product p = Core.Context.Product.Find(productId); if (p != null) { Core.Context.Product.Remove(p); Core.Context.SaveChanges(); } }
        private static ProductItem ToItem(Product p) => new ProductItem { ProductId=p.ProductId, Article=p.Article, ProductName=p.ProductName, UnitId=p.UnitId, UnitName=p.Unit.UnitName, Price=p.Price, SupplierId=p.SupplierId, SupplierName=p.Supplier.SupplierName, ManufacturerId=p.ManufacturerId, ManufacturerName=p.Manufacturer.ManufacturerName, CategoryId=p.CategoryId, CategoryName=p.Category.CategoryName, Discount=p.Discount, StockQuantity=p.StockQuantity, Description=p.Description ?? string.Empty, PhotoPath=p.PhotoPath };
        private static Product FromItem(ProductItem x) { Product p = new Product(); Copy(x,p); return p; }
        private static void Copy(ProductItem x, Product p) { p.Article=x.Article; p.ProductName=x.ProductName; p.Price=x.Price; p.SupplierId=x.SupplierId; p.ManufacturerId=x.ManufacturerId; p.CategoryId=x.CategoryId; p.Discount=x.Discount; p.StockQuantity=x.StockQuantity; p.Description=x.Description; p.PhotoPath=x.PhotoPath; }
    }
}
