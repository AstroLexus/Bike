namespace VeloDrive.Models
{
    /// <summary>
    /// Текущий сеанс: кто вошёл в систему и какие возможности ему доступны.
    /// </summary>
    public static class Session
    {
        public const string AdminRole = "Администратор";
        public const string ManagerRole = "Менеджер";
        public const string ClientRole = "Авторизированный клиент";

        private static User _currentUser;

        public static string DisplayName
        {
            get { return _currentUser == null ? "Гость" : _currentUser.FullName; }
        }

        public static bool IsAdmin
        {
            get { return _currentUser != null && _currentUser.RoleName == AdminRole; }
        }

        public static bool IsManager
        {
            get { return _currentUser != null && _currentUser.RoleName == ManagerRole; }
        }

        /// <summary>
        /// Поиск, сортировка и фильтрация доступны менеджеру и администратору.
        /// </summary>
        public static bool CanUseSearchTools
        {
            get { return IsAdmin || IsManager; }
        }

        public static bool CanViewOrders
        {
            get { return IsAdmin || IsManager; }
        }

        public static void SignIn(User user)
        {
            _currentUser = user;
        }

        /// <summary>
        /// Сбрасывает сеанс; без пользователя приложение работает в роли гостя.
        /// </summary>
        public static void SignOut()
        {
            _currentUser = null;
        }
    }
}
