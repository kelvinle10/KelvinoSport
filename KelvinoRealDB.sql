-- ============================================
-- DATABASE: KelvinoRealDB
-- ============================================
CREATE DATABASE KelvinoRealDB;
GO

USE KelvinoRealDB;
GO

-- ============================================
-- ROLES
-- ============================================
CREATE TABLE Roles (
    RoleId INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE
);

-- ============================================
-- USERS
-- ============================================
CREATE TABLE Users (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    Password VARCHAR(255) NULL,
    Phone NVARCHAR(20),
    Address NVARCHAR(255),
    GoogleId NVARCHAR(100),
    RoleId INT NOT NULL DEFAULT 2,
    Status BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Users_Roles
    FOREIGN KEY(RoleId) REFERENCES Roles(RoleId)
);

-- ============================================
-- BRANDS
-- ============================================
CREATE TABLE Brands (
    BrandId INT IDENTITY(1,1) PRIMARY KEY,
    BrandName NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(255),
    LogoUrl NVARCHAR(255),
    Status BIT NOT NULL DEFAULT 1
);

-- ============================================
-- CATEGORIES
-- ============================================
CREATE TABLE Categories (
    CategoryId INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(255),
    Status BIT NOT NULL DEFAULT 1
);

-- ============================================
-- PRODUCTS
-- ============================================
CREATE TABLE Products (
    ProductId INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(150) NOT NULL,
    Description NVARCHAR(MAX),
    Price DECIMAL(18,2) NOT NULL,
    Stock INT NOT NULL DEFAULT 0,
    ImageUrl NVARCHAR(255),
    BrandId INT NOT NULL,
    CategoryId INT NOT NULL,
    Status BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),

    -- Flash Drop: mở bán giới hạn theo giờ
    DropStartTime DATETIME NULL,        -- null = sản phẩm bán bình thường
    DropQuantity  INT      NULL,        -- số suất giới hạn còn lại của đợt drop

    CONSTRAINT FK_Products_Brands
    FOREIGN KEY(BrandId) REFERENCES Brands(BrandId),

    CONSTRAINT FK_Products_Categories
    FOREIGN KEY(CategoryId) REFERENCES Categories(CategoryId)
);

-- ============================================
-- CARTS
-- ============================================
CREATE TABLE Carts (
    CartId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL UNIQUE,

    CONSTRAINT FK_Carts_Users
    FOREIGN KEY(UserId) REFERENCES Users(UserId)
);

CREATE TABLE CartItems (
    CartItemId INT IDENTITY(1,1) PRIMARY KEY,
    CartId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 1,

    CONSTRAINT FK_CartItems_Carts
    FOREIGN KEY(CartId) REFERENCES Carts(CartId),

    CONSTRAINT FK_CartItems_Products
    FOREIGN KEY(ProductId) REFERENCES Products(ProductId),

    CONSTRAINT UQ_Cart_Product
    UNIQUE(CartId, ProductId)
);

-- ============================================
-- ORDERS
-- ============================================
CREATE TABLE Orders (
    OrderId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    OrderDate DATETIME NOT NULL DEFAULT GETDATE(),
    TotalAmount DECIMAL(18,2) NOT NULL,

    Status NVARCHAR(20) NOT NULL DEFAULT 'Pending'
    CHECK (Status IN ('Pending','Confirmed','Shipping','Completed','Cancelled')),

    ShippingAddress NVARCHAR(255) NOT NULL,

    PaymentMethod NVARCHAR(20)
    CHECK (PaymentMethod IN ('COD','VNPAY','MOMO'))
    DEFAULT 'COD',

    CONSTRAINT FK_Orders_Users
    FOREIGN KEY(UserId) REFERENCES Users(UserId)
);

CREATE TABLE OrderDetails (
    OrderDetailId INT IDENTITY(1,1) PRIMARY KEY,
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(18,2) NOT NULL,

    CONSTRAINT FK_OrderDetails_Orders
    FOREIGN KEY(OrderId) REFERENCES Orders(OrderId),

    CONSTRAINT FK_OrderDetails_Products
    FOREIGN KEY(ProductId) REFERENCES Products(ProductId),

    CONSTRAINT UQ_Order_Product
    UNIQUE(OrderId, ProductId)
);

-- ============================================
-- REVIEWS
-- ============================================
CREATE TABLE Reviews (
    ReviewId INT IDENTITY(1,1) PRIMARY KEY,
    ProductId INT NOT NULL,
    UserId INT NOT NULL,

    Rating INT NOT NULL
    CHECK (Rating BETWEEN 1 AND 5),

    Comment NVARCHAR(500),
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Reviews_Products
    FOREIGN KEY(ProductId) REFERENCES Products(ProductId),

    CONSTRAINT FK_Reviews_Users
    FOREIGN KEY(UserId) REFERENCES Users(UserId),

    CONSTRAINT UQ_Product_User_Review
    UNIQUE(ProductId, UserId)
);