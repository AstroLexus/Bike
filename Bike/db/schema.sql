/*
  ООО «СтройМатериалы» — создание БД для приложения WPF.
  Выполнить в SQL Server Management Studio под учётной записью с правами CREATE DATABASE.
*/
IF DB_ID(N'Stroymaterialy') IS NULL
    CREATE DATABASE [Stroymaterialy];
GO
USE [Stroymaterialy];
GO

-- Справочники
CREATE TABLE dbo.Role (
    RoleId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Role PRIMARY KEY,
    RoleName nvarchar(50) NOT NULL
);
CREATE TABLE dbo.OrderStatus (
    OrderStatusId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderStatus PRIMARY KEY,
    OrderStatusName nvarchar(50) NOT NULL
);
CREATE TABLE dbo.Unit (
    UnitId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Unit PRIMARY KEY,
    UnitName nvarchar(20) NOT NULL
);
CREATE TABLE dbo.Category (
    CategoryId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Category PRIMARY KEY,
    CategoryName nvarchar(100) NOT NULL
);
CREATE TABLE dbo.Manufacturer (
    ManufacturerId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Manufacturer PRIMARY KEY,
    ManufacturerName nvarchar(100) NOT NULL
);
CREATE TABLE dbo.Supplier (
    SupplierId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Supplier PRIMARY KEY,
    SupplierName nvarchar(100) NOT NULL
);
CREATE TABLE dbo.PickupPoint (
    PickupPointId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_PickupPoint PRIMARY KEY,
    Address nvarchar(200) NOT NULL
);
CREATE TABLE dbo.UserAccount (
    UserAccountId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_UserAccount PRIMARY KEY,
    RoleId int NOT NULL,
    FullName nvarchar(150) NOT NULL,
    Login nvarchar(100) NOT NULL,
    Password nvarchar(100) NOT NULL,
    CONSTRAINT FK_UserAccount_Role FOREIGN KEY (RoleId) REFERENCES dbo.Role(RoleId),
    CONSTRAINT UQ_UserAccount_Login UNIQUE(Login)
);
CREATE TABLE dbo.Product (
    ProductId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Product PRIMARY KEY,
    Article nvarchar(20) NOT NULL,
    ProductName nvarchar(250) NOT NULL,
    UnitId int NOT NULL,
    Price decimal(10,2) NOT NULL,
    SupplierId int NOT NULL,
    ManufacturerId int NOT NULL,
    CategoryId int NOT NULL,
    Discount int NOT NULL CONSTRAINT DF_Product_Discount DEFAULT(0),
    StockQuantity int NOT NULL CONSTRAINT DF_Product_Stock DEFAULT(0),
    Description nvarchar(max) NULL,
    PhotoPath nvarchar(260) NULL,
    CONSTRAINT FK_Product_Unit FOREIGN KEY (UnitId) REFERENCES dbo.Unit(UnitId),
    CONSTRAINT FK_Product_Supplier FOREIGN KEY (SupplierId) REFERENCES dbo.Supplier(SupplierId),
    CONSTRAINT FK_Product_Manufacturer FOREIGN KEY (ManufacturerId) REFERENCES dbo.Manufacturer(ManufacturerId),
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryId) REFERENCES dbo.Category(CategoryId),
    CONSTRAINT UQ_Product_Article UNIQUE(Article),
    CONSTRAINT CK_Product_Price CHECK(Price >= 0),
    CONSTRAINT CK_Product_Discount CHECK(Discount BETWEEN 0 AND 100),
    CONSTRAINT CK_Product_Stock CHECK(StockQuantity >= 0)
);
CREATE TABLE dbo.CustomerOrder (
    CustomerOrderId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerOrder PRIMARY KEY,
    OrderDate date NOT NULL,
    DeliveryDate date NOT NULL,
    PickupPointId int NOT NULL,
    UserAccountId int NOT NULL,
    ReceiveCode int NOT NULL,
    OrderStatusId int NOT NULL,
    CONSTRAINT FK_CustomerOrder_PickupPoint FOREIGN KEY (PickupPointId) REFERENCES dbo.PickupPoint(PickupPointId),
    CONSTRAINT FK_CustomerOrder_UserAccount FOREIGN KEY (UserAccountId) REFERENCES dbo.UserAccount(UserAccountId),
    CONSTRAINT FK_CustomerOrder_OrderStatus FOREIGN KEY (OrderStatusId) REFERENCES dbo.OrderStatus(OrderStatusId)
);
CREATE TABLE dbo.OrderItem (
    OrderItemId int IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderItem PRIMARY KEY,
    CustomerOrderId int NOT NULL,
    ProductId int NOT NULL,
    Quantity int NOT NULL,
    CONSTRAINT FK_OrderItem_CustomerOrder FOREIGN KEY (CustomerOrderId) REFERENCES dbo.CustomerOrder(CustomerOrderId),
    CONSTRAINT FK_OrderItem_Product FOREIGN KEY (ProductId) REFERENCES dbo.Product(ProductId),
    CONSTRAINT CK_OrderItem_Quantity CHECK(Quantity > 0)
);
GO

