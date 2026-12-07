namespace VeloDrive.Models
{
    /// <summary>
    /// Авторизованный пользователь системы.
    /// </summary>
    public class User
    {
        public int UserAccountId { get; set; }

        public string FullName { get; set; }

        public string RoleName { get; set; }
    }
}
