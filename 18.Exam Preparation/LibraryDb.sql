--01
CREATE DATABASE [LibraryDb];
GO
USE [LibraryDb];
GO

CREATE TABLE [Contacts] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Email] NVARCHAR(100) NULL,
    [PhoneNumber] NVARCHAR(20) NULL,
    [PostAddress] NVARCHAR(200) NULL,
    [Website] NVARCHAR(50) NULL
);
GO

CREATE TABLE [Genres] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Name] NVARCHAR(30) NOT NULL
);
GO

CREATE TABLE [Authors] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Name] NVARCHAR(100) NOT NULL,
    [ContactId] INT NOT NULL,
    CONSTRAINT [FK_Authors_Contacts]
        FOREIGN KEY ([ContactId]) REFERENCES [Contacts]([Id])
);
GO

CREATE TABLE [Libraries] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Name] NVARCHAR(50) NOT NULL,
    [ContactId] INT NOT NULL,
    CONSTRAINT [FK_Libraries_Contacts]
        FOREIGN KEY ([ContactId]) REFERENCES [Contacts]([Id])
);
GO

CREATE TABLE [Books] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Title] NVARCHAR(100) NOT NULL,
    [YearPublished] INT NOT NULL,
    [ISBN] NVARCHAR(13) NOT NULL UNIQUE,
    [AuthorId] INT NOT NULL,
    [GenreId] INT NOT NULL,
    CONSTRAINT [FK_Books_Authors]
        FOREIGN KEY ([AuthorId]) REFERENCES [Authors]([Id]),
    CONSTRAINT [FK_Books_Genres]
        FOREIGN KEY ([GenreId]) REFERENCES [Genres]([Id])
);
GO

CREATE TABLE [LibrariesBooks] (
    [LibraryId] INT NOT NULL,
    [BookId] INT NOT NULL,
    CONSTRAINT [PK_LibrariesBooks] PRIMARY KEY ([LibraryId], [BookId]),
    CONSTRAINT [FK_LibrariesBooks_Libraries]
        FOREIGN KEY ([LibraryId]) REFERENCES [Libraries]([Id]),
    CONSTRAINT [FK_LibrariesBooks_Books]
        FOREIGN KEY ([BookId]) REFERENCES [Books]([Id])
);
GO

--02
USE [LibraryDb];
GO

INSERT INTO [Contacts] ([Email], [PhoneNumber], [PostAddress], [Website]) VALUES
(NULL, NULL, NULL, NULL),
(NULL, NULL, NULL, NULL),
(N'stephen.king@example.com', N'+4445556666', N'15 Fiction Ave, Bangor, ME', N'www.stephenking.com'),
(N'suzanne.collins@example.com', N'+7778889999', N'10 Mockingbird Ln, NY, NY', N'www.suzannecollins.com');
GO

INSERT INTO [Authors] ([Name], [ContactId])
SELECT N'George Orwell', c.[Id] FROM [Contacts] c WHERE c.[Email] IS NULL ORDER BY c.[Id] OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY;
INSERT INTO [Authors] ([Name], [ContactId])
SELECT N'Aldous Huxley', c.[Id] FROM [Contacts] c WHERE c.[Email] IS NULL ORDER BY c.[Id] OFFSET 1 ROWS FETCH NEXT 1 ROWS ONLY;
INSERT INTO [Authors] ([Name], [ContactId])
SELECT N'Stephen King', c.[Id] FROM [Contacts] c WHERE c.[Email] = N'stephen.king@example.com';
INSERT INTO [Authors] ([Name], [ContactId])
SELECT N'Suzanne Collins', c.[Id] FROM [Contacts] c WHERE c.[Email] = N'suzanne.collins@example.com';
GO

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'1984', 1949, N'9780451524935', a.[Id], 2
FROM [Authors] a WHERE a.[Name] = N'George Orwell';

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'Animal Farm', 1945, N'9780451526342', a.[Id], 2
FROM [Authors] a WHERE a.[Name] = N'George Orwell';

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'Brave New World', 1932, N'9780060850524', a.[Id], 2
FROM [Authors] a WHERE a.[Name] = N'Aldous Huxley';

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'The Doors of Perception', 1954, N'9780060850531', a.[Id], 2
FROM [Authors] a WHERE a.[Name] = N'Aldous Huxley';

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'The Shining', 1977, N'9780307743657', a.[Id], 9
FROM [Authors] a WHERE a.[Name] = N'Stephen King';

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'It', 1986, N'9781501142970', a.[Id], 9
FROM [Authors] a WHERE a.[Name] = N'Stephen King';

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'The Hunger Games', 2008, N'9780439023481', a.[Id], 7
FROM [Authors] a WHERE a.[Name] = N'Suzanne Collins';

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'Catching Fire', 2009, N'9780439023498', a.[Id], 7
FROM [Authors] a WHERE a.[Name] = N'Suzanne Collins';

INSERT INTO [Books] ([Title], [YearPublished], [ISBN], [AuthorId], [GenreId])
SELECT N'Mockingjay', 2010, N'9780439023511', a.[Id], 7
FROM [Authors] a WHERE a.[Name] = N'Suzanne Collins';
GO

INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 1, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9780451524935';
INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 1, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9780451526342';
INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 2, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9780060850524';
INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 2, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9780060850531';
INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 3, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9780307743657';
INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 3, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9781501142970';
INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 4, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9780439023481';
INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 4, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9780439023498';
INSERT INTO [LibrariesBooks] ([LibraryId], [BookId])
SELECT 5, b.[Id] FROM [Books] b WHERE b.[ISBN] = N'9780439023511';
GO


--03

