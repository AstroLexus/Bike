using System.Collections.Generic;
using VeloDrive.Models;

namespace VeloDrive.Services
{
    /// <summary>
    /// Разбор состава заказа из строки вида «A112T4, 2, G843H5, 2».
    /// </summary>
    public static class OrderParser
    {
        /// <summary>
        /// Возвращает true, если строка корректна. Иначе в error записано, что именно исправить.
        /// </summary>
        public static bool TryParse(string text, out List<OrderLine> lines, out string error)
        {
            lines = new List<OrderLine>();
            error = null;

            if (string.IsNullOrWhiteSpace(text))
            {
                error = "Укажите состав заказа в формате: артикул, количество, артикул, количество "
                    + "(например, A112T4, 2, G843H5, 1).";
                return false;
            }

            string[] parts = text.Split(',');

            if (parts.Length % 2 != 0)
            {
                error = "Состав заказа должен состоять из пар «артикул, количество». "
                    + "Проверьте, что после каждого артикула указано количество.";
                return false;
            }

            for (int i = 0; i < parts.Length; i += 2)
            {
                string article = ArticleHelper.Normalize(parts[i]);
                int quantity;

                if (article.Length == 0)
                {
                    error = "В составе заказа пропущен артикул (позиция " + (i / 2 + 1) + ").";
                    return false;
                }

                if (!int.TryParse(parts[i + 1].Trim(), out quantity) || quantity <= 0)
                {
                    error = "Количество для артикула " + article + " должно быть целым числом больше нуля.";
                    return false;
                }

                lines.Add(new OrderLine { Article = article, Quantity = quantity });
            }

            return true;
        }
    }
}
