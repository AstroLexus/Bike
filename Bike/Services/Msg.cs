using System.Windows;

namespace VeloDrive.Services
{
    /// <summary>
    /// Окна сообщений с единым заголовком и пиктограммой для каждого типа события.
    /// </summary>
    public static class Msg
    {
        public static void Info(string text)
        {
            MessageBox.Show(text, "Информация", MessageBoxButton.OK, MessageBoxImage.Information);
        }

        public static void Warning(string text)
        {
            MessageBox.Show(text, "Предупреждение", MessageBoxButton.OK, MessageBoxImage.Warning);
        }

        public static void Error(string text)
        {
            MessageBox.Show(text, "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
        }

        /// <summary>
        /// Запрос подтверждения необратимой операции. Возвращает true, если выбрано «Да».
        /// </summary>
        public static bool Confirm(string text)
        {
            MessageBoxResult result = MessageBox.Show(text, "Подтверждение",
                MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No);
            return result == MessageBoxResult.Yes;
        }
    }
}
