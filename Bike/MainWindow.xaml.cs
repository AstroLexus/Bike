using Bike.Views;
using System;
using System.Collections.Generic;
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
using VeloDrive.Models;

namespace Bike
{
    /// <summary>
    /// Главное окно: шапка (логотип, заголовок, ФИО) и Frame, в котором переключаются страницы.
    /// </summary>
    public partial class MainWindow : Window
    {
        private const string AppTitle = "ВелосипедДрайв";

        public MainWindow()
        {
            InitializeComponent();
            MainFrame.Navigated += MainFrameNavigated;
            MainFrame.Navigate(new LoginPage());
        }

        /// <summary>
        /// Обновляет заголовок окна, шапку и доступность кнопок под текущую страницу.
        /// </summary>
        private void MainFrameNavigated(object sender, NavigationEventArgs e)
        {
            bool isLogin = e.Content is LoginPage;

            if (isLogin)
            {
                // Вход — начало работы: прежняя история переходов больше не нужна
                while (MainFrame.CanGoBack)
                {
                    MainFrame.RemoveBackEntry();
                }
            }

            Page page = e.Content as Page;
            string pageTitle = page == null ? string.Empty : page.Title;

            Title = AppTitle + " — " + pageTitle;
            HeaderTitleText.Text = pageTitle;
            UserNameText.Text = Session.DisplayName;
            UserNameText.Visibility = isLogin ? Visibility.Collapsed : Visibility.Visible;
            LogoutButton.Visibility = isLogin ? Visibility.Collapsed : Visibility.Visible;
            BackButton.Visibility = isLogin ? Visibility.Collapsed : Visibility.Visible;
        }

        /// <summary>
        /// Со списка товаров «Назад» возвращает на окно входа (выход из учётной записи),
        /// с остальных страниц — на предыдущую.
        /// </summary>
        private void BackButton_Click(object sender, RoutedEventArgs e)
        {
            if (MainFrame.Content is ProductsPage)
            {
                SignOut();
            }
            else if (MainFrame.CanGoBack)
            {
                MainFrame.GoBack();
            }
        }

        private void LogoutButton_Click(object sender, RoutedEventArgs e)
        {
            SignOut();
        }

        private void SignOut()
        {
            Session.SignOut();
            MainFrame.Navigate(new LoginPage());
        }
    }
}
