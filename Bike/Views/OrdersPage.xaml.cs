
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

using VeloDrive.Data;
using VeloDrive.Models;
using VeloDrive.Services;

using OrderDto = VeloDrive.Models.OrderItem;

namespace Bike.Views
{
    /// <summary>
    /// Список заказов.
    /// Менеджер только просматривает,
    /// администратор добавляет, редактирует и удаляет.
    /// </summary>
    public partial class OrdersPage : Page
    {
        public OrdersPage()
        {
            InitializeComponent();

            Visibility adminVisibility = Session.IsAdmin
                ? Visibility.Visible
                : Visibility.Collapsed;

            AddOrderButton.Visibility = adminVisibility;
            DeleteOrderButton.Visibility = adminVisibility;
        }

        // Загрузка страницы
        private void Page_Loaded(object sender, RoutedEventArgs e)
        {
            LoadOrders();
        }

        // Загрузка списка заказов
        private void LoadOrders()
        {
            try
            {
                List<OrderDto> orders = OrderRepository.GetAll();

                OrdersListBox.ItemsSource = orders;

                EmptyText.Visibility = orders.Count == 0
                    ? Visibility.Visible
                    : Visibility.Collapsed;
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Ошибка загрузки заказов: " + ex);

                Msg.Error(
                    "Не удалось загрузить список заказов.\n\nПодробности: "
                    + ex.Message);
            }
        }

        // Двойной щелчок по заказу — редактирование
        private void OrdersListBox_MouseDoubleClick(
            object sender,
            MouseButtonEventArgs e)
        {
            if (!Session.IsAdmin)
                return;

            ListBoxItem clickedItem =
                ItemsControl.ContainerFromElement(
                    OrdersListBox,
                    e.OriginalSource as DependencyObject)
                as ListBoxItem;

            OrderDto order = clickedItem == null
                ? null
                : clickedItem.Content as OrderDto;

            if (order != null)
            {
                OpenEditor(order.OrderId);
            }
        }

        // Добавление заказа
        private void AddOrderButton_Click(
            object sender,
            RoutedEventArgs e)
        {
            OpenEditor(null);
        }

        // Открытие окна добавления или редактирования
        private void OpenEditor(int? orderId)
        {
            if (OrderEditWindow.IsOpen)
            {
                Msg.Warning(
                    "Окно редактирования заказа уже открыто. " +
                    "Завершите работу в нём, затем откройте другое.");

                return;
            }

            try
            {
                OrderEditWindow window =
                    new OrderEditWindow(orderId);

                window.Owner = Window.GetWindow(this);

                if (window.ShowDialog() == true)
                {
                    LoadOrders();
                }
            }
            catch (Exception ex)
            {
                Debug.WriteLine(
                    "Ошибка открытия формы заказа: " + ex);

                Msg.Error(
                    "Не удалось открыть форму заказа.\n\nПодробности: "
                    + ex.Message);
            }
        }

        // Удаление заказа
        private void DeleteOrderButton_Click(
            object sender,
            RoutedEventArgs e)
        {
            OrderDto order =
                OrdersListBox.SelectedItem as OrderDto;

            if (order == null)
            {
                Msg.Warning(
                    "Выберите в списке заказ, который нужно удалить.");

                return;
            }

            if (!Msg.Confirm(
                "Удалить заказ № " + order.OrderId +
                " (" + order.Composition + ")?\n" +
                "Это действие необратимо."))
            {
                return;
            }

            try
            {
                OrderRepository.Delete(order.OrderId);

                LoadOrders();

                Msg.Info("Заказ удалён.");
            }
            catch (Exception ex)
            {
                Debug.WriteLine(
                    "Ошибка удаления заказа: " + ex);

                Msg.Error(
                    "Не удалось удалить заказ.\n\nПодробности: "
                    + ex.Message);
            }
        }
    }
}