UPDATE c
SET c.[Website] = N'www.' + REPLACE(LOWER(a.[Name]), N' ', N'') + N'.com'
FROM [Authors] a
JOIN [Contacts] c ON c.[Id] = a.[ContactId]
WHERE c.[Website] IS NULL;
GO


--04

DELETE lb
FROM [LibrariesBooks] lb
JOIN [Books] b ON b.[Id] = lb.[BookId]
JOIN [Authors] a ON a.[Id] = b.[AuthorId]
WHERE a.[Name] = N'Alex Michaelides';

DELETE FROM [Books]
WHERE [AuthorId] IN (SELECT [Id] FROM [Authors] WHERE [Name] = N'Alex Michaelides');

DELETE FROM [Authors]
WHERE [Name] = N'Alex Michaelides';
GO

--05

SELECT 
    [Title] AS [Book Title],
    [ISBN],
    [YearPublished] AS [YearReleased]
FROM [Books]
ORDER BY [YearPublished] DESC, [Title] ASC;
GO
--06
SELECT 
    b.[Id],
    b.[Title],
    b.[ISBN],
    g.[Name] AS [Genre]
FROM [Books] AS b
JOIN [Genres] AS g ON g.[Id] = b.[GenreId]
WHERE g.[Name] IN ('Biography', 'Historical Fiction')
ORDER BY g.[Name] ASC, b.[Title] ASC;
GO
--07
SELECT 
    l.[Name] AS [Library],
    c.[Email]
FROM [Libraries] AS l
JOIN [Contacts] AS c ON c.[Id] = l.[ContactId]
WHERE NOT EXISTS (
    SELECT 1
    FROM [LibrariesBooks] AS lb
    JOIN [Books] AS b   ON b.[Id] = lb.[BookId]
    JOIN [Genres] AS g  ON g.[Id] = b.[GenreId]
    WHERE lb.[LibraryId] = l.[Id]
      AND g.[Name] = 'Mystery'
)
ORDER BY l.[Name] ASC;
GO
--08
SELECT TOP (3)
    b.[Title],
    b.[YearPublished] AS [Year],
    g.[Name] AS [Genre]
FROM [Books] AS b
JOIN [Genres] AS g ON g.[Id] = b.[GenreId]
WHERE 
    (b.[YearPublished] > 2000 AND b.[Title] LIKE '%a%')
    OR
    (b.[YearPublished] < 1950 AND g.[Name] LIKE '%Fantasy%')
ORDER BY 
    b.[Title] ASC, 
    b.[YearPublished] DESC;
GO
--09
SELECT 
    a.[Name] AS [Author],
    c.[Email],
    c.[PostAddress] AS [Address]
FROM [Authors] AS a
JOIN [Contacts] AS c ON c.[Id] = a.[ContactId]
WHERE c.[PostAddress] LIKE '%UK%'
ORDER BY a.[Name] ASC;
GO

--10
SELECT 
    a.[Name] AS [Author],
    b.[Title],
    l.[Name] AS [Library],
    lc.[PostAddress] AS [Library Address]
FROM [Books] AS b
JOIN [Authors] AS a ON a.[Id] = b.[AuthorId]
JOIN [Genres] AS g ON g.[Id] = b.[GenreId]
JOIN [LibrariesBooks] AS lb ON lb.[BookId] = b.[Id]
JOIN [Libraries] AS l ON l.[Id] = lb.[LibraryId]
JOIN [Contacts] AS lc ON lc.[Id] = l.[ContactId]
WHERE 
    g.[Name] = 'Fiction'
    AND lc.[PostAddress] LIKE '%Denver%'
ORDER BY 
    b.[Title] ASC;
GO

--11
CREATE FUNCTION [dbo].[udf_AuthorsWithBooks] (@name NVARCHAR(100))
RETURNS INT
AS
BEGIN
    DECLARE @result INT;

    SELECT @result = COUNT(*)
    FROM (
        SELECT DISTINCT b.[Id]
        FROM [Authors] AS a
        JOIN [Books]   AS b  ON b.[AuthorId] = a.[Id]
        JOIN [LibrariesBooks] AS lb ON lb.[BookId] = b.[Id]
        WHERE a.[Name] = @name
    ) AS d;

    RETURN ISNULL(@result, 0);
END;
GO
SELECT [dbo].[udf_AuthorsWithBooks](N'J.K. Rowling');
GO
--12
CREATE PROCEDURE [usp_SearchBookByGenre]
    @genreName NVARCHAR(30),
    @city      NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DISTINCT
        b.[Title]                 AS [Title],
        b.[YearPublished]         AS [Year],
        b.[ISBN]                  AS [ISBN],
        a.[Name]                  AS [Author],
        g.[Name]                  AS [Genre]
    FROM [Books] AS b
    JOIN [Genres] AS g  ON g.[Id] = b.[GenreId]
    JOIN [Authors] AS a ON a.[Id] = b.[AuthorId]
    WHERE g.[Name] = @genreName
      AND (
            @city IS NULL
            OR EXISTS (
                SELECT 1
                FROM [LibrariesBooks] AS lb
                JOIN [Libraries] AS l   ON l.[Id] = lb.[LibraryId]
                JOIN [Contacts]  AS lc  ON lc.[Id] = l.[ContactId]
                WHERE lb.[BookId] = b.[Id]
                  AND lc.[PostAddress] LIKE N'%' + @city + N'%'
            )
          )
    ORDER BY
        [Title] ASC,
        [Year] DESC;
END;
GO
EXEC [usp_SearchBookByGenre] N'Fantasy';
EXEC [usp_SearchBookByGenre] N'Fantasy', N'Denver';
GO
