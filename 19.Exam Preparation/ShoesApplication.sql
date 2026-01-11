CREATE DATABASE [ShoesApplicationDatabase];
GO
USE [ShoesApplicationDatabase];
GO

CREATE TABLE [Users] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Username] NVARCHAR(50) UNIQUE NOT NULL,
    [FullName] NVARCHAR(100) NOT NULL,
    [PhoneNumber] NVARCHAR(15) NULL,
    [Email] NVARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE [Brands] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Name] NVARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE [Sizes] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [EU] DECIMAL(5,2) NOT NULL,
    [US] DECIMAL(5,2) NOT NULL,
    [UK] DECIMAL(5,2) NOT NULL,
    [CM] DECIMAL(5,2) NOT NULL,
    [IN] DECIMAL(5,2) NOT NULL
);

CREATE TABLE [Shoes] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Model] NVARCHAR(30) NOT NULL,
    [Price] DECIMAL(10,2) NOT NULL,
    [BrandId] INT NOT NULL,
    FOREIGN KEY ([BrandId]) REFERENCES [Brands]([Id])
);

CREATE TABLE [Orders] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [ShoeId] INT NOT NULL,
    [SizeId] INT NOT NULL,
    [UserId] INT NOT NULL,
    FOREIGN KEY ([ShoeId]) REFERENCES [Shoes]([Id]),
    FOREIGN KEY ([SizeId]) REFERENCES [Sizes]([Id]),
    FOREIGN KEY ([UserId]) REFERENCES [Users]([Id])
);

CREATE TABLE [ShoesSizes] (
    [ShoeId] INT NOT NULL,
    [SizeId] INT NOT NULL,
    PRIMARY KEY ([ShoeId], [SizeId]),
    FOREIGN KEY ([ShoeId]) REFERENCES [Shoes]([Id]),
    FOREIGN KEY ([SizeId]) REFERENCES [Sizes]([Id])
);
GO
--02
INSERT INTO [Brands] ([Name]) 
VALUES 
    ('Timberland'),
    ('Birkenstock');

INSERT INTO [Shoes] ([Model], [Price], [BrandId]) 
VALUES 
    ('Reaxion Pro', 150.00, 12),
    ('Laurel Cort Lace-Up', 160.00, 12),
    ('Perkins Row Sandal', 170.00, 12),
    ('Arizona', 80.00, 13),
    ('Ben Mid Dip', 85.00, 13),
    ('Gizeh', 90.00, 13);

INSERT INTO [ShoesSizes] ([ShoeId], [SizeId]) 
VALUES 
    (70, 1), (70, 2), (70, 3),
    (71, 2), (71, 3), (71, 4),
    (72, 4), (72, 5), (72, 6),
    (73, 1), (73, 3), (73, 5),
    (74, 2), (74, 4), (74, 6),
    (75, 1), (75, 2), (75, 3);

INSERT INTO [Orders] ([ShoeId], [SizeId], [UserId]) 
VALUES 
    (70, 2, 15),
    (71, 3, 17),
    (72, 6, 18),
    (73, 5, 4),
    (74, 4, 7),
    (75, 1, 11);
GO

--03

UPDATE [Shoes]
SET [Price] = [Price] * 1.15
WHERE [BrandId] = (SELECT [Id] FROM [Brands] WHERE [Name] = 'Nike');
GO

--04
DELETE FROM [Orders]
WHERE [ShoeId] = (SELECT [Id] FROM [Shoes] WHERE [Model] = 'Joyride Run Flyknit');

DELETE FROM [ShoesSizes]
WHERE [ShoeId] = (SELECT [Id] FROM [Shoes] WHERE [Model] = 'Joyride Run Flyknit');

DELETE FROM [Shoes]
WHERE [Model] = 'Joyride Run Flyknit';
GO

--05
SELECT 
    s.[Model] AS [ShoeModel],
    s.[Price]
FROM [Orders] AS o
JOIN [Shoes] AS s ON o.[ShoeId] = s.[Id]
ORDER BY s.[Price] DESC, s.[Model] ASC;
GO

--06
SELECT 
    b.[Name] AS [BrandName],
    s.[Model] AS [ShoeModel]
