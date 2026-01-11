--06
CREATE TRIGGER tr_RestrictItemLevel
ON UserGameItems
INSTEAD OF INSERT
AS
BEGIN
    INSERT INTO UserGameItems(ItemId, UserGameId)
    SELECT i.ItemId, i.UserGameId
    FROM inserted AS i
    JOIN UsersGames AS ug ON i.UserGameId = ug.Id
    JOIN Items AS it ON i.ItemId = it.Id
    WHERE it.MinLevel <= ug.Level;
END;
GO

UPDATE UsersGames
SET Cash = Cash + 50000
WHERE UserId IN (
    SELECT Id FROM Users
    WHERE Username IN ('baleremuda', 'loosenoise', 'inguinalself', 'buildingdeltoid', 'monoxidecos')
) AND GameId = (SELECT Id FROM Games WHERE Name = 'Bali');

DECLARE @GameBaliId INT = (SELECT Id FROM Games WHERE Name = 'Bali');

INSERT INTO UserGameItems(ItemId, UserGameId)
SELECT i.Id, ug.Id
FROM Items AS i
JOIN UsersGames AS ug ON ug.GameId = @GameBaliId
JOIN Users AS u ON ug.UserId = u.Id
WHERE u.Username IN ('baleremuda', 'loosenoise', 'inguinalself', 'buildingdeltoid', 'monoxidecos')
  AND i.Id BETWEEN 251 AND 299
  AND i.MinLevel <= ug.Level;

UPDATE UsersGames
SET Cash = Cash - (
    SELECT SUM(i.Price)
    FROM Items AS i
    JOIN UserGameItems AS ugi ON i.Id = ugi.ItemId
    WHERE ugi.UserGameId = UsersGames.Id
      AND i.Id BETWEEN 251 AND 299
)
WHERE Id IN (
    SELECT ug.Id
    FROM UsersGames AS ug
    JOIN Users AS u ON ug.UserId = u.Id
    WHERE u.Username IN ('baleremuda', 'loosenoise', 'inguinalself', 'buildingdeltoid', 'monoxidecos')
      AND ug.GameId = @GameBaliId
);

INSERT INTO UserGameItems(ItemId, UserGameId)
SELECT i.Id, ug.Id
FROM Items AS i
JOIN UsersGames AS ug ON ug.GameId = @GameBaliId
JOIN Users AS u ON ug.UserId = u.Id
WHERE u.Username IN ('baleremuda', 'loosenoise', 'inguinalself', 'buildingdeltoid', 'monoxidecos')
  AND i.Id BETWEEN 501 AND 539
  AND i.MinLevel <= ug.Level;

UPDATE UsersGames
SET Cash = Cash - (
    SELECT SUM(i.Price)
    FROM Items AS i
    JOIN UserGameItems AS ugi ON i.Id = ugi.ItemId
    WHERE ugi.UserGameId = UsersGames.Id
      AND i.Id BETWEEN 501 AND 539
)
WHERE Id IN (
    SELECT ug.Id
    FROM UsersGames AS ug
    JOIN Users AS u ON ug.UserId = u.Id
    WHERE u.Username IN ('baleremuda', 'loosenoise', 'inguinalself', 'buildingdeltoid', 'monoxidecos')
      AND ug.GameId = @GameBaliId
);

SELECT 
    u.Username,
    g.Name,
    ug.Cash,
    i.Name AS [Item Name]
FROM Users AS u
JOIN UsersGames AS ug ON u.Id = ug.UserId
JOIN Games AS g ON ug.GameId = g.Id
JOIN UserGameItems AS ugi ON ug.Id = ugi.UserGameId
JOIN Items AS i ON ugi.ItemId = i.Id
WHERE g.Name = 'Bali'
  AND u.Username IN ('baleremuda', 'loosenoise', 'inguinalself', 'buildingdeltoid', 'monoxidecos')
ORDER BY u.Username, i.Name;


