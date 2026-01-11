CREATE DATABASE [OnlineStore];
GO
USE [OnlineStore];
GO

CREATE TABLE [Cities] (
    [CityID] INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [Name]   NVARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE [ItemTypes] (
    [ItemTypeID] INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [Name]       NVARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE [Customers] (
    [CustomerID] INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [Name]       NVARCHAR(100) NOT NULL,
    [Birthday]   DATE NULL,
    [CityID]     INT NOT NULL FOREIGN KEY REFERENCES [Cities]([CityID])
);
GO

CREATE TABLE [Items] (
    [ItemID]     INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [Name]       NVARCHAR(120) NOT NULL,
    [ItemTypeID] INT NOT NULL FOREIGN KEY REFERENCES [ItemTypes]([ItemTypeID])
);
GO

CREATE TABLE [Orders] (
    [OrderID]    INT NOT NULL PRIMARY KEY IDENTITY(1,1),
    [CustomerID] INT NOT NULL FOREIGN KEY REFERENCES [Customers]([CustomerID])
);
GO

CREATE TABLE [OrderItems] (
    [OrderID] INT NOT NULL,
    [ItemID]  INT NOT NULL,
    CONSTRAINT [PK_OrderItems] PRIMARY KEY ([OrderID], [ItemID]),
    CONSTRAINT [FK_OrderItems_Orders] FOREIGN KEY ([OrderID]) REFERENCES [Orders]([OrderID]),
    CONSTRAINT [FK_OrderItems_Items]  FOREIGN KEY ([ItemID])  REFERENCES [Items]([ItemID])
);
GO
