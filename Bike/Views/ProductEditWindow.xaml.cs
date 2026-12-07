using Microsoft.Win32;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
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
using System.Windows.Shapes;
using VeloDrive.Data;
using VeloDrive.Models;
using VeloDrive.Services;

namespace Bike.Views
{
    /// <summary>
    /// Форма добавления и редактирования товара (доступна только администратору).
    /// </summary>
    public partial class ProductEditWindow : Window
    {
        private const decimal MaxPrice = 99999999.99m;

        private readonly int? _productId;
        private readonly ProductItem _original;
        private readonly List<LookupItem> _categories;
        private readonly List<LookupItem> _suppliers;
        private string _newPhotoSourcePath;

        /// <summary>
        /// True, пока открыто окно редактирования: второе окно открыть нельзя.
        /// </summary>
        public static bool IsOpen { get; private set; }

        /// <param name="productId">ID редактируемого товара; null — добавление нового.</param>
        public ProductEditWindow(int? productId)
        {
            InitializeComponent();
            _productId = productId;

            _categories = ReferenceRepository.GetCategories();
            _suppliers = ReferenceRepository.GetSuppliers();
            CategoryComboBox.ItemsSource = _categories;
            SupplierComboBox.ItemsSource = _suppliers;

            if (productId.HasValue)
            {
                Title = "Редактирование товара";
                _original = ProductRepository.GetById(productId.Value);

                if (_original == null)
                {
                    throw new InvalidOperationException("Товар не найден в базе данных. Возможно, он уже удалён другим пользователем.");
                }

                FillFields(_original);
            }
            else
            {
                Title = "Добавление товара";
                IdPanel.Visibility = Visibility.Collapsed;
                StockTextBox.Text = "0";
                DiscountTextBox.Text = "0";
                UnitTextBox.Text = "шт.";
                PhotoImage.Source = ImageService.Load(null);
            }

            // Флаг ставится в самом конце: если загрузка данных не удалась, окно считается не открытым
            IsOpen = true;
        }

        private void FillFields(ProductItem product)
        {
            IdTextBox.Text = product.ProductId.ToString(CultureInfo.InvariantCulture);
            ArticleTextBox.Text = product.Article;
            NameTextBox.Text = product.ProductName;
            CategoryComboBox.SelectedItem = _categories.FirstOrDefault(item => item.Id == product.CategoryId);
            DescriptionTextBox.Text = product.Description;
            ManufacturerTextBox.Text = product.ManufacturerName;
            SupplierComboBox.SelectedItem = _suppliers.FirstOrDefault(item => item.Id == product.SupplierId);
            PriceTextBox.Text = product.Price.ToString("0.##", CultureInfo.CurrentCulture);
            UnitTextBox.Text = product.UnitName;
            StockTextBox.Text = product.StockQuantity.ToString(CultureInfo.InvariantCulture);
            DiscountTextBox.Text = product.Discount.ToString(CultureInfo.InvariantCulture);
            PhotoImage.Source = ImageService.Load(product.PhotoPath);
        }

        private void Window_Closed(object sender, EventArgs e)
        {
            IsOpen = false;
        }

        private void DigitsOnly_PreviewTextInput(object sender, TextCompositionEventArgs e)
        {
            e.Handled = !e.Text.All(char.IsDigit);
        }

        private void ChoosePhotoButton_Click(object sender, RoutedEventArgs e)
        {
            OpenFileDialog dialog = new OpenFileDialog
            {
                Title = "Выбор изображения товара",
                Filter = "Изображения (*.jpg;*.jpeg;*.png;*.bmp)|*.jpg;*.jpeg;*.png;*.bmp"
            };

            if (dialog.ShowDialog(this) != true)
            {
                return;
            }

            try
            {
                PhotoImage.Source = ImageService.LoadFile(dialog.FileName);
                _newPhotoSourcePath = dialog.FileName;
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Ошибка чтения изображения: " + ex);
                Msg.Error("Не удалось открыть выбранный файл как изображение.\nВыберите файл в формате JPG, PNG или BMP.");
            }
        }

