/* =====================================================================
   ООО «ВелосипедДрайв» — база данных VeloDrive
   СУБД: Microsoft SQL Server 2017+ (Express / LocalDB подходят)
   Скрипт создаёт базу, таблицы (3НФ), ключи, ограничения и загружает
   данные импорта (Прил. 2: Tovar, user_import, Заказ_import, Пункты выдачи).
   Запуск: SSMS -> New Query -> Execute (F5) под учётной записью с правом CREATE DATABASE.
   ===================================================================== */
USE master;
GO
IF DB_ID(N'VeloDrive') IS NOT NULL
BEGIN
    ALTER DATABASE VeloDrive SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE VeloDrive;
END
GO
CREATE DATABASE VeloDrive;
GO
USE VeloDrive;
GO

/* ---------- Справочники ---------- */
CREATE TABLE Role (
    RoleId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Role PRIMARY KEY,
    RoleName NVARCHAR(50)      NOT NULL CONSTRAINT UQ_Role_RoleName UNIQUE
);
CREATE TABLE Category (
    CategoryId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Category PRIMARY KEY,
    CategoryName NVARCHAR(100)     NOT NULL CONSTRAINT UQ_Category_CategoryName UNIQUE
);
CREATE TABLE Manufacturer (
    ManufacturerId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Manufacturer PRIMARY KEY,
    ManufacturerName NVARCHAR(100)     NOT NULL CONSTRAINT UQ_Manufacturer_ManufacturerName UNIQUE
);
CREATE TABLE Supplier (
    SupplierId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Supplier PRIMARY KEY,
    SupplierName NVARCHAR(100)     NOT NULL CONSTRAINT UQ_Supplier_SupplierName UNIQUE
);
CREATE TABLE Unit (
    UnitId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Unit PRIMARY KEY,
    UnitName NVARCHAR(20)      NOT NULL CONSTRAINT UQ_Unit_UnitName UNIQUE
);
CREATE TABLE PickupPoint (
    PickupPointId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_PickupPoint PRIMARY KEY,
    Address       NVARCHAR(200)     NOT NULL CONSTRAINT UQ_PickupPoint_Address UNIQUE
);
CREATE TABLE OrderStatus (
    OrderStatusId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderStatus PRIMARY KEY,
    OrderStatusName NVARCHAR(50)      NOT NULL CONSTRAINT UQ_OrderStatus_OrderStatusName UNIQUE
);

/* ---------- Пользователи ---------- */
CREATE TABLE UserAccount (
    UserAccountId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_UserAccount PRIMARY KEY,
    RoleId        INT               NOT NULL,
    FullName      NVARCHAR(150)     NOT NULL,
    Login         NVARCHAR(100)     NOT NULL CONSTRAINT UQ_UserAccount_Login UNIQUE,
    Password      NVARCHAR(100)     NOT NULL,
    CONSTRAINT FK_UserAccount_Role FOREIGN KEY (RoleId) REFERENCES Role (RoleId)
);

/* ---------- Товары ---------- */
CREATE TABLE Product (
    ProductId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Product PRIMARY KEY,
    Article        NVARCHAR(20)      NOT NULL CONSTRAINT UQ_Product_Article UNIQUE,
    ProductName    NVARCHAR(250)     NOT NULL,
    UnitId         INT               NOT NULL,
    Price          DECIMAL(10,2)     NOT NULL CONSTRAINT CK_Product_Price CHECK (Price >= 0),
    SupplierId     INT               NOT NULL,
    ManufacturerId INT               NOT NULL,
    CategoryId     INT               NOT NULL,
    Discount       INT               NOT NULL CONSTRAINT DF_Product_Discount DEFAULT 0
                                     CONSTRAINT CK_Product_Discount CHECK (Discount BETWEEN 0 AND 100),
    StockQuantity  INT               NOT NULL CONSTRAINT CK_Product_StockQuantity CHECK (StockQuantity >= 0),
    Description    NVARCHAR(MAX)     NULL,
    PhotoPath      NVARCHAR(260)     NULL,
    CONSTRAINT FK_Product_Unit         FOREIGN KEY (UnitId)         REFERENCES Unit (UnitId),
    CONSTRAINT FK_Product_Supplier     FOREIGN KEY (SupplierId)     REFERENCES Supplier (SupplierId),
    CONSTRAINT FK_Product_Manufacturer FOREIGN KEY (ManufacturerId) REFERENCES Manufacturer (ManufacturerId),
    CONSTRAINT FK_Product_Category     FOREIGN KEY (CategoryId)     REFERENCES Category (CategoryId)
);

