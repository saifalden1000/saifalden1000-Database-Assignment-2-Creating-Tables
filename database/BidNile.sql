CREATE DATABASE BidNile;




CREATE SCHEMA [Identity];
GO

CREATE SCHEMA Operations;
GO

CREATE SCHEMA Catalogue;
GO

CREATE SCHEMA Sales;
GO



CREATE TABLE [Identity].Country
(
    CountryCode CHAR(2) NOT NULL,
    NameEn NVARCHAR(50) NOT NULL,
    NameAr NVARCHAR(50) NULL,
    PhoneCode VARCHAR(5) NOT NULL,

    CONSTRAINT PK_Country
        PRIMARY KEY (CountryCode),

    CONSTRAINT CK_Country_CountryCode
        CHECK (CountryCode IN ('EG', 'SA', 'AE'))
);
GO



CREATE TABLE [Identity].City
(
    CityId INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(60) NOT NULL,
    CountryCode CHAR(2) NOT NULL,

    CONSTRAINT PK_City
        PRIMARY KEY (CityId),

    CONSTRAINT UQ_City_Name_CountryCode
        UNIQUE (Name, CountryCode)
);
GO




CREATE TABLE [Identity].Member
(
    MemberId UNIQUEIDENTIFIER NOT NULL
        CONSTRAINT DF_Member_MemberId DEFAULT NEWID(),

    FullName NVARCHAR(100) NOT NULL,
    Email VARCHAR(254) NOT NULL,
    Mobile VARCHAR(16) NOT NULL,
    NationalIdOrPassport VARCHAR(20) NOT NULL,
    BirthDate DATE NOT NULL,

    IsVerified BIT NOT NULL
        CONSTRAINT DF_Member_IsVerified DEFAULT 0,

    RegisteredAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Member_RegisteredAt DEFAULT SYSDATETIME(),

    CityId INT NOT NULL,
    InvitedByMemberId UNIQUEIDENTIFIER NULL,

    CONSTRAINT PK_Member
        PRIMARY KEY (MemberId),

    CONSTRAINT UQ_Member_Email
        UNIQUE (Email),

    CONSTRAINT UQ_Member_NationalIdOrPassport
        UNIQUE (NationalIdOrPassport),

    CONSTRAINT CK_Member_NationalIdOrPassport
        CHECK (NationalIdOrPassport NOT LIKE '%[^A-Za-z0-9]%'),

    CONSTRAINT CK_Member_Mobile
        CHECK (Mobile LIKE '+%'),

    CONSTRAINT CK_Member_Adult
        CHECK (BirthDate <= DATEADD(YEAR, -18, CAST(RegisteredAt AS DATE)))
);
GO


CREATE TABLE [Identity].Wallet
(
    WalletId INT IDENTITY(1,1) NOT NULL,
    MemberId UNIQUEIDENTIFIER NOT NULL,

    Balance DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Wallet_Balance DEFAULT 0,

    HeldAmount DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Wallet_HeldAmount DEFAULT 0,

    Currency CHAR(3) NOT NULL
        CONSTRAINT DF_Wallet_Currency DEFAULT 'EGP',

    UpdatedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Wallet_UpdatedAt DEFAULT SYSDATETIME(),

    CONSTRAINT PK_Wallet
        PRIMARY KEY (WalletId),

    CONSTRAINT UQ_Wallet_MemberId
        UNIQUE (MemberId),

    CONSTRAINT CK_Wallet_Balance
        CHECK (Balance >= 0),

    CONSTRAINT CK_Wallet_HeldAmount
        CHECK (HeldAmount >= 0 AND HeldAmount <= Balance)
);
GO




CREATE TABLE Operations.Warehouse
(
    WarehouseId INT IDENTITY(1,1) NOT NULL,
    WarehouseName NVARCHAR(80) NOT NULL,
    Capacity INT NOT NULL,
    CityId INT NOT NULL,
    Latitude FLOAT NOT NULL,
    Longitude FLOAT NOT NULL,
    ManagerEmployeeId UNIQUEIDENTIFIER NULL,
    ManagerSince DATE NULL,

    CONSTRAINT PK_Warehouse
        PRIMARY KEY (WarehouseId),

    CONSTRAINT UQ_Warehouse_Name
        UNIQUE (WarehouseName),

    CONSTRAINT CK_Warehouse_Capacity
        CHECK (Capacity > 0),

    CONSTRAINT CK_Warehouse_Latitude
        CHECK (Latitude BETWEEN -90 AND 90),

    CONSTRAINT CK_Warehouse_Longitude
        CHECK (Longitude BETWEEN -180 AND 180),

    CONSTRAINT CK_Warehouse_Manager
        CHECK (
            (ManagerEmployeeId IS NULL AND ManagerSince IS NULL)
            OR
            (ManagerEmployeeId IS NOT NULL AND ManagerSince IS NOT NULL)
        )
);
GO