--07
DECLARE @gameName NVARCHAR(50) = 'Safflower';
DECLARE @username NVARCHAR(50) = 'Stamat';

DECLARE @userGameId INT =
(
  SELECT ug.[Id]
  FROM [UsersGames] AS ug
  JOIN [Users] AS u ON ug.[UserId] = u.[Id]
  JOIN [Games] AS g ON ug.[GameId] = g.[Id]
  WHERE u.[Username] = @username
    AND g.[Name] = @gameName
);

DECLARE @userGameLevel INT = (
  SELECT [Level]
  FROM [UsersGames]
  WHERE [Id] = @userGameId
);

DECLARE @itemsCost MONEY, @availableCash MONEY, @minLevel INT, @maxLevel INT;

SET @minLevel = 11;
SET @maxLevel = 12;

SET @availableCash = (
  SELECT [Cash] FROM [UsersGames] WHERE [Id] = @userGameId
);

SET @itemsCost = (
  SELECT SUM([Price])
  FROM [Items]
  WHERE [MinLevel] BETWEEN @minLevel AND @maxLevel
);

IF (@availableCash >= @itemsCost AND @userGameLevel >= @maxLevel)
BEGIN
  BEGIN TRANSACTION;

  UPDATE [UsersGames]
  SET [Cash] = [Cash] - @itemsCost
  WHERE [Id] = @userGameId;

  IF (@@ROWCOUNT <> 1)
  BEGIN
    ROLLBACK;
    RAISERROR('Could not make payment', 16, 1);
  END
  ELSE
  BEGIN
    INSERT INTO [UserGameItems] ([ItemId], [UserGameId])
      SELECT [Id], @userGameId
      FROM [Items]
      WHERE [MinLevel] BETWEEN @minLevel AND @maxLevel;

    IF ((SELECT COUNT(*) FROM [Items] WHERE [MinLevel] BETWEEN @minLevel AND @maxLevel) <> @@ROWCOUNT)
    BEGIN
      ROLLBACK;
      RAISERROR('Could not buy items', 16, 1);
    END
    ELSE
      COMMIT;
  END
END

SET @minLevel = 19;
SET @maxLevel = 21;

SET @availableCash = (
  SELECT [Cash] FROM [UsersGames] WHERE [Id] = @userGameId
);

SET @itemsCost = (
  SELECT SUM([Price])
  FROM [Items]
  WHERE [MinLevel] BETWEEN @minLevel AND @maxLevel
);

IF (@availableCash >= @itemsCost AND @userGameLevel >= @maxLevel)
BEGIN
  BEGIN TRANSACTION;

  UPDATE [UsersGames]
  SET [Cash] = [Cash] - @itemsCost
  WHERE [Id] = @userGameId;

  IF (@@ROWCOUNT <> 1)
  BEGIN
    ROLLBACK;
    RAISERROR('Could not make payment', 16, 1);
  END
  ELSE
  BEGIN
    INSERT INTO [UserGameItems] ([ItemId], [UserGameId])
      SELECT [Id], @userGameId
      FROM [Items]
      WHERE [MinLevel] BETWEEN @minLevel AND @maxLevel;

    IF ((SELECT COUNT(*) FROM [Items] WHERE [MinLevel] BETWEEN @minLevel AND @maxLevel) <> @@ROWCOUNT)
    BEGIN
      ROLLBACK;
      RAISERROR('Could not buy items', 16, 1);
    END
    ELSE
      COMMIT;
  END
END

SELECT [i].[Name] AS [Item Name]
FROM [UserGameItems] AS ugi
JOIN [Items] AS i  ON i.[Id] = ugi.[ItemId]
JOIN [UsersGames] AS ug ON ug.[Id] = ugi.[UserGameId]
JOIN [Games] AS g  ON g.[Id] = ug.[GameId]
WHERE g.[Name] = @gameName
ORDER BY [Item Name];
