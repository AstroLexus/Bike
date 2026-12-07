
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using Bike;
using Bike.Data;
using VeloDrive.Models;

namespace VeloDrive.Data
{
    public static class ProductRepository
    {
        // Получение всех товаров
        public static List<ProductItem> GetAll()
        {
            return Core.Context.Product
                .Include(x => x.Unit)
                .Include(x => x.Supplier)
                .Include(x => x.Manufacturer)
                .Include(x => x.Category)
                .OrderBy(x => x.ProductId)
                .ToList()
                .Select(x => ToItem(x))
                .ToList();
        }

        // Получение товара по ID
        public static ProductItem GetById(int productId)
        {
            Product p = Core.Context.Product
                .Include(x => x.Unit)
                .Include(x => x.Supplier)
                .Include(x => x.Manufacturer)
                .Include(x => x.Category)
                .FirstOrDefault(x => x.ProductId == productId);

            return p == null ? null : ToItem(p);
        }

        // Проверка существования артикула
        public static bool ArticleExists(string article, int excludeProductId)
        {
            return Core.Context.Product.Any(x =>
                x.Article == article &&
                x.ProductId != excludeProductId);
        }

        // Получение ID товара по артикулу
        public static int? GetIdByArticle(string article)
        {
            Product p = Core.Context.Product
                .FirstOrDefault(x => x.Article == article);

            return p == null ? (int?)null : p.ProductId;
        }

        // Проверка, используется ли товар в заказе
        public static bool IsInOrder(int productId)
        {
            return Core.Context.OrderItem.Any(x =>
                x.ProductId == productId);
        }

        // Добавление товара
        public static int Insert(ProductItem item)
        {
            Unit unit = Core.Context.Unit
                .FirstOrDefault(x => x.UnitName == item.UnitName);

            if (unit == null)
            {
                unit = new Unit
                {
                    UnitName = item.UnitName
                };

                Core.Context.Unit.Add(unit);
            }

            Manufacturer manufacturer = Core.Context.Manufacturer
                .FirstOrDefault(x =>
                    x.ManufacturerName == item.ManufacturerName);

            if (manufacturer == null)
            {
                manufacturer = new Manufacturer
                {
                    ManufacturerName = item.ManufacturerName
                };

                Core.Context.Manufacturer.Add(manufacturer);
            }

            Product p = FromItem(item);

            // Связи с единицей измерения и производителем
            p.Unit = unit;
            p.Manufacturer = manufacturer;

            Core.Context.Product.Add(p);

            Core.Context.SaveChanges();

            return p.ProductId;
        }

        // Редактирование товара
        public static void Update(ProductItem item)
        {
            Product p = Core.Context.Product
                .FirstOrDefault(x => x.ProductId == item.ProductId);

            if (p == null)
                return;

            Unit unit = Core.Context.Unit
                .FirstOrDefault(x => x.UnitName == item.UnitName);

            if (unit == null)
            {
                unit = new Unit
                {
                    UnitName = item.UnitName
                };

                Core.Context.Unit.Add(unit);
            }

            Manufacturer manufacturer = Core.Context.Manufacturer
                .FirstOrDefault(x =>
                    x.ManufacturerName == item.ManufacturerName);

            if (manufacturer == null)
            {
                manufacturer = new Manufacturer
                {
                    ManufacturerName = item.ManufacturerName
                };

                Core.Context.Manufacturer.Add(manufacturer);
            }

            Copy(item, p);

            p.Unit = unit;
            p.Manufacturer = manufacturer;

            Core.Context.SaveChanges();
        }

        // Удаление товара
        public static void Delete(int productId)
        {
            Product p = Core.Context.Product.Find(productId);

            if (p != null)
            {
                Core.Context.Product.Remove(p);
                Core.Context.SaveChanges();
            }
        }

        // Преобразование сущности в DTO
        private static ProductItem ToItem(Product p)
        {
            return new ProductItem
            {
                ProductId = p.ProductId,
                Article = p.Article,
                ProductName = p.ProductName,

                UnitId = p.UnitId,
                UnitName = p.Unit.UnitName,

                Price = p.Price,

                SupplierId = p.SupplierId,
                SupplierName = p.Supplier.SupplierName,

                ManufacturerId = p.ManufacturerId,
                ManufacturerName = p.Manufacturer.ManufacturerName,

                CategoryId = p.CategoryId,
                CategoryName = p.Category.CategoryName,

                Discount = p.Discount,
                StockQuantity = p.StockQuantity,

                Description = p.Description ?? string.Empty,
                PhotoPath = p.PhotoPath
            };
        }

        // Создание сущности товара
        private static Product FromItem(ProductItem x)
        {
            Product p = new Product();

            Copy(x, p);

            return p;
        }

        // Копирование данных DTO в сущность
        private static void Copy(ProductItem x, Product p)
        {
            p.Article = x.Article;
            p.ProductName = x.ProductName;
            p.Price = x.Price;

            p.SupplierId = x.SupplierId;
            p.CategoryId = x.CategoryId;

            p.Discount = x.Discount;
            p.StockQuantity = x.StockQuantity;

            p.Description = x.Description;
            p.PhotoPath = x.PhotoPath;
        }
    }
}