CREATE UNIQUE INDEX UQ_Warehouse_ManagerEmployeeId
ON Operations.Warehouse (ManagerEmployeeId)
WHERE ManagerEmployeeId IS NOT NULL;
GO



CREATE TABLE Operations.Employee
(
    MemberId UNIQUEIDENTIFIER NOT NULL,
    WarehouseId INT NOT NULL,

    CONSTRAINT PK_Employee
        PRIMARY KEY (MemberId)
);
GO






CREATE TABLE Catalogue.Category
(
    CategoryCode INT NOT NULL,
    ParentCategoryCode INT NULL,
    NameEn NVARCHAR(50) NOT NULL,
    NameAr NVARCHAR(50) NULL,
    Commission DECIMAL(5,2) NOT NULL,

    CONSTRAINT PK_Category
        PRIMARY KEY (CategoryCode),

    CONSTRAINT UQ_Category_NameEn
        UNIQUE (NameEn),

    CONSTRAINT CK_Category_Commission
        CHECK (Commission BETWEEN 0 AND 30)
);
GO









CREATE TABLE Operations.Item
(
    ItemId INT IDENTITY(1,1) NOT NULL,
    Title NVARCHAR(150) NOT NULL,
    Description NVARCHAR(MAX) NULL,

    ConditionScore TINYINT NOT NULL
        CONSTRAINT CK_Item_ConditionScore
        CHECK (ConditionScore BETWEEN 1 AND 10),

    Specifications NVARCHAR(MAX) NOT NULL,
    SellerMemberId UNIQUEIDENTIFIER NOT NULL,
    InspectorMemberId UNIQUEIDENTIFIER NOT NULL,
    CategoryCode INT NOT NULL,
    WarehouseId INT NULL,

    ListedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Item_ListedAt DEFAULT SYSDATETIME(),

    CONSTRAINT PK_Item
        PRIMARY KEY (ItemId),

    CONSTRAINT CK_Item_Specifications
        CHECK (ISJSON(Specifications) = 1),

    CONSTRAINT CK_Item_SellerInspector
        CHECK (SellerMemberId <> InspectorMemberId)
);
GO


CREATE TABLE Operations.ItemPhoto
(
    ItemId INT NOT NULL,
    PhotoPosition TINYINT NOT NULL,
    PhotoUrl VARCHAR(500) NOT NULL,

    IsMain BIT NOT NULL
        CONSTRAINT DF_ItemPhoto_IsMain DEFAULT 0,

    CONSTRAINT PK_ItemPhoto
        PRIMARY KEY (ItemId, PhotoPosition),

    CONSTRAINT CK_ItemPhoto_PhotoPosition
        CHECK (PhotoPosition BETWEEN 1 AND 20)
);
GO






CREATE TABLE Sales.Auction
(
    AuctionId INT IDENTITY(1,1) NOT NULL,
    ItemId INT NOT NULL,

    StartingPrice DECIMAL(12,2) NOT NULL,
    ReservePrice DECIMAL(12,2) NULL,

    BidIncrement DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Auction_BidIncrement DEFAULT 50.00,

    StartAt DATETIMEOFFSET NOT NULL,
    EndAt DATETIMEOFFSET NOT NULL,

    Status VARCHAR(20) NOT NULL
        CONSTRAINT DF_Auction_Status DEFAULT 'Draft',

    CONSTRAINT PK_Auction
        PRIMARY KEY (AuctionId),

    CONSTRAINT CK_Auction_StartingPrice
        CHECK (StartingPrice > 0),

    CONSTRAINT CK_Auction_ReservePrice
        CHECK (ReservePrice IS NULL OR ReservePrice >= StartingPrice),

    CONSTRAINT CK_Auction_BidIncrement
        CHECK (BidIncrement > 0),

    CONSTRAINT CK_Auction_EndAt
        CHECK (EndAt > StartAt),

    CONSTRAINT CK_Auction_Status
        CHECK (Status IN ('Draft', 'Live', 'Ended', 'Cancelled'))
);
GO