/* ---------- Заказы ---------- */
CREATE TABLE CustomerOrder (
    CustomerOrderId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CustomerOrder PRIMARY KEY,
    OrderDate       DATE              NOT NULL,
    DeliveryDate    DATE              NOT NULL,
    PickupPointId   INT               NOT NULL,
    UserAccountId   INT               NOT NULL,
    ReceiveCode     INT               NOT NULL,
    OrderStatusId   INT               NOT NULL,
    CONSTRAINT CK_CustomerOrder_Dates CHECK (DeliveryDate >= OrderDate),
    CONSTRAINT FK_CustomerOrder_PickupPoint FOREIGN KEY (PickupPointId) REFERENCES PickupPoint (PickupPointId),
    CONSTRAINT FK_CustomerOrder_UserAccount FOREIGN KEY (UserAccountId) REFERENCES UserAccount (UserAccountId),
    CONSTRAINT FK_CustomerOrder_OrderStatus FOREIGN KEY (OrderStatusId) REFERENCES OrderStatus (OrderStatusId)
);
CREATE TABLE OrderItem (
    OrderItemId     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderItem PRIMARY KEY,
    CustomerOrderId INT               NOT NULL,
    ProductId       INT               NOT NULL,
    Quantity        INT               NOT NULL CONSTRAINT CK_OrderItem_Quantity CHECK (Quantity > 0),
    CONSTRAINT UQ_OrderItem_Order_Product UNIQUE (CustomerOrderId, ProductId),
    CONSTRAINT FK_OrderItem_CustomerOrder FOREIGN KEY (CustomerOrderId)
        REFERENCES CustomerOrder (CustomerOrderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItem_Product FOREIGN KEY (ProductId) REFERENCES Product (ProductId)
);
GO

/* ====================== ЗАГРУЗКА ДАННЫХ ИМПОРТА ====================== */

INSERT INTO Role (RoleName) VALUES
    (N'Администратор'),
    (N'Менеджер'),
    (N'Авторизированный клиент');
INSERT INTO Category (CategoryName) VALUES
    (N'Велосипед взрослый горный'),
    (N'Велосипед городской подростковый'),
    (N'Велосипед городской взрослый'),
    (N'Велосипед детский горный'),
    (N'Велосипед детский городской');
INSERT INTO Manufacturer (ManufacturerName) VALUES
    (N'Slash'),
    (N'Shimano'),
    (N'Skill bike'),
    (N'NEXT'),
    (N'Aero'),
    (N'Fizard'),
    (N'kari');
INSERT INTO Supplier (SupplierName) VALUES
    (N'ВелоСтрана'),
    (N'ЯндексМаркет'),
    (N'Скилс'),
    (N'ПерспективаГрупп'),
    (N'kari');
INSERT INTO Unit (UnitName) VALUES
    (N'шт.');
INSERT INTO PickupPoint (Address) VALUES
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
    (N'454311, г. Лесной, ул. Новая, 19'),
    (N'660007, г. Лесной, ул. Октябрьская, 19'),
    (N'603036, г. Лесной, ул. Садовая, 4'),
    (N'394060, г. Лесной, ул. Фрунзе, 43'),
    (N'410661, г. Лесной, ул. Школьная, 50'),
    (N'625590, г. Лесной, ул. Коммунистическая, 20'),
    (N'625683, г. Лесной, ул. 8 Марта'),
    (N'450983, г. Лесной, ул. Комсомольская, 26'),
    (N'394782, г. Лесной, ул. Чехова, 3'),
    (N'603002, г. Лесной, ул. Дзержинского, 28'),
    (N'450558, г. Лесной, ул. Набережная, 30'),
    (N'344288, г. Лесной, ул. Чехова, 1'),
    (N'614164, г. Лесной, ул. Степная, 30'),
    (N'394242, г. Лесной, ул. Коммунистическая, 43'),
    (N'660540, г. Лесной, ул. Солнечная, 25'),
    (N'125837, г. Лесной, ул. Шоссейная, 40'),
    (N'125703, г. Лесной, ул. Партизанская, 49'),
    (N'625283, г. Лесной, ул. Победы, 46'),
    (N'614753, г. Лесной, ул. Полевая, 35'),
    (N'426030, г. Лесной, ул. Маяковского, 44'),
    (N'450375, г. Лесной, ул. Клубная, 44'),
    (N'625560, г. Лесной, ул. Некрасова, 12'),
    (N'630201, г. Лесной, ул. Комсомольская, 17'),
    (N'190949, г. Лесной, ул. Мичурина, 26');
INSERT INTO OrderStatus (OrderStatusName) VALUES
    (N'Новый'),
    (N'Завершен');
GO

/* Пользователи: роль определяется по названию */
INSERT INTO UserAccount (RoleId, FullName, Login, Password)
SELECT r.RoleId, v.FullName, v.Login, v.Password FROM (VALUES
    (N'Администратор', N'Никифорова Весения Николаевна', N'94d5ous@gmail.com', N'uzWC67'),
    (N'Администратор', N'Сазонов Руслан Германович', N'uth4iz@mail.com', N'2L6KZG'),
    (N'Администратор', N'Одинцов Серафим Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9'),
    (N'Менеджер', N'Ситдикова Елена Анатольевна', N'ptec8ym@yahoo.com', N'LdNyos'),
    (N'Менеджер', N'Ворсин Петр Евгеньевич', N'1qz4kw@mail.com', N'gynQMT'),
    (N'Менеджер', N'Старикова Елена Павловна', N'4np6se@mail.com', N'AtnDjr'),
    (N'Авторизированный клиент', N'Никифорова Анна Семеновна', N'yzls62@outlook.com', N'JlFRCZ'),
    (N'Авторизированный клиент', N'Стелина Евгения Петровна', N'1diph5e@tutanota.com', N'8ntwUp'),
    (N'Авторизированный клиент', N'Михайлюк Анна Вячеславовна', N'tjde7c@yahoo.com', N'YOyhfR'),
    (N'Авторизированный клиент', N'Степанов Михаил Артёмович', N'wpmrc3do@tutanota.com', N'RSbvHv')
) AS v (RoleName, FullName, Login, Password)
JOIN Role r ON r.RoleName = v.RoleName;
GO

/* Товары: ссылки на справочники определяются по названиям */
INSERT INTO Product (Article, ProductName, UnitId, Price, SupplierId, ManufacturerId, CategoryId, Discount, StockQuantity, Description, PhotoPath)
SELECT v.Article, v.ProductName, u.UnitId, v.Price, s.SupplierId, m.ManufacturerId, c.CategoryId, v.Discount, v.StockQuantity, v.Description, v.PhotoPath FROM (VALUES
    (N'A112T4', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 17" Черный (162-172 см)', N'шт.', 19775, N'ВелоСтрана', N'Slash', N'Велосипед взрослый горный', 30, 15, N'Горный велосипед Slash Stream 27.5 (2025) – легкий и надежный компаньон для поездок по пересеченной местности. Мощные шатуны интенсивно передают усилия мышц на вал каретки.', N'Images/1.jpg'),
    (N'G843H5', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 19" Синий (172-182 см)', N'шт.', 19791, N'ВелоСтрана', N'Slash', N'Велосипед взрослый горный', 30, 9, N'В комплектацию включены дисковые механические тормоза RPT DSC-310. Особый упор разработчики рамы данной модели сделали на увеличение прочности мест наибольшей нагрузки.', N'Images/2.jpg'),
    (N'D325D4', N'Велосипед городской подростковый серый', N'шт.', 9919, N'ЯндексМаркет', N'Shimano', N'Велосипед городской подростковый', 5, 12, N'Городской подростковый велосипед - идеальный выбор для активного образа жизни!
Откройте для себя комфорт и свободу передвижения с нашим стильным городским велосипедом.', N'Images/3.jpg'),
    (N'S432T5', N'Велосипед Skill Bike 3051, городской, 21 скорость, сталь, 29" колеса, черно-красный', N'шт.', 16442, N'Скилс', N'Skill bike', N'Велосипед городской взрослый', 15, 15, N'SKILL BIKE модель 3051 - горный велосипед на спицах, обеспечивающий уверенную и комфортную езду как по городским улицам, так и по горной местности.', N'Images/4.jpg'),
    (N'F325D4', N'Велосипед Skillbike 3052, горный, складной, рама 17 дюймов, колеса 26 дюймов, 21 скорость', N'шт.', 17985, N'Скилс', N'Skill bike', N'Велосипед взрослый горный', 18, 50, N'SKILL BIKE модель 3052 - велосипед складной, предназначен для тех, кто ценит комфорт, стиль и максимальную мобильность. Горный велосипед легко помещается в багажник и идеально подходит для активных поездок в городской суете.', N'Images/5.jpg'),
    (N'G432G6', N'Велосипед Skill Bike 3053, горный, двухподвесный, рама 17 дюймов, колеса 26 дюймов, 21 скорость', N'шт.', 17621, N'Скилс', N'Skill bike', N'Велосипед взрослый горный', 20, 0, N'SKILL BIKE модель 3053 - горный велосипед на литых дисках, имеет амортизаторы как на переднем, так и на заднем колесе.', N'Images/6.jpg'),
    (N'H542F5', N'Велосипед MILANO M300, горный, для взрослых, 26", 7 скоростей', N'шт.', 13509, N'ПерспективаГрупп', N'NEXT', N'Велосипед взрослый горный', 4, 5, N'Горный велосипед MILANO M300 с диаметром колес 26 дюйма подойдет для подростков и взрослых, без усилий позволит преодолевать любые непроходимые каменистые поверхности и зоны бездорожья.', N'Images/7.jpg'),
    (N'C346F5', N'Горный велосипед скоростной, колёса 24", рама - 14", черно-красный', N'шт.', 15212, N'ПерспективаГрупп', N'Aero', N'Велосипед детский горный', 5, 4, N'Горный велосипед – это надежный и стильный выбор для любителей активного отдыха. Удобное седло из искусственной кожи и наличие подножки добавляют удобства во время поездок.', N'Images/8.jpg'),
    (N'F256G6', N'26" Велосипед Fizard, 15" алюминий, дисковые тормоза, 21 скорость, серый', N'шт.', 15126, N'ПерспективаГрупп', N'Fizard', N'Велосипед детский горный', 25, 3, N'Горный велосипед Fizard — надёжный универсальный маунтинбайк для города и бездорожья.', N'Images/9.jpg'),
    (N'J532V5', N'Велосипед двухколесный детский 14 дюймов, со светящимися колесами, черный', N'шт.', 6417, N'kari', N'kari', N'Велосипед детский городской', 8, 6, N'Велосипед двухколесный детский 14 дюймов от Kari - это надежный и безопасный транспорт для вашего ребенка.', NULL)
) AS v (Article, ProductName, UnitName, Price, SupplierName, ManufacturerName, CategoryName, Discount, StockQuantity, Description, PhotoPath)
JOIN Unit u ON u.UnitName = v.UnitName
JOIN Supplier s ON s.SupplierName = v.SupplierName
JOIN Manufacturer m ON m.ManufacturerName = v.ManufacturerName
JOIN Category c ON c.CategoryName = v.CategoryName;
GO

/* Заказы (номер заказа сохраняется как в файле импорта) */
-- ВНИМАНИЕ (исправление данных импорта): заказ 7: дата '30.02.2023' не существует, принята 2023-02-28
SET IDENTITY_INSERT CustomerOrder ON;
INSERT INTO CustomerOrder (CustomerOrderId, OrderDate, DeliveryDate, PickupPointId, UserAccountId, ReceiveCode, OrderStatusId)
SELECT v.OrderNumber, v.OrderDate, v.DeliveryDate, v.PickupPointId, ua.UserAccountId, v.ReceiveCode, st.OrderStatusId FROM (VALUES
    (1, '2023-02-27', '2023-04-20', 1, N'Степанов Михаил Артёмович', 901, N'Новый'),
    (2, '2022-09-28', '2023-04-21', 11, N'Никифорова Весения Николаевна', 902, N'Новый'),
    (3, '2023-03-21', '2023-04-22', 2, N'Сазонов Руслан Германович', 903, N'Новый'),
    (4, '2023-02-20', '2023-04-23', 11, N'Одинцов Серафим Артёмович', 904, N'Завершен'),
    (5, '2023-03-17', '2023-04-24', 2, N'Степанов Михаил Артёмович', 905, N'Завершен'),
    (6, '2023-03-01', '2023-04-25', 15, N'Никифорова Весения Николаевна', 906, N'Завершен'),
    (7, '2023-02-28', '2023-04-26', 3, N'Сазонов Руслан Германович', 907, N'Завершен'),
    (8, '2023-03-31', '2023-04-27', 19, N'Одинцов Серафим Артёмович', 908, N'Новый'),
    (9, '2023-04-02', '2023-04-28', 5, N'Степанов Михаил Артёмович', 909, N'Новый'),
    (10, '2023-04-03', '2023-04-29', 19, N'Степанов Михаил Артёмович', 910, N'Новый')
) AS v (OrderNumber, OrderDate, DeliveryDate, PickupPointId, FullName, ReceiveCode, StatusName)
JOIN UserAccount ua ON ua.FullName = v.FullName
JOIN OrderStatus st ON st.OrderStatusName = v.StatusName;
SET IDENTITY_INSERT CustomerOrder OFF;
GO

/* Состав заказов: «артикул, количество, артикул, количество» разложен по строкам */
INSERT INTO OrderItem (CustomerOrderId, ProductId, Quantity)
SELECT v.OrderNumber, p.ProductId, v.Quantity FROM (VALUES
    (1, N'A112T4', 2),
    (1, N'G843H5', 2),
    (2, N'G843H5', 1),
    (2, N'A112T4', 1),
    (3, N'D325D4', 10),
    (3, N'S432T5', 10),
    (4, N'F325D4', 5),
    (4, N'D325D4', 4),
    (5, N'G432G6', 20),
    (5, N'H542F5', 20),
    (6, N'A112T4', 2),
    (6, N'G843H5', 2),
    (7, N'C346F5', 3),
    (7, N'F256G6', 3),
    (8, N'F325D4', 1),
    (8, N'G432G6', 1),
    (9, N'J532V5', 5),
    (9, N'F256G6', 1),
    (10, N'F256G6', 5),
    (10, N'J532V5', 5)
) AS v (OrderNumber, Article, Quantity)
JOIN Product p ON p.Article = v.Article
ORDER BY v.OrderNumber;
GO

/* ---------- Контрольные запросы ---------- */
SELECT 'Role' AS TableName, COUNT(*) AS Cnt FROM Role UNION ALL
SELECT 'UserAccount', COUNT(*) FROM UserAccount UNION ALL
SELECT 'Product', COUNT(*) FROM Product UNION ALL
SELECT 'PickupPoint', COUNT(*) FROM PickupPoint UNION ALL
SELECT 'CustomerOrder', COUNT(*) FROM CustomerOrder UNION ALL
SELECT 'OrderItem', COUNT(*) FROM OrderItem;
GO
