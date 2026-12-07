                    using System;
                    using System.Globalization;
                    using System.Linq;
                    using System.Windows.Media;
                    using VeloDrive.Services;

                    namespace VeloDrive.Models
                    {
                        /// <summary>
                        /// Товар: данные из БД плюс вычисляемые свойства для отображения карточки в списке.
                        /// </summary>
                        public class ProductItem
                        {
                            private static readonly CultureInfo RussianCulture = new CultureInfo("ru-RU");
                            private static readonly Brush HighDiscountBrush = CreateBrush("#483D8B");
                            private static readonly Brush OutOfStockBrush = CreateBrush("#D3D3D3");

                            private ImageSource _photo;

                            public int ProductId { get; set; }

                            public string Article { get; set; }

                            public string ProductName { get; set; }

                            public int UnitId { get; set; }

                            public string UnitName { get; set; }

                            public decimal Price { get; set; }

                            public int SupplierId { get; set; }

                            public string SupplierName { get; set; }

                            public int ManufacturerId { get; set; }

                            public string ManufacturerName { get; set; }

                            public int CategoryId { get; set; }

                            public string CategoryName { get; set; }

                            public int Discount { get; set; }

                            public int StockQuantity { get; set; }

                            public string Description { get; set; }

                            /// <summary>
                            /// Относительный путь к фото (например, Images/1.jpg); null — фото нет.
                            /// </summary>
                            public string PhotoPath { get; set; }

                            public decimal FinalPrice
                            {
                                get { return Math.Round(Price * (100 - Discount) / 100m, 2, MidpointRounding.AwayFromZero); }
                            }

                            public bool HasDiscount
                            {
                                get { return Discount > 0; }
                            }

                            public string Title
                            {
                                get { return CategoryName + " | " + ProductName; }
                            }

                            public string DescriptionLine
                            {
                                get { return "Описание товара: " + Description; }
                            }

                            public string ManufacturerLine
                            {
                                get { return "Производитель: " + ManufacturerName; }
                            }

                            public string SupplierLine
                            {
                                get { return "Поставщик: " + SupplierName; }
                            }

                            public string UnitLine
                            {
                                get { return "Единица измерения: " + UnitName; }
                            }

                            public string StockLine
                            {
                                get { return "Количество на складе: " + StockQuantity; }
                            }

                            public string DiscountText
                            {
                                get { return Discount + "%"; }
                            }

                            public string OldPriceText
                            {
                                get { return FormatMoney(Price); }
                            }

                            public string FinalPriceText
                            {
                                get { return FormatMoney(HasDiscount ? FinalPrice : Price); }
                            }

                            /// <summary>
                            /// Фон карточки. Нет на складе — серый; иначе скидка больше 15% — #483D8B.
                            /// Если условия совпали (скидка больше 15% и остаток 0), приоритет у серого:
                            /// товар недоступен для заказа.
                            /// </summary>
                            public Brush RowBrush
                            {
                                get
                                {
                                    if (StockQuantity <= 0)
                                    {
                                        return OutOfStockBrush;
                                    }

                                    return Discount > 15 ? HighDiscountBrush : Brushes.White;
                                }
                            }

                            public ImageSource Photo
                            {
                                get
                                {
                                    if (_photo == null)
                                    {
                                        _photo = ImageService.Load(PhotoPath);
                                    }

                                    return _photo;
                                }
                            }

                            /// <summary>
                            /// Проверяет, что каждое слово запроса встречается хотя бы в одном текстовом поле товара.
                            /// </summary>
                            public bool MatchesSearch(string query)
                            {
                                if (string.IsNullOrWhiteSpace(query))
                                {
                                    return true;
                                }

                                string[] words = query.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                                string[] fields =
                                {
                                    Article, ProductName, CategoryName, Description, ManufacturerName, SupplierName, UnitName
                                };

                                return words.All(word => fields.Any(field => field != null
                                    && field.IndexOf(word, StringComparison.CurrentCultureIgnoreCase) >= 0));
                            }

                            private static string FormatMoney(decimal value)
                            {
                                return string.Format(RussianCulture, "{0:N2} руб.", value);
                            }

                            private static Brush CreateBrush(string hexColor)
                            {
                                SolidColorBrush brush = new SolidColorBrush((Color)ColorConverter.ConvertFromString(hexColor));
                                brush.Freeze();
                                return brush;
                            }
                        }
                    }
