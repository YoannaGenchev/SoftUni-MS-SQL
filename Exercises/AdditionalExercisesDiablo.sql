--01
SELECT 
    RIGHT([Email], LEN([Email]) - CHARINDEX('@', [Email])) AS [Email Provider],
    COUNT(*) AS [Number Of Users]
FROM [Users]
GROUP BY RIGHT([Email], LEN([Email]) - CHARINDEX('@', [Email]))
ORDER BY [Number Of Users] DESC, [Email Provider] ASC;
GO

--02
SELECT 
    g.[Name] AS [Game],
    gt.[Name] AS [Game Type],
    u.[Username],
    ug.[Level],
    ug.[Cash],
    c.[Name] AS [Character]
FROM [UsersGames] AS ug
JOIN [Users] AS u ON ug.[UserId] = u.[Id]
JOIN [Games] AS g ON ug.[GameId] = g.[Id]
JOIN [GameTypes] AS gt ON g.[GameTypeId] = gt.[Id]
JOIN [Characters] AS c ON ug.[CharacterId] = c.[Id]
ORDER BY 
    ug.[Level] DESC,
    u.[Username] ASC,
    g.[Name] ASC;
GO
--03
SELECT 
    u.Username,
    g.[Name] AS Game,
    COUNT(ugi.ItemId) AS [Items Count],
    SUM(i.Price) AS [Items Price]
FROM Users AS u
JOIN UsersGames AS ug 
    ON u.Id = ug.UserId
JOIN Games AS g 
    ON g.Id = ug.GameId
JOIN UserGameItems AS ugi 
    ON ug.Id = ugi.UserGameId
JOIN Items AS i 
    ON i.Id = ugi.ItemId
GROUP BY u.Username, g.[Name]
HAVING COUNT(ugi.ItemId) >= 10
ORDER BY 
    COUNT(ugi.ItemId) DESC,
    SUM(i.Price) DESC,
    u.Username ASC
--04
WITH [Base] AS (
    SELECT ug.[UserId], ug.[GameId]
    FROM [UsersGames] AS ug
    GROUP BY ug.[UserId], ug.[GameId]
),
[ItemsAgg] AS (
    SELECT 
        ug.[UserId],
        ug.[GameId],
        SUM(s.[Strength]) AS [ItemsStrength],
        SUM(s.[Defence])  AS [ItemsDefence],
        SUM(s.[Speed])    AS [ItemsSpeed],
        SUM(s.[Mind])     AS [ItemsMind],
        SUM(s.[Luck])     AS [ItemsLuck]
    FROM [UsersGames] AS ug
    JOIN [UserGameItems] AS ugi ON ugi.[UserGameId] = ug.[Id]
    JOIN [Items] AS i            ON i.[Id] = ugi.[ItemId]
    JOIN [Statistics] AS s       ON s.[Id] = i.[StatisticId]
    GROUP BY ug.[UserId], ug.[GameId]
),
[CharAgg] AS (
    SELECT
        ug.[UserId],
        ug.[GameId],
        MAX(c.[Name])        AS [Character],
        MAX(cs.[Strength])   AS [CharStrength],
        MAX(cs.[Defence])    AS [CharDefence],
        MAX(cs.[Speed])      AS [CharSpeed],
        MAX(cs.[Mind])       AS [CharMind],
        MAX(cs.[Luck])       AS [CharLuck]
    FROM [UsersGames] AS ug
    JOIN [Characters]  AS c  ON c.[Id] = ug.[CharacterId]
    JOIN [Statistics]  AS cs ON cs.[Id] = c.[StatisticId]
    GROUP BY ug.[UserId], ug.[GameId]
),
[GameTypeAgg] AS (
    SELECT
        g.[Id] AS [GameId],
        MAX(gs.[Strength]) AS [TypeStrength],
        MAX(gs.[Defence])  AS [TypeDefence],
        MAX(gs.[Speed])    AS [TypeSpeed],
        MAX(gs.[Mind])     AS [TypeMind],
        MAX(gs.[Luck])     AS [TypeLuck]
    FROM [Games] AS g
    JOIN [GameTypes]  AS gt ON gt.[Id] = g.[GameTypeId]
    JOIN [Statistics] AS gs ON gs.[Id] = gt.[BonusStatsId]
    GROUP BY g.[Id]
)
SELECT
    u.[Username]                           AS [Username],
    g.[Name]                               AS [Game],
    ca.[Character]                         AS [Character],
    COALESCE(ia.[ItemsStrength], 0) + gta.[TypeStrength] + ca.[CharStrength] AS [Strength],
    COALESCE(ia.[ItemsDefence],  0) + gta.[TypeDefence]  + ca.[CharDefence]  AS [Defence],
    COALESCE(ia.[ItemsSpeed],    0) + gta.[TypeSpeed]    + ca.[CharSpeed]    AS [Speed],
    COALESCE(ia.[ItemsMind],     0) + gta.[TypeMind]     + ca.[CharMind]     AS [Mind],
    COALESCE(ia.[ItemsLuck],     0) + gta.[TypeLuck]     + ca.[CharLuck]     AS [Luck]
