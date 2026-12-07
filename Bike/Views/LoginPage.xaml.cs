using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;
using VeloDrive.Data;
using VeloDrive.Models;
using VeloDrive.Services;

namespace Bike.Views
{
    /// <summary>
    /// Окно входа: вход по логину и паролю из БД или просмотр товаров в роли гостя.
    /// </summary>
    public partial class LoginPage : Page
    {
        public LoginPage()
        {
            InitializeComponent();
        }

        private void LoginButton_Click(object sender, RoutedEventArgs e)
        {
            string login = LoginTextBox.Text.Trim();
            string password = PasswordBox.Password;

            if (login.Length == 0 || password.Length == 0)
            {
                Msg.Warning("Введите логин и пароль. Если учётной записи нет, нажмите «Войти как гость».");
                return;
            }

            try
            {
                User user = UserRepository.Authenticate(login, password);

                if (user == null)
                {
                    Msg.Error("Неверный логин или пароль. Проверьте раскладку клавиатуры и регистр символов и повторите ввод.");
                    PasswordBox.Clear();
                    PasswordBox.Focus();
                    return;
                }

                Session.SignIn(user);
                NavigationService.Navigate(new ProductsPage());
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Ошибка авторизации: " + ex);
                Msg.Error("Не удалось подключиться к базе данных.\n"
                    + "Убедитесь, что SQL Server запущен и скрипт db/schema.sql выполнен.\n\nПодробности: " + ex.Message);
            }
        }

        private void GuestButton_Click(object sender, RoutedEventArgs e)
        {
            Session.SignOut();
            NavigationService.Navigate(new ProductsPage());
        }
    }
}
