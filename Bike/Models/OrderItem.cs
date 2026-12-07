using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace VeloDrive.Models
{
    /// <summary>
    /// Заказ: данные из БД и вычисляемые свойства для карточки в списке заказов.
    /// </summary>
    public class OrderItem
    {
        public int OrderId { get; set; }

        public DateTime OrderDate { get; set; }

        public DateTime DeliveryDate { get; set; }

        public int PickupPointId { get; set; }

        public string PickupAddress { get; set; }

        public int ClientId { get; set; }

        public string ClientName { get; set; }

        public int ReceiveCode { get; set; }

        public int StatusId { get; set; }

        public string StatusName { get; set; }

        public List<OrderLine> Lines { get; set; } = new List<OrderLine>();

        /// <summary>
        /// Артикул заказа в формате «артикул, количество, артикул, количество».
        /// </summary>
        public string Composition
        {
            get { return string.Join(", ", Lines.Select(line => line.Article + ", " + line.Quantity)); }
        }

        public string CompositionLine
        {
            get { return "Артикул заказа: " + Composition; }
        }

        public string StatusLine
        {
            get { return "Статус заказа: " + StatusName; }
        }

        public string AddressLine
        {
            get { return "Адрес пункта выдачи: " + PickupAddress; }
        }

        public string OrderDateLine
        {
            get { return "Дата заказа: " + FormatDate(OrderDate); }
        }

        public string DeliveryDateText
        {
            get { return FormatDate(DeliveryDate); }
        }

        private static string FormatDate(DateTime date)
        {
            return date.ToString("dd.MM.yyyy", CultureInfo.InvariantCulture);
        }
    }
}
