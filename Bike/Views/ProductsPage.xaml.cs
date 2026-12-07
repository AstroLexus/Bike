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
    /// Список товаров. Гость и клиент видят только каталог;
    /// менеджер дополнительно ищет, сортирует, фильтрует и открывает заказы;
    /// администратор ещё добавляет, редактирует и удаляет товары.
    /// </summary>
    public partial class ProductsPage : Page
    {
        // Индексы пунктов ComboBox сортировки
        private const int SortNone = 0;
        private const int SortStockAscending = 1;
        private const int SortStockDescending = 2;
        private const int SortPriceAscending = 3;
        private const int SortPriceDescending = 4;
        private const int SortDiscountAscending = 5;
        private const int SortDiscountDescending = 6;

        // Индексы пунктов ComboBox фильтра по скидке
        private const int FilterAll = 0;
        private const int FilterLow = 1;
        private const int FilterMiddle = 2;
        private const int FilterHigh = 3;

        private List<ProductItem> _allProducts = new List<ProductItem>();
        private bool _isReady;

        public ProductsPage()
        {
            InitializeComponent();
            ConfigureForRole();
            _isReady = true;
        }

        /// <summary>
        /// Показывает только те элементы управления, которые разрешены текущей роли.
        /// </summary>
        private void ConfigureForRole()
        {
            Visibility searchToolsVisibility = Session.CanUseSearchTools ? Visibility.Visible : Visibility.Collapsed;
            SearchPanel.Visibility = searchToolsVisibility;
            SortPanel.Visibility = searchToolsVisibility;
            FilterPanel.Visibility = searchToolsVisibility;

            OrdersButton.Visibility = Session.CanViewOrders ? Visibility.Visible : Visibility.Collapsed;

            Visibility adminVisibility = Session.IsAdmin ? Visibility.Visible : Visibility.Collapsed;
            AddProductButton.Visibility = adminVisibility;
            DeleteProductButton.Visibility = adminVisibility;
        }

        /// <summary>
        /// Срабатывает и при возврате со страницы заказов, поэтому список всегда актуален.
        /// Параметры поиска, сортировки и фильтра при этом сохраняются.
        /// </summary>
        private void Page_Loaded(object sender, RoutedEventArgs e)
        {
            LoadProducts();
        }

        private void LoadProducts()
        {
            try
            {
                _allProducts = ProductRepository.GetAll();
                ApplyView();
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Ошибка загрузки товаров: " + ex);
                Msg.Error("Не удалось загрузить список товаров из базы данных.\n\nПодробности: " + ex.Message);
            }
        }

        /// <summary>
        /// Применяет поиск, фильтр и сортировку одновременно. Вызывается при любом изменении условий,
        /// поэтому результат обновляется в реальном времени, а ранее выбранная сортировка не теряется.
        /// </summary>
        private void ApplyView()
        {
            IEnumerable<ProductItem> products = _allProducts;

            if (Session.CanUseSearchTools)
            {
                products = products.Where(product => product.MatchesSearch(SearchTextBox.Text));
                products = FilterByDiscount(products, FilterComboBox.SelectedIndex);
                products = Sort(products, SortComboBox.SelectedIndex);
            }

            List<ProductItem> visibleProducts = products.ToList();
            ProductsListBox.ItemsSource = visibleProducts;
            EmptyText.Visibility = visibleProducts.Count == 0 ? Visibility.Visible : Visibility.Collapsed;
        }

        private static IEnumerable<ProductItem> FilterByDiscount(IEnumerable<ProductItem> products, int filterIndex)
        {
            switch (filterIndex)
            {
                case FilterLow:
                    return products.Where(product => product.Discount < 12);
                case FilterMiddle:
                    return products.Where(product => product.Discount >= 12 && product.Discount < 19);
                case FilterHigh:
                    return products.Where(product => product.Discount >= 19);
                default:
                    return products;
            }
        }

        private static IEnumerable<ProductItem> Sort(IEnumerable<ProductItem> products, int sortIndex)
        {
            switch (sortIndex)
            {
                case SortStockAscending:
                    return products.OrderBy(product => product.StockQuantity);
                case SortStockDescending:
                    return products.OrderByDescending(product => product.StockQuantity);
                case SortPriceAscending:
                    return products.OrderBy(product => product.Price);
                case SortPriceDescending:
                    return products.OrderByDescending(product => product.Price);
                case SortDiscountAscending:
                    return products.OrderBy(product => product.Discount);
                case SortDiscountDescending:
                    return products.OrderByDescending(product => product.Discount);
                default:
                    return products;
            }
        }

        private void SearchTextBox_TextChanged(object sender, TextChangedEventArgs e)
        {
            if (_isReady)
            {
                ApplyView();
            }
        }

        private void SortComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (_isReady)
            {
                ApplyView();
            }
        }

        private void FilterComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (_isReady)
            {
                ApplyView();
            }
        }

        /// <summary>
        /// Двойной щелчок по карточке открывает редактирование (только администратор).
        /// </summary>
        private void ProductsListBox_MouseDoubleClick(object sender, MouseButtonEventArgs e)
        {
            if (!Session.IsAdmin)
            {
                return;
            }

            ListBoxItem clickedItem = ItemsControl.ContainerFromElement(ProductsListBox,
                e.OriginalSource as DependencyObject) as ListBoxItem;
            ProductItem product = clickedItem == null ? null : clickedItem.Content as ProductItem;

            if (product != null)
            {
                OpenEditor(product.ProductId);
            }
        }

        private void AddProductButton_Click(object sender, RoutedEventArgs e)
        {
            OpenEditor(null);
        }

        /// <summary>
        /// Открывает форму товара; одновременно может быть открыта только одна такая форма.
        /// </summary>
        private void OpenEditor(int? productId)
        {
            if (ProductEditWindow.IsOpen)
            {
                Msg.Warning("Окно редактирования товара уже открыто. Завершите работу в нём, затем откройте другое.");
                return;
            }

            try
            {
                ProductEditWindow window = new ProductEditWindow(productId);
                window.Owner = Window.GetWindow(this);

                if (window.ShowDialog() == true)
                {
                    LoadProducts();
                }
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Ошибка открытия формы товара: " + ex);
                Msg.Error("Не удалось открыть форму товара.\n\nПодробности: " + ex.Message);
            }
        }

        private void DeleteProductButton_Click(object sender, RoutedEventArgs e)
        {
            ProductItem product = ProductsListBox.SelectedItem as ProductItem;

            if (product == null)
            {
                Msg.Warning("Выберите в списке товар, который нужно удалить.");
                return;
            }

            try
            {
                if (ProductRepository.IsInOrder(product.ProductId))
                {
                    Msg.Warning("Товар «" + product.ProductName + "» входит в состав заказов, поэтому его нельзя удалить.\n"
                        + "Сначала удалите или измените заказы, содержащие этот товар.");
                    return;
                }

                if (!Msg.Confirm("Удалить товар «" + product.ProductName + "»?\nЭто действие необратимо."))
                {
                    return;
                }

                ProductRepository.Delete(product.ProductId);
                ImageService.Delete(product.PhotoPath);
                LoadProducts();
                Msg.Info("Товар удалён.");
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Ошибка удаления товара: " + ex);
                Msg.Error("Не удалось удалить товар.\n\nПодробности: " + ex.Message);
            }
        }

        private void OrdersButton_Click(object sender, RoutedEventArgs e)
        {
            NavigationService.Navigate(new OrdersPage());
        }
    }
}