        private void SaveButton_Click(object sender, RoutedEventArgs e)
        {
            string oldPhotoPath = _original == null ? null : _original.PhotoPath;
            string newPhotoPath = null;

            try
            {
                ProductItem product = ReadAndValidate();

                if (product == null)
                {
                    return;
                }

                if (_newPhotoSourcePath != null)
                {
                    newPhotoPath = ImageService.SaveResized(_newPhotoSourcePath);
                    product.PhotoPath = newPhotoPath;
                }
                else
                {
                    product.PhotoPath = oldPhotoPath;
                }

                if (_productId.HasValue)
                {
                    product.ProductId = _productId.Value;
                    ProductRepository.Update(product);
                }
                else
                {
                    ProductRepository.Insert(product);
                }

                // Старое фото удаляем только после успешной записи в БД
                if (newPhotoPath != null)
                {
                    ImageService.Delete(oldPhotoPath);
                }

                Msg.Info("Данные товара сохранены.");
                DialogResult = true;
            }
            catch (Exception ex)
            {
                Debug.WriteLine("Ошибка сохранения товара: " + ex);

                if (newPhotoPath != null)
                {
                    ImageService.Delete(newPhotoPath);
                }

                Msg.Error("Не удалось сохранить товар. Данные не изменены.\n\nПодробности: " + ex.Message);
            }
        }

        /// <summary>
        /// Проверяет все поля формы сразу и показывает полный список ошибок.
        /// Возвращает заполненный товар или null, если есть ошибки.
        /// </summary>
        private ProductItem ReadAndValidate()
        {
            List<string> errors = new List<string>();
            ProductItem product = new ProductItem();

            product.Article = ArticleHelper.Normalize(ArticleTextBox.Text);
            product.ProductName = NameTextBox.Text.Trim();
            product.ManufacturerName = ManufacturerTextBox.Text.Trim();
            product.UnitName = UnitTextBox.Text.Trim();
            product.Description = DescriptionTextBox.Text.Trim();

            if (product.Article.Length == 0)
            {
                errors.Add("Укажите артикул товара.");
            }
            else if (ProductRepository.ArticleExists(product.Article, _productId ?? 0))
            {
                errors.Add("Товар с артикулом " + product.Article + " уже есть в каталоге. Укажите другой артикул.");
            }

            if (product.ProductName.Length == 0)
            {
                errors.Add("Укажите наименование товара.");
            }

            LookupItem category = CategoryComboBox.SelectedItem as LookupItem;
            LookupItem supplier = SupplierComboBox.SelectedItem as LookupItem;

            if (category == null)
            {
                errors.Add("Выберите категорию товара из списка.");
            }
            else
            {
                product.CategoryId = category.Id;
            }

            if (supplier == null)
            {
                errors.Add("Выберите поставщика из списка.");
            }
            else
            {
                product.SupplierId = supplier.Id;
            }

            if (product.ManufacturerName.Length == 0)
            {
                errors.Add("Укажите производителя.");
            }

            if (product.UnitName.Length == 0)
            {
                errors.Add("Укажите единицу измерения (например, шт.).");
            }

            ValidatePrice(product, errors);
            ValidateStockAndDiscount(product, errors);

            if (errors.Count > 0)
            {
                Msg.Warning("Данные не сохранены. Исправьте ошибки:\n\n• " + string.Join("\n• ", errors));
                return null;
            }

            return product;
        }

        private void ValidatePrice(ProductItem product, List<string> errors)
        {
            string text = PriceTextBox.Text.Trim().Replace(" ", string.Empty).Replace(',', '.');
            decimal price;

            if (!decimal.TryParse(text, NumberStyles.AllowLeadingSign | NumberStyles.AllowDecimalPoint,
                CultureInfo.InvariantCulture, out price))
            {
                errors.Add("Цена должна быть числом, например 15990 или 15990,50.");
            }
            else if (price < 0)
            {
                errors.Add("Цена не может быть отрицательной.");
            }
            else if (decimal.Round(price, 2) != price)
            {
                errors.Add("В цене допустимо не более двух знаков после запятой (копейки).");
            }
            else if (price > MaxPrice)
            {
                errors.Add("Цена слишком большая: максимум " + MaxPrice.ToString("N2", CultureInfo.CurrentCulture) + " руб.");
            }
            else
            {
                product.Price = price;
            }
        }

        private void ValidateStockAndDiscount(ProductItem product, List<string> errors)
        {
            int stock;
            int discount;

            if (!int.TryParse(StockTextBox.Text.Trim(), NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out stock))
            {
                errors.Add("Количество на складе должно быть целым числом.");
            }
            else if (stock < 0)
            {
                errors.Add("Количество на складе не может быть отрицательным.");
            }
            else
            {
                product.StockQuantity = stock;
            }

            if (!int.TryParse(DiscountTextBox.Text.Trim(), NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out discount))
            {
                errors.Add("Скидка должна быть целым числом процентов (0, если скидки нет).");
            }
            else if (discount < 0 || discount > 100)
            {
                errors.Add("Скидка должна быть в диапазоне от 0 до 100%.");
            }
            else
            {
                product.Discount = discount;
            }
        }
    }
}
