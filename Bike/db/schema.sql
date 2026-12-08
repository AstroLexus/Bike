/* ООО «МирИгрушек» — база данных учебного приложения WPF.
   Выполнить один раз в SQL Server Management Studio. */
IF DB_ID(N'MirIgrushek') IS NULL
    CREATE DATABASE [MirIgrushek];
GO
USE [MirIgrushek];
GO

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
-- Системная таблица диаграмм присутствует в EDMX, хотя приложение её не использует.
CREATE TABLE dbo.sysdiagrams (
    name sysname NOT NULL,
    principal_id int NOT NULL,
    diagram_id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_sysdiagrams PRIMARY KEY,
    version int NULL,
    definition varbinary(max) NULL,
    CONSTRAINT UQ_principal_name_sysdiagrams UNIQUE(principal_id, name)
);
GO

/* Демонстрационные данные из файлов задания ООО «МирИгрушек». */
USE [MirIgrushek];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
INSERT dbo.Role(RoleName) VALUES (N'Администратор'), (N'Менеджер'), (N'Авторизированный клиент');
INSERT dbo.OrderStatus(OrderStatusName) VALUES (N'Завершен'), (N'Новый');
INSERT dbo.Unit(UnitName) VALUES (N'шт.');
INSERT dbo.Category(CategoryName) VALUES (N'Игровой набор'), (N'Конструктор'), (N'Детский музыкальный инструмент'), (N'Машинка');
INSERT dbo.Manufacturer(ManufacturerName) VALUES (N'ABSпластик'), (N'BambiniFelici'), (N'Junion');
INSERT dbo.Supplier(SupplierName) VALUES (N'Pikeshop'), (N'Playbig'), (N'Knauf'), (N'CHILITOY'), (N'Vinylon');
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
INSERT dbo.UserAccount(RoleId, FullName, Login, Password)
SELECT r.RoleId, v.FullName, v.Login, v.Password
FROM (VALUES
    (N'Администратор', N'Ворсин Петр Евгеньевич', N'94d5ous@gmail.com', N'uzWC67'),
    (N'Администратор', N'Старикова Елена Павловна', N'uth4iz@mail.com', N'2L6KZG'),
    (N'Администратор', N'Одинцов Серафим Артёмович', N'yzls62@outlook.com', N'JlFRCZ'),
    (N'Менеджер', N'Михайлюк Анна Вячеславовна', N'1diph5e@tutanota.com', N'8ntwUp'),
    (N'Менеджер', N'Ситдикова Елена Анатольевна', N'tjde7c@yahoo.com', N'YOyhfR'),
    (N'Менеджер', N'Никифорова Весения Николаевна', N'wpmrc3do@tutanota.com', N'RSbvHv'),
    (N'Авторизированный клиент', N'Степанов Михаил Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9'),
    (N'Авторизированный клиент', N'Ворсин Петр Евгеньевич', N'ptec8ym@yahoo.com', N'LdNyos'),
    (N'Авторизированный клиент', N'Старикова Елена Павловна', N'1qz4kw@mail.com', N'gynQMT'),
    (N'Авторизированный клиент', N'Сазонов Руслан Германович', N'4np6se@mail.com', N'AtnDjr')
) AS v(RoleName, FullName, Login, Password)
INNER JOIN dbo.Role r ON r.RoleName = v.RoleName;
INSERT dbo.Product(Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT v.Article, v.ProductName, u.UnitId, v.Price, s.SupplierId, m.ManufacturerId, c.CategoryId,
       v.Discount, v.StockQuantity, v.Description, v.PhotoPath
FROM (VALUES
    (N'PMEZMH', N'Детский игровой набор машинок Щенячий патруль / Dogs mini . 9 героев + 9 инерфионных машинок', N'шт.', 1414, N'Pikeshop', N'ABSпластик', N'Игровой набор', 22, 50, N'Детский набор машинок с героями мультсериала «Щенячий патруль» подойдет как для мальчиков, так и для девочек. В детский набор входит 9 фигурок щенков спасателей. ', N'Images/1.jpg'),
    (N'BPV4MM', N'Конструктор Гарри Поттер Сова Букля 630 деталей совместим с lego harry potter, лего совместимый)', N'шт.', 771, N'Playbig', N'ABSпластик', N'Конструктор', 15, 26, N'Коллекционная модель Букля состоит из множества потрясающих элементов, а также специального механизма внутри. С его помощью можно плавно поднимать-опускать крылья птицы.', N'Images/2.jpg'),
    (N'JVL42J', N'Музыкальные инструменты для детей, ксилофон, барабаны, развивающие игрушки, игрушки для детей', N'шт.', 2750, N'Playbig', N'BambiniFelici', N'Детский музыкальный инструмент', 15, 0, N'Откройте мир музыки для вашего ребенка с этой уникальной игрушкой! Это многофункциональное музыкальное чудо объединяет в себе всё, что нужно для творческого развития.', N'Images/3.jpg'),
    (N'F895RB', N'Машинка игрушка диско шар светящаяся музыкальная', N'шт.', 368, N'Knauf', N'ABSпластик', N'Машинка', 6, 7, N'Светящаяся музыкальная машина с диско шаром переливается разными цветами, играет ритмичные мелодии, объезжает препятствия и крутится, поэтому с ней точно не будет скучно.', N'Images/4.jpg'),
    (N'3XBOTN', N'Игровой набор Hot Wheels Action Loop Cyclone Challenge Track, с машинкой и удобным хранением, HTK16', N'шт.', 3426, N'Knauf', N'BambiniFelici', N'Игровой набор', 10, 21, N'Игровой набор Hot Wheels Action Loop Cyclone Challenge Track - это уникальная игра, которая позволит вам испытать себя и своих друзей в скорости и ловкости. Этот набор состоит из металлической дорожки с циклоном, которая создает потрясающий эффект и добавляет дополнительную сложность в игру.', N'Images/5.jpg'),
    (N'3L7RCZ', N'Игровой набор с деревянными машинками Стройплощадка Кран-Паркс, Junion', N'шт.', 7400, N'Knauf', N'Junion', N'Игровой набор', 15, 0, N'Игровой набор «Стройплощадка Кран-Паркс Junion» — это большая игрушечная парковка с деревянными машинками и настоящим подъёмным краном, придуманная в Яндексе настоящими родителями.', N'Images/6.jpg'),
    (N'S72AM3', N'Синтезатор детский с микрофоном 61 клавиша', N'шт.', 1749, N'CHILITOY', N'Junion', N'Детский музыкальный инструмент', 10, 35, N'Откройте для ребенка дверь в мир музыки с детским синтезатором! Этот компактный инструмент с микрофоном станет верным другом для юных музыкантов, помогая им развивать творческий потенциал и получать удовольствие от игры.', N'Images/7.jpg'),
    (N'2G3280', N'Деревянный игровой набор JUNION Стройплощадка "Кран-Паркс" с подъёмным, строительным краном и машинками, 18 предметов, подвижные элементы', N'шт.', 1624, N'Vinylon', N'Junion', N'Игровой набор', 9, 20, N'Игровой набор «Стройплощадка Кран-Паркс Junion» — это большая игрушечная парковка с деревянными машинками и настоящим подъёмным краном, придуманная в Яндексе настоящими родителями.', N'Images/8.jpg'),
    (N'MIO8YV', N'Музыкальная игрушка интерактивная Пульт, детский прорезыватель для малышей', N'шт.', 305, N'Vinylon', N'BambiniFelici', N'Детский музыкальный инструмент', 9, 31, N'Музыкальная игрушка интерактивная Пульт, детский прорезыватель для малышей', N'Images/9.jpg'),
    (N'UER2QD', N'Большой набор опытов и экспериментов для детей 14 в 1', N'шт.', 2506, N'Vinylon', N'BambiniFelici', N'Игровой набор', 8, 27, N'Большой набор опытов и экспериментов для детей 14 в 1', N'Images/10.jpg')
) AS v(Article, ProductName, UnitName, Price, SupplierName, ManufacturerName, CategoryName, Discount, StockQuantity, Description, PhotoPath)
INNER JOIN dbo.Unit u ON u.UnitName = v.UnitName
INNER JOIN dbo.Supplier s ON s.SupplierName = v.SupplierName
INNER JOIN dbo.Manufacturer m ON m.ManufacturerName = v.ManufacturerName
INNER JOIN dbo.Category c ON c.CategoryName = v.CategoryName;
-- Сохраняем исходные номера заказов. Заказ №7 не импортирован: в источнике дата 30.02.2025 не существует.
SET IDENTITY_INSERT dbo.CustomerOrder ON;
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 1, '2025-02-27', '2025-04-20', 1, ua.UserAccountId, 901, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'5d4zbu@tutanota.com' AND os.OrderStatusName=N'Завершен';
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 2, '2024-09-28', '2025-04-21', 11, ua.UserAccountId, 902, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'ptec8ym@yahoo.com' AND os.OrderStatusName=N'Завершен';
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 3, '2025-03-21', '2025-04-22', 2, ua.UserAccountId, 903, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'1qz4kw@mail.com' AND os.OrderStatusName=N'Завершен';
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 4, '2025-02-20', '2025-04-23', 11, ua.UserAccountId, 904, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'4np6se@mail.com' AND os.OrderStatusName=N'Завершен';
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 5, '2025-03-17', '2025-04-24', 2, ua.UserAccountId, 905, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'5d4zbu@tutanota.com' AND os.OrderStatusName=N'Завершен';
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 6, '2025-03-01', '2025-04-25', 15, ua.UserAccountId, 906, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'ptec8ym@yahoo.com' AND os.OrderStatusName=N'Завершен';
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 8, '2025-03-31', '2025-04-27', 19, ua.UserAccountId, 908, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'4np6se@mail.com' AND os.OrderStatusName=N'Новый';
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 9, '2025-04-02', '2025-04-28', 5, ua.UserAccountId, 909, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'1qz4kw@mail.com' AND os.OrderStatusName=N'Новый';
INSERT dbo.CustomerOrder(CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT 10, '2025-04-03', '2025-04-29', 19, ua.UserAccountId, 910, os.OrderStatusId
FROM dbo.UserAccount ua CROSS JOIN dbo.OrderStatus os
WHERE ua.Login=N'4np6se@mail.com' AND os.OrderStatusName=N'Новый';
SET IDENTITY_INSERT dbo.CustomerOrder OFF;
INSERT dbo.OrderItem(CustomerOrderId, ProductId, Quantity)
SELECT v.CustomerOrderId, p.ProductId, v.Quantity
FROM (VALUES
    (1, N'PMEZMH', 2),
    (1, N'BPV4MM', 2),
    (2, N'JVL42J', 1),
    (2, N'F895RB', 1),
    (3, N'3XBOTN', 10),
    (3, N'3L7RCZ', 10),
    (4, N'S72AM3', 5),
    (4, N'2G3280', 4),
    (5, N'MIO8YV', 2),
    (5, N'UER2QD', 2),
    (6, N'PMEZMH', 2),
    (6, N'BPV4MM', 2),
    (8, N'3XBOTN', 10),
    (8, N'3L7RCZ', 10),
    (9, N'S72AM3', 5),
    (9, N'2G3280', 4),
    (10, N'MIO8YV', 2),
    (10, N'UER2QD', 2)) AS v(CustomerOrderId, Article, Quantity)
INNER JOIN dbo.Product p ON p.Article = v.Article;

COMMIT TRANSACTION;

-- Контрольные количества после импорта.
SELECT (SELECT COUNT(*) FROM dbo.Product) AS Products,
       (SELECT COUNT(*) FROM dbo.UserAccount) AS Users,
       (SELECT COUNT(*) FROM dbo.PickupPoint) AS PickupPoints,
       (SELECT COUNT(*) FROM dbo.CustomerOrder) AS Orders,
       (SELECT COUNT(*) FROM dbo.OrderItem) AS OrderLines;
GO
