namespace VeloDrive.Models
{
    /// <summary>
    /// Строка состава заказа: артикул товара и количество.
    /// </summary>
    public class OrderLine
    {
        public string Article { get; set; }

        public int Quantity { get; set; }
    }
}