FROM [Base] AS b
JOIN [Users]       AS u   ON u.[Id] = b.[UserId]
JOIN [Games]       AS g   ON g.[Id] = b.[GameId]
JOIN [CharAgg]     AS ca  ON ca.[UserId] = b.[UserId] AND ca.[GameId] = b.[GameId]
LEFT JOIN [ItemsAgg] AS ia ON ia.[UserId] = b.[UserId] AND ia.[GameId] = b.[GameId]
JOIN [GameTypeAgg] AS gta ON gta.[GameId] = b.[GameId]
ORDER BY 
    [Strength] DESC,
    [Defence] DESC,
    [Speed] DESC,
    [Mind] DESC,
    [Luck] DESC;
--05
WITH [ItemStats] AS (
    SELECT
        i.[Name],
        i.[Price],
        i.[MinLevel],
        s.[Strength],
        s.[Defence],
        s.[Speed],
        s.[Luck],
        s.[Mind],
        AVG(s.[Mind])  OVER () AS [AvgMind],
        AVG(s.[Luck])  OVER () AS [AvgLuck],
        AVG(s.[Speed]) OVER () AS [AvgSpeed]
    FROM [Items] AS i
    JOIN [Statistics] AS s
        ON s.[Id] = i.[StatisticId]
)
SELECT
    [Name],
    [Price],
    [MinLevel],
    [Strength],
    [Defence],
    [Speed],
    [Luck],
    [Mind]
FROM [ItemStats]
WHERE
    [Mind]  > [AvgMind]
    AND [Luck]  > [AvgLuck]
    AND [Speed] > [AvgSpeed]
ORDER BY
    [Name] ASC;
GO
--06
SELECT
    i.[Name]      AS [Item],
    i.[Price]     AS [Price],
    i.[MinLevel]  AS [MinLevel],
    gt.[Name]     AS [Forbidden Game Type]
FROM [Items] AS i
LEFT JOIN [GameTypeForbiddenItems] AS gfi
    ON gfi.[ItemId] = i.[Id]
LEFT JOIN [GameTypes] AS gt
    ON gt.[Id] = gfi.[GameTypeId]
ORDER BY
    [Forbidden Game Type] DESC,
    [Item] ASC;
GO

--07
DECLARE @AlexUserId INT = (SELECT Id FROM Users WHERE Username = 'Alex');
DECLARE @GameId INT = (SELECT Id FROM Games WHERE [Name] = 'Edinburgh');
DECLARE @UserGameId INT = (SELECT Id FROM UsersGames WHERE UserId = @AlexUserId AND GameId = @GameId);
DECLARE @ItemsCost MONEY;

SELECT @ItemsCost = SUM(Price)
FROM Items
WHERE [Name] IN ('Blackguard', 'Bottomless Potion of Amplification', 'Eye of Etlich (Diablo III)', 
                 'Gem of Efficacious Toxin', 'Golden Gorget of Leoric', 'Hellfire Amulet');

BEGIN TRANSACTION;

IF (SELECT Cash FROM UsersGames WHERE Id = @UserGameId) >= @ItemsCost
BEGIN
    UPDATE UsersGames
    SET Cash = Cash - @ItemsCost
    WHERE Id = @UserGameId;
    
    INSERT INTO UserGameItems (ItemId, UserGameId)
    SELECT Id, @UserGameId
    FROM Items
    WHERE [Name] IN ('Blackguard', 'Bottomless Potion of Amplification', 'Eye of Etlich (Diablo III)', 
                     'Gem of Efficacious Toxin', 'Golden Gorget of Leoric', 'Hellfire Amulet');
    
    COMMIT TRANSACTION;
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
END

SELECT 
    u.Username,
    g.[Name],
    ug.Cash,
    i.[Name] AS [Item Name]
FROM Users AS u
JOIN UsersGames AS ug 
    ON u.Id = ug.UserId
JOIN Games AS g 
    ON g.Id = ug.GameId
JOIN UserGameItems AS ugi 
    ON ug.Id = ugi.UserGameId
JOIN Items AS i 
    ON i.Id = ugi.ItemId
WHERE g.[Name] = 'Edinburgh'
ORDER BY i.[Name] ASC