FROM [Shoes] AS s
JOIN [Brands] AS b ON s.[BrandId] = b.[Id]
ORDER BY b.[Name] ASC, s.[Model] ASC;
GO
--07
SELECT TOP 10
    u.[Id] AS [UserId],
    u.[FullName],
    SUM(s.[Price]) AS [TotalSpent]
FROM [Users] AS u
JOIN [Orders] AS o ON u.[Id] = o.[UserId]
JOIN [Shoes] AS s ON o.[ShoeId] = s.[Id]
GROUP BY u.[Id], u.[FullName]
ORDER BY [TotalSpent] DESC, u.[FullName] ASC;
--08
SELECT 
    u.[Username],
    u.[Email],
    CAST(AVG(s.[Price]) AS DECIMAL(10,2)) AS [AvgPrice]
FROM [Users] AS u
JOIN [Orders] AS o ON u.[Id] = o.[UserId]
JOIN [Shoes] AS s ON o.[ShoeId] = s.[Id]
GROUP BY u.[Username], u.[Email]
HAVING COUNT(o.[Id]) > 2
ORDER BY [AvgPrice] DESC;

--09
WITH [RunningShoes] AS (
    SELECT 
        s.[Id],
        s.[Model],
        s.[BrandId],
        COUNT(DISTINCT ss.[SizeId]) AS [SizesCount]
    FROM [Shoes] AS s
    JOIN [ShoesSizes] AS ss ON s.[Id] = ss.[ShoeId]
    WHERE s.[Model] LIKE '%Run%'
    GROUP BY s.[Id], s.[Model], s.[BrandId]
    HAVING COUNT(DISTINCT ss.[SizeId]) > 3
)
SELECT 
    b.[Name] AS [BrandName],
    COUNT(rs.[Id]) AS [ModelsCount],
    SUM(rs.[SizesCount]) AS [TotalDistinctSizesAcrossModels],
    STRING_AGG(rs.[Model], ', ') WITHIN GROUP (ORDER BY rs.[Model] ASC) AS [Models]
FROM [RunningShoes] AS rs
JOIN [Brands] AS b ON rs.[BrandId] = b.[Id]
GROUP BY b.[Name];
GO

--10
SELECT 
    u.[FullName],
    u.[PhoneNumber],
    s.[Price] AS [OrderPrice],
    s.[Id] AS [ShoeId],
    s.[BrandId],
    CONCAT(sz.[EU], 'EU/', sz.[US], 'US/', sz.[UK], 'UK') AS [ShoeSize]
FROM [Users] AS u
JOIN [Orders] AS o ON u.[Id] = o.[UserId]
JOIN [Shoes] AS s ON o.[ShoeId] = s.[Id]
JOIN [Sizes] AS sz ON o.[SizeId] = sz.[Id]
WHERE u.[PhoneNumber] LIKE '%345%'
ORDER BY s.[Model] ASC;
GO
--11
CREATE FUNCTION [udf_OrdersByEmail](@email NVARCHAR(100))
RETURNS INT
AS
BEGIN
    DECLARE @ordersCount INT;
    
    SELECT @ordersCount = COUNT(o.[Id])
    FROM [Orders] AS o
    JOIN [Users] AS u ON o.[UserId] = u.[Id]
    WHERE u.[Email] = @email;
    
    RETURN @ordersCount;
END;
GO
--12
CREATE PROCEDURE [usp_SearchByShoeSize]
    @shoeSize DECIMAL(5,2),
    @brandName NVARCHAR(50) = NULL
AS
BEGIN
    SELECT 
        s.[Model] AS [ModelName],
        u.[FullName] AS [UserFullName],
        CASE 
            WHEN s.[Price] < 100 THEN 'Low'
            WHEN s.[Price] BETWEEN 100 AND 200 THEN 'Medium'
            ELSE 'High'
        END AS [PriceLevel],
        b.[Name] AS [BrandName],
        sz.[EU] AS [SizeEU]
    FROM [Orders] AS o
    JOIN [Shoes] AS s ON o.[ShoeId] = s.[Id]
    JOIN [Users] AS u ON o.[UserId] = u.[Id]
    JOIN [Brands] AS b ON s.[BrandId] = b.[Id]
    JOIN [Sizes] AS sz ON o.[SizeId] = sz.[Id]
    WHERE sz.[EU] = @shoeSize 
        AND (@brandName IS NULL OR b.[Name] = @brandName)
    ORDER BY b.[Name] ASC, u.[FullName] ASC;
END;
GO