-- ============================================================
-- Заполнение базы данных демонстрационными данными
-- ============================================================

USE [Stroymaterialy];
GO
-- Импорт демонстрационных данных из приложенных к заданию XLSX.
INSERT dbo.Role(RoleName) VALUES (N'Администратор'), (N'Менеджер'), (N'Авторизированный клиент');
INSERT dbo.OrderStatus(OrderStatusName) VALUES (N'Завершен'), (N'Новый');
INSERT dbo.Unit(UnitName) VALUES (N'шт.');
INSERT dbo.Category(CategoryName) VALUES (N'Защита лица, глаз, головы'), (N'Общестроительные материалы'), (N'Ручной инструмент'), (N'Стеновые и фасадные материалы'), (N'Сухие строительные смеси и гидроизоляция');
INSERT dbo.Manufacturer(ManufacturerName) VALUES (N'Armero'), (N'Delta'), (N'Hesler'), (N'Husqvarna'), (N'KILIMGRIN'), (N'Knauf'), (N'MixMaster'), (N'RUIZ'), (N'Vinylon'), (N'Weber'), (N'Wenzo Roma'), (N'ВОЛМА'), (N'Изостронг'), (N'Исток'), (N'ЛСР'), (N'М500'), (N'Павловский завод');
INSERT dbo.Supplier(SupplierName) VALUES (N'Armero'), (N'Delta'), (N'Hesler'), (N'Husqvarna'), (N'KILIMGRIN'), (N'Knauf'), (N'MixMaster'), (N'RUIZ'), (N'Vinylon'), (N'Weber'), (N'Wenzo Roma'), (N'ВОЛМА'), (N'Изостронг'), (N'Исток'), (N'ЛСР'), (N'М500'), (N'Павловский завод');
INSERT dbo.PickupPoint(Address) VALUES
(N'420151, г. Лесной, ул. Вишневая, 32'),
(N'125061, г. Лесной, ул. Подгорная, 8'),
(N'630370, г. Лесной, ул. Шоссейная, 24'),
(N'400562, г. Лесной, ул. Зеленая, 32'),
(N'614510, г. Лесной, ул. Маяковского, 47'),
(N'410542, г. Лесной, ул. Светлая, 46'),
(N'620839, г. Лесной, ул. Цветочная, 8'),
(N'443890, г. Лесной, ул. Коммунистическая, 1'),
(N'603379, г. Лесной, ул. Спортивная, 46'),
(N'603721, г. Лесной, ул. Гоголя, 41'),
(N'410172, г. Лесной, ул. Северная, 13'),
(N'614611, г. Лесной, ул. Молодежная, 50'),
(N'454311, г.Лесной, ул. Новая, 19'),
(N'660007, г.Лесной, ул. Октябрьская, 19'),
(N'603036, г. Лесной, ул. Садовая, 4'),
(N'394060, г.Лесной, ул. Фрунзе, 43'),
(N'410661, г. Лесной, ул. Школьная, 50'),
(N'625590, г. Лесной, ул. Коммунистическая, 20'),
(N'625683, г. Лесной, ул. 8 Марта'),
(N'450983, г.Лесной, ул. Комсомольская, 26'),
(N'394782, г. Лесной, ул. Чехова, 3'),
(N'603002, г. Лесной, ул. Дзержинского, 28'),
(N'450558, г. Лесной, ул. Набережная, 30'),
(N'344288, г. Лесной, ул. Чехова, 1'),
(N'614164, г.Лесной,  ул. Степная, 30'),
(N'394242, г. Лесной, ул. Коммунистическая, 43'),
(N'660540, г. Лесной, ул. Солнечная, 25'),
(N'125837, г. Лесной, ул. Шоссейная, 40'),
(N'125703, г. Лесной, ул. Партизанская, 49'),
(N'625283, г. Лесной, ул. Победы, 46'),
(N'614753, г. Лесной, ул. Полевая, 35'),
(N'426030, г. Лесной, ул. Маяковского, 44'),
(N'450375, г. Лесной ул. Клубная, 44'),
(N'625560, г. Лесной, ул. Некрасова, 12'),
(N'630201, г. Лесной, ул. Комсомольская, 17'),
(N'190949, г. Лесной, ул. Мичурина, 26');
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Ворсин Петр Евгеньевич', N'94d5ous@gmail.com', N'uzWC67' FROM dbo.Role WHERE RoleName=N'Администратор';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Старикова Елена Павловна', N'uth4iz@mail.com', N'2L6KZG' FROM dbo.Role WHERE RoleName=N'Администратор';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Одинцов Серафим Артёмович', N'yzls62@outlook.com', N'JlFRCZ' FROM dbo.Role WHERE RoleName=N'Администратор';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Степанов Михаил Артёмович', N'1diph5e@tutanota.com', N'8ntwUp' FROM dbo.Role WHERE RoleName=N'Менеджер';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Ворсин Петр Евгеньевич', N'tjde7c@yahoo.com', N'YOyhfR' FROM dbo.Role WHERE RoleName=N'Менеджер';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Старикова Елена Павловна', N'wpmrc3do@tutanota.com', N'RSbvHv' FROM dbo.Role WHERE RoleName=N'Менеджер';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Михайлюк Анна Вячеславовна', N'5d4zbu@tutanota.com', N'rwVDh9' FROM dbo.Role WHERE RoleName=N'Авторизированный клиент';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Ситдикова Елена Анатольевна', N'ptec8ym@yahoo.com', N'LdNyos' FROM dbo.Role WHERE RoleName=N'Авторизированный клиент';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Никифорова Весения Николаевна', N'1qz4kw@mail.com', N'gynQMT' FROM dbo.Role WHERE RoleName=N'Авторизированный клиент';
INSERT dbo.UserAccount(RoleId, FullName, Login, Password) SELECT RoleId, N'Сазонов Руслан Германович', N'4np6se@mail.com', N'AtnDjr' FROM dbo.Role WHERE RoleName=N'Авторизированный клиент';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'PMEZMH', N'Цемент', u.UnitId, 440.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 8, 34, N'Цемент Евроцемент М500 Д0 ЦЕМ I 42,5 50 кг', N'Images/PMEZMH.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'М500' AND m.ManufacturerName=N'М500' AND c.CategoryName=N'Общестроительные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'BPV4MM', N'Пленка техническая', u.UnitId, 8.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 8, 2, N'Пленка техническая полиэтиленовая Изостронг 60 мк 3 м рукав 1,5 м, пог.м', N'Images/BPV4MM.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Изостронг' AND m.ManufacturerName=N'Изостронг' AND c.CategoryName=N'Общестроительные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'JVL42J', N'Пленка техническая', u.UnitId, 13.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 4, 34, N'Пленка техническая полиэтиленовая Изостронг 100 мк 3 м рукав 1,5 м, пог.м', N'Images/JVL42J.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Изостронг' AND m.ManufacturerName=N'Изостронг' AND c.CategoryName=N'Общестроительные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'F895RB', N'Песок строительный', u.UnitId, 102.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 6, 7, N'Песок строительный 50 кг', N'Images/F895RB.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Knauf' AND m.ManufacturerName=N'Knauf' AND c.CategoryName=N'Общестроительные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'3XBOTN', N'Керамзит фракция', u.UnitId, 110.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 5, 21, N'Керамзит фракция 10-20 мм 0,05 куб.м', N'Images/3XBOTN.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'MixMaster' AND m.ManufacturerName=N'MixMaster' AND c.CategoryName=N'Общестроительные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'3L7RCZ', N'Газобетон', u.UnitId, 7400.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 2, 20, N'Газобетон ЛСР 100х250х625 мм D400', N'Images/3L7RCZ.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'ЛСР' AND m.ManufacturerName=N'ЛСР' AND c.CategoryName=N'Стеновые и фасадные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'S72AM3', N'Пазогребневая плита', u.UnitId, 500.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 5, 35, N'Пазогребневая плита ВОЛМА Гидро 667х500х80 мм полнотелая', N'Images/S72AM3.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'ВОЛМА' AND m.ManufacturerName=N'ВОЛМА' AND c.CategoryName=N'Стеновые и фасадные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'2G3280', N'Угол наружный', u.UnitId, 795.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 9, 20, N'Угол наружный Vinylon 3050 мм серо-голубой', N'Images/2G3280.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Vinylon' AND m.ManufacturerName=N'Vinylon' AND c.CategoryName=N'Стеновые и фасадные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'MIO8YV', N'Кирпич', u.UnitId, 30.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 9, 31, N'Кирпич рядовой Боровичи полнотелый М150 250х120х65 мм 1NF', N'Images/MIO8YV.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'ВОЛМА' AND m.ManufacturerName=N'ВОЛМА' AND c.CategoryName=N'Стеновые и фасадные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'UER2QD', N'Скоба для пазогребневой плиты', u.UnitId, 25.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 8, 27, N'Скоба для пазогребневой плиты Knauf С1 120х100 мм', N'Images/UER2QD.jpg'
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Knauf' AND m.ManufacturerName=N'Knauf' AND c.CategoryName=N'Стеновые и фасадные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'ZR70B4', N'Кирпич', u.UnitId, 16.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 3, 0, N'Кирпич рядовой силикатный Павловский завод полнотелый М200 250х120х65 мм 1NF', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Павловский завод' AND m.ManufacturerName=N'Павловский завод' AND c.CategoryName=N'Стеновые и фасадные материалы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'LPDDM4', N'Штукатурка гипсовая', u.UnitId, 500.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 6, 38, N'Штукатурка гипсовая Knauf Ротбанд 30 кг', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Knauf' AND m.ManufacturerName=N'Knauf' AND c.CategoryName=N'Сухие строительные смеси и гидроизоляция';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'LQ48MW', N'Штукатурка гипсовая', u.UnitId, 462.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 6, 33, N'Штукатурка гипсовая Knauf МП-75 машинная 30 кг', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Weber' AND m.ManufacturerName=N'Weber' AND c.CategoryName=N'Сухие строительные смеси и гидроизоляция';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'O43COU', N'Шпаклевка', u.UnitId, 750.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 1, 16, N'Шпаклевка полимерная Weber.vetonit LR + для сухих помещений белая 20 кг', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'ВОЛМА' AND m.ManufacturerName=N'ВОЛМА' AND c.CategoryName=N'Сухие строительные смеси и гидроизоляция';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'M26EXW', N'Клей для плитки, керамогранита и камня', u.UnitId, 340.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 8, 0, N'Клей для плитки, керамогранита и камня Крепс Усиленный серый (класс С1) 25 кг', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Knauf' AND m.ManufacturerName=N'Knauf' AND c.CategoryName=N'Сухие строительные смеси и гидроизоляция';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'K0YACK', N'Смесь цементно-песчаная', u.UnitId, 160.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 8, 19, N'Смесь цементно-песчаная (ЦПС) 300 по ТУ MixMaster Универсал 25 кг', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'MixMaster' AND m.ManufacturerName=N'MixMaster' AND c.CategoryName=N'Сухие строительные смеси и гидроизоляция';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'ASPXSG', N'Ровнитель', u.UnitId, 711.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 10, 20, N'Ровнитель (наливной пол) финишный Weber.vetonit 4100 самовыравнивающийся высокопрочный 20 кг', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Weber' AND m.ManufacturerName=N'Weber' AND c.CategoryName=N'Сухие строительные смеси и гидроизоляция';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'ZKQ5FF', N'Лезвие для ножа', u.UnitId, 65.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 6, 6, N'Лезвие для ножа Hesler 18 мм прямое (10 шт.)', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Hesler' AND m.ManufacturerName=N'Hesler' AND c.CategoryName=N'Ручной инструмент';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'4WZEOT', N'Лезвие для ножа', u.UnitId, 110.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 6, 17, N'Лезвие для ножа Armero 18 мм прямое (10 шт.)', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Armero' AND m.ManufacturerName=N'Armero' AND c.CategoryName=N'Ручной инструмент';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'4JR1HN', N'Шпатель', u.UnitId, 26.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 6, 7, N'Шпатель малярный 100 мм с пластиковой ручкой', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Hesler' AND m.ManufacturerName=N'Hesler' AND c.CategoryName=N'Ручной инструмент';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'Z3XFSP', N'Нож строительный', u.UnitId, 63.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 8, 5, N'Нож строительный Hesler 18 мм с ломающимся лезвием пластиковый корпус', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Hesler' AND m.ManufacturerName=N'Hesler' AND c.CategoryName=N'Ручной инструмент';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'I6MH89', N'Валик', u.UnitId, 326.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 12, 3, N'Валик Wenzo Roma полиакрил 250 мм ворс 18 мм для красок грунтов и антисептиков на водной основе с рукояткой', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Wenzo Roma' AND m.ManufacturerName=N'Wenzo Roma' AND c.CategoryName=N'Ручной инструмент';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'83M5ME', N'Кисть', u.UnitId, 122.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 9, 26, N'Кисть плоская смешанная щетина 100х12 мм для красок и антисептиков на водной основе', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Armero' AND m.ManufacturerName=N'Armero' AND c.CategoryName=N'Ручной инструмент';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'61PGH3', N'Очки защитные', u.UnitId, 184.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 6, 25, N'Очки защитные Delta Plus KILIMANDJARO (KILIMGRIN) открытые с прозрачными линзами', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'KILIMGRIN' AND m.ManufacturerName=N'KILIMGRIN' AND c.CategoryName=N'Защита лица, глаз, головы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'GN6ICZ', N'Каска защитная', u.UnitId, 154.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 15, 8, N'Каска защитная Исток (КАС001О) оранжевая', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Исток' AND m.ManufacturerName=N'Исток' AND c.CategoryName=N'Защита лица, глаз, головы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'Z3LO0U', N'Очки защитные', u.UnitId, 228.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 9, 11, N'Очки защитные Delta Plus RUIZ (RUIZ1VI) закрытые с прозрачными линзами', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'RUIZ' AND m.ManufacturerName=N'RUIZ' AND c.CategoryName=N'Защита лица, глаз, головы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'QHNOKR', N'Маска защитная', u.UnitId, 251.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 2, 22, N'Маска защитная Исток (ЩИТ001) ударопрочная и термостойкая', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Исток' AND m.ManufacturerName=N'Исток' AND c.CategoryName=N'Защита лица, глаз, головы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'EQ6RKO', N'Подшлемник', u.UnitId, 36.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 17, 22, N'Подшлемник для каски одноразовый', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Husqvarna' AND m.ManufacturerName=N'Husqvarna' AND c.CategoryName=N'Защита лица, глаз, головы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'81F1WG', N'Каска защитная', u.UnitId, 1500.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 2, 13, N'Каска защитная Delta Plus BASEBALL DIAMOND V UP (DIAM5UPBCFLBS) белая', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Delta' AND m.ManufacturerName=N'Delta' AND c.CategoryName=N'Защита лица, глаз, головы';
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT N'0YGHZ7', N'Очки защитные', u.UnitId, 700.00, s.SupplierId, m.ManufacturerId, c.CategoryId, 9, 36, N'Очки защитные Husqvarna Clear (5449638-01) открытые с прозрачными линзами', NULL
FROM dbo.Unit u CROSS JOIN dbo.Supplier s CROSS JOIN dbo.Manufacturer m CROSS JOIN dbo.Category c
WHERE u.UnitName=N'шт.' AND s.SupplierName=N'Husqvarna' AND m.ManufacturerName=N'Husqvarna' AND c.CategoryName=N'Защита лица, глаз, головы';
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2025-02-27', '2025-04-20', 1, UserAccountId, 901, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'5d4zbu@tutanota.com' AND OrderStatusName=N'Завершен';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 2 FROM dbo.Product WHERE Article=N'PMEZMH';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 2 FROM dbo.Product WHERE Article=N'BPV4MM';
GO
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2024-09-28', '2025-04-21', 11, UserAccountId, 902, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'ptec8ym@yahoo.com' AND OrderStatusName=N'Завершен';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 1 FROM dbo.Product WHERE Article=N'JVL42J';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 1 FROM dbo.Product WHERE Article=N'F895RB';
GO
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2025-03-21', '2025-04-22', 2, UserAccountId, 903, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'1qz4kw@mail.com' AND OrderStatusName=N'Завершен';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 10 FROM dbo.Product WHERE Article=N'3XBOTN';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 10 FROM dbo.Product WHERE Article=N'3L7RCZ';
GO
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2025-02-20', '2025-04-23', 11, UserAccountId, 904, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'4np6se@mail.com' AND OrderStatusName=N'Завершен';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 5 FROM dbo.Product WHERE Article=N'S72AM3';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 4 FROM dbo.Product WHERE Article=N'2G3280';
GO
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2025-03-17', '2025-04-24', 2, UserAccountId, 905, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'5d4zbu@tutanota.com' AND OrderStatusName=N'Завершен';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 2 FROM dbo.Product WHERE Article=N'MIO8YV';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 2 FROM dbo.Product WHERE Article=N'UER2QD';
GO
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2025-03-01', '2025-04-25', 15, UserAccountId, 906, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'ptec8ym@yahoo.com' AND OrderStatusName=N'Завершен';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 1 FROM dbo.Product WHERE Article=N'ZR70B4';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 1 FROM dbo.Product WHERE Article=N'LPDDM4';
GO
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2025-03-31', '2025-04-27', 19, UserAccountId, 908, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'4np6se@mail.com' AND OrderStatusName=N'Новый';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 5 FROM dbo.Product WHERE Article=N'M26EXW';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 4 FROM dbo.Product WHERE Article=N'K0YACK';
GO
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2025-04-02', '2025-04-28', 5, UserAccountId, 909, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'1qz4kw@mail.com' AND OrderStatusName=N'Новый';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 5 FROM dbo.Product WHERE Article=N'ASPXSG';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 1 FROM dbo.Product WHERE Article=N'ZKQ5FF';
GO
DECLARE @OrderId int;
INSERT dbo.CustomerOrder(OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT '2025-04-03', '2025-04-29', 19, UserAccountId, 910, OrderStatusId
FROM dbo.UserAccount CROSS JOIN dbo.OrderStatus WHERE Login=N'4np6se@mail.com' AND OrderStatusName=N'Новый';
SET @OrderId = SCOPE_IDENTITY();
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 5 FROM dbo.Product WHERE Article=N'4WZEOT';
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity) SELECT @OrderId, ProductId, 5 FROM dbo.Product WHERE Article=N'4JR1HN';
GO

-- Исходная строка заказа №7 пропущена: дата 30.02.2025 некорректна,
-- а артикул O43COU8 отсутствует в товарном справочнике (в нём O43COU).