CREATE TABLE Sales.Bid
(
    BidId BIGINT IDENTITY(1,1) NOT NULL,
    AuctionId INT NOT NULL,
    MemberId UNIQUEIDENTIFIER NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,

    PlacedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Bid_PlacedAt DEFAULT SYSDATETIME(),

    IPAddress VARCHAR(45) NOT NULL,

    CONSTRAINT PK_Bid
        PRIMARY KEY (BidId),

    CONSTRAINT UQ_Bid_AuctionId_Amount
        UNIQUE (AuctionId, Amount),

    CONSTRAINT CK_Bid_Amount
        CHECK (Amount > 0)
);
GO




CREATE TABLE Sales.AuctionFollower
(
    AuctionId INT NOT NULL,
    MemberId UNIQUEIDENTIFIER NOT NULL,

    FollowedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_AuctionFollower_FollowedAt DEFAULT SYSDATETIME(),

    CONSTRAINT PK_AuctionFollower
        PRIMARY KEY (AuctionId, MemberId)
);
GO


SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS TableName
FROM sys.tables
ORDER BY schema_id, name;
GO


---------------

ALTER TABLE [Identity].City
ADD CONSTRAINT FK_City_Country
FOREIGN KEY (CountryCode)
REFERENCES [Identity].Country(CountryCode);
GO



ALTER TABLE [Identity].Member
ADD CONSTRAINT FK_Member_City
FOREIGN KEY (CityId)
REFERENCES [Identity].City(CityId);
GO


ALTER TABLE [Identity].Member
ADD CONSTRAINT FK_Member_Member_InvitedBy
FOREIGN KEY (InvitedByMemberId)
REFERENCES [Identity].Member(MemberId);
GO



ALTER TABLE [Identity].Wallet
ADD CONSTRAINT FK_Wallet_Member
FOREIGN KEY (MemberId)
REFERENCES [Identity].Member(MemberId);
GO



ALTER TABLE Operations.Warehouse
ADD CONSTRAINT FK_Warehouse_City
FOREIGN KEY (CityId)
REFERENCES [Identity].City(CityId);
GO



ALTER TABLE Operations.Employee
ADD CONSTRAINT FK_Employee_Member
FOREIGN KEY (MemberId)
REFERENCES [Identity].Member(MemberId);
GO



ALTER TABLE Operations.Employee
ADD CONSTRAINT FK_Employee_Warehouse
FOREIGN KEY (WarehouseId)
REFERENCES Operations.Warehouse(WarehouseId);
GO



ALTER TABLE Operations.Warehouse
ADD CONSTRAINT FK_Warehouse_Employee_Manager
FOREIGN KEY (ManagerEmployeeId)
REFERENCES Operations.Employee(MemberId);
GO



ALTER TABLE Catalogue.Category
ADD CONSTRAINT FK_Category_Category_Parent
FOREIGN KEY (ParentCategoryCode)
REFERENCES Catalogue.Category(CategoryCode);
GO



ALTER TABLE Operations.Item
ADD CONSTRAINT FK_Item_Member_Seller
FOREIGN KEY (SellerMemberId)
REFERENCES [Identity].Member(MemberId);
GO



ALTER TABLE Operations.Item
ADD CONSTRAINT FK_Item_Member_Inspector
FOREIGN KEY (InspectorMemberId)
REFERENCES [Identity].Member(MemberId);
GO



ALTER TABLE Operations.Item
ADD CONSTRAINT FK_Item_Category
FOREIGN KEY (CategoryCode)
REFERENCES Catalogue.Category(CategoryCode);
GO



ALTER TABLE Operations.Item
ADD CONSTRAINT FK_Item_Warehouse
FOREIGN KEY (WarehouseId)
REFERENCES Operations.Warehouse(WarehouseId);
GO



ALTER TABLE Operations.ItemPhoto
ADD CONSTRAINT FK_ItemPhoto_Item
FOREIGN KEY (ItemId)
REFERENCES Operations.Item(ItemId)
ON DELETE CASCADE;
GO


