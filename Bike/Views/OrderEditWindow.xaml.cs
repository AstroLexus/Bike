
using Bike;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using VeloDrive.Data;
using VeloDrive.Models;
using VeloDrive.Services;
using OrderDto = VeloDrive.Models.OrderItem;
using OrderLineDto = VeloDrive.Models.OrderLine;

namespace Bike.Views
{
    /// <summary>
    /// Форма добавления и редактирования заказа.
    /// </summary>
    public partial class OrderEditWindow : Window
    {
        private readonly int? _orderId;

        private readonly List<LookupItem> _statuses;
        private readonly List<LookupItem> _pickupPoints;
        private readonly List<LookupItem> _clients;

        public static bool IsOpen { get; private set; }

        public OrderEditWindow(int? orderId)
        {
            InitializeComponent();

            _orderId = orderId;

            _statuses = ReferenceRepository.GetOrderStatuses();
            _pickupPoints = ReferenceRepository.GetPickupPoints();
            _clients = ReferenceRepository.GetClients();

            StatusComboBox.ItemsSource = _statuses;
            PickupPointComboBox.ItemsSource = _pickupPoints;
            ClientComboBox.ItemsSource = _clients;

            if (orderId.HasValue)
            {
                Title = "Редактирование заказа";

                OrderDto order = OrderRepository.GetById(orderId.Value);

                if (order == null)
                {
                    throw new InvalidOperationException(
                        "Заказ не найден в базе данных. Возможно, он уже удалён.");
                }

                FillFields(order);
            }
            else
            {
                Title = "Добавление заказа";

                IdPanel.Visibility = Visibility.Collapsed;
                CodePanel.Visibility = Visibility.Collapsed;

                OrderDatePicker.SelectedDate = DateTime.Today;
                DeliveryDatePicker.SelectedDate = DateTime.Today.AddDays(7);
            }

            IsOpen = true;
        }

        // Заполнение полей при редактировании
        private void FillFields(OrderDto order)
        {
            IdTextBox.Text = order.OrderId.ToString(
                CultureInfo.InvariantCulture);

            CompositionTextBox.Text = order.Composition;

            StatusComboBox.SelectedItem =
                _statuses.FirstOrDefault(x => x.Id == order.StatusId);

            PickupPointComboBox.SelectedItem =
                _pickupPoints.FirstOrDefault(x => x.Id == order.PickupPointId);

            ClientComboBox.SelectedItem =
                _clients.FirstOrDefault(x => x.Id == order.ClientId);

            OrderDatePicker.SelectedDate = order.OrderDate;
            DeliveryDatePicker.SelectedDate = order.DeliveryDate;

            CodeTextBox.Text = order.ReceiveCode.ToString(
                CultureInfo.InvariantCulture);
        }

        private void Window_Closed(object sender, EventArgs e)
        {
            IsOpen = false;
        }

        // Сохранение заказа
        private void SaveButton_Click(object sender, RoutedEventArgs e)
        {
            OrderDto order = ReadAndValidate();

            if (order == null)
                return;

            try
            {
                string error = OrderRepository.Save(order);

                if (error != null)
                {
                    Msg.Warning(error);
                    return;
                }

                Msg.Info("Данные заказа сохранены.");

                DialogResult = true;
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Ошибка сохранения заказа: " + ex);

                Msg.Error(
                    "Не удалось сохранить заказ. Данные не изменены.\n\n" +
                    "Подробности: " + ex.Message);
            }
        }

        // Проверка и получение данных формы
        private OrderDto ReadAndValidate()
        {
            List<string> errors = new List<string>();

            OrderDto order = new OrderDto
            {
                OrderId = _orderId ?? 0
            };

            List<OrderLineDto> lines;
            string compositionError;

            if (OrderParser.TryParse(
                CompositionTextBox.Text,
                out lines,
                out compositionError))
            {
                order.Lines = lines;
            }
            else
            {
                errors.Add(compositionError);
            }

            LookupItem status =
                StatusComboBox.SelectedItem as LookupItem;

            LookupItem pickupPoint =
                PickupPointComboBox.SelectedItem as LookupItem;

            LookupItem client =
                ClientComboBox.SelectedItem as LookupItem;

            if (status == null)
            {
                errors.Add("Выберите статус заказа из списка.");
            }
            else
            {
                order.StatusId = status.Id;
            }

            if (pickupPoint == null)
            {
                errors.Add("Выберите адрес пункта выдачи из списка.");
            }
            else
            {
                order.PickupPointId = pickupPoint.Id;
            }

            if (client == null)
            {
                errors.Add("Выберите клиента из списка.");
            }
            else
            {
                order.ClientId = client.Id;
            }

            DateTime? orderDate =
                OrderDatePicker.SelectedDate;

            DateTime? deliveryDate =
                DeliveryDatePicker.SelectedDate;

            if (orderDate == null)
            {
                errors.Add("Укажите дату заказа.");
            }

            if (deliveryDate == null)
            {
                errors.Add("Укажите дату выдачи.");
            }

            if (orderDate != null && deliveryDate != null)
            {
                if (deliveryDate.Value < orderDate.Value)
                {
                    errors.Add(
                        "Дата выдачи не может быть раньше даты заказа. " +
                        "Измените одну из дат.");
                }
                else
                {
                    order.OrderDate = orderDate.Value;
                    order.DeliveryDate = deliveryDate.Value;
                }
            }

            if (errors.Count > 0)
            {
                Msg.Warning(
                    "Данные не сохранены. Исправьте ошибки:\n\n• " +
                    string.Join("\n• ", errors));

                return null;
            }

            return order;
        }
    }
}