ALTER TABLE Sales.Auction
ADD CONSTRAINT FK_Auction_Item
FOREIGN KEY (ItemId)
REFERENCES Operations.Item(ItemId);
GO



ALTER TABLE Sales.Bid
ADD CONSTRAINT FK_Bid_Auction
FOREIGN KEY (AuctionId)
REFERENCES Sales.Auction(AuctionId);
GO



ALTER TABLE Sales.Bid
ADD CONSTRAINT FK_Bid_Member
FOREIGN KEY (MemberId)
REFERENCES [Identity].Member(MemberId);
GO



ALTER TABLE Sales.AuctionFollower
ADD CONSTRAINT FK_AuctionFollower_Auction
FOREIGN KEY (AuctionId)
REFERENCES Sales.Auction(AuctionId);
GO



ALTER TABLE Sales.AuctionFollower
ADD CONSTRAINT FK_AuctionFollower_Member
FOREIGN KEY (MemberId)
REFERENCES [Identity].Member(MemberId);
GO



ALTER TABLE [Identity].Member
ADD AppLanguage CHAR(2) NOT NULL
    CONSTRAINT DF_Member_AppLanguage DEFAULT 'ar'
    CONSTRAINT CK_Member_AppLanguage CHECK (AppLanguage IN ('ar', 'en'));
GO



ALTER TABLE Operations.Item
ADD IsFeatured BIT NOT NULL
    CONSTRAINT DF_Item_IsFeatured DEFAULT 0;
GO




ALTER TABLE Operations.Warehouse
DROP CONSTRAINT CK_Warehouse_Capacity;
GO

EXEC sp_rename 'Sales.Bid.IPAddress', 'DeviceIp', 'COLUMN';
GO

EXEC sp_rename 'Operations.Warehouse.Capacity', 'MaxItems', 'COLUMN';
GO


ALTER TABLE Operations.Warehouse
ADD CONSTRAINT CK_Warehouse_MaxItems
CHECK (MaxItems > 0);
GO




ALTER TABLE [Identity].Member
ALTER COLUMN FullName NVARCHAR(150) NOT NULL;
GO



ALTER TABLE Operations.Warehouse
DROP CONSTRAINT CK_Warehouse_MaxItems;
GO

ALTER TABLE Operations.Warehouse
ALTER COLUMN MaxItems SMALLINT NOT NULL;
GO

ALTER TABLE Operations.Warehouse
ADD CONSTRAINT CK_Warehouse_MaxItems
CHECK (MaxItems > 0);
GO


ALTER TABLE Catalogue.Category
DROP CONSTRAINT CK_Category_Commission;
GO

ALTER TABLE Catalogue.Category
ADD CONSTRAINT CK_Category_Commission
CHECK (Commission BETWEEN 0 AND 25);
GO





ALTER TABLE Sales.Auction
DROP CONSTRAINT CK_Auction_Status;
GO

ALTER TABLE Sales.Auction
DROP CONSTRAINT DF_Auction_Status;
GO

ALTER TABLE Sales.Auction
ADD CONSTRAINT CK_Auction_Status
CHECK (Status IN ('Draft', 'Live', 'Ended', 'Cancelled', 'PendingReview'));
GO

ALTER TABLE Sales.Auction
ADD CONSTRAINT DF_Auction_Status
DEFAULT 'PendingReview' FOR Status;
GO




ALTER TABLE Sales.Auction
ADD BuyNowPrice DECIMAL(12,2) NULL;
GO


ALTER TABLE Sales.Auction
WITH CHECK ADD CONSTRAINT CK_Auction_BuyNowPrice
CHECK (BuyNowPrice IS NULL OR BuyNowPrice > StartingPrice);
GO





ALTER TABLE [Identity].Member
ADD CONSTRAINT UQ_Member_Mobile
UNIQUE (Mobile);
GO



ALTER TABLE [Identity].Member
ADD VerifiedAt DATETIME2(3) NULL;
GO


ALTER TABLE [Identity].Member
DROP CONSTRAINT DF_Member_IsVerified;
GO


ALTER TABLE [Identity].Member
DROP COLUMN IsVerified;
GO



CREATE SCHEMA Marketing;
GO

ALTER SCHEMA Marketing
TRANSFER Sales.AuctionFollower;
GO


