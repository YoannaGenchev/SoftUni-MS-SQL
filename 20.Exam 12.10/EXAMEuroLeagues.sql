CREATE DATABASE [EuroLeagues];
GO
USE [EuroLeagues];
GO
--01
CREATE TABLE [Leagues] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Name] NVARCHAR(50) NOT NULL
);

CREATE TABLE [Teams] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Name] NVARCHAR(50) NOT NULL,
    [City] NVARCHAR(50) NOT NULL,
    [LeagueId] INT NOT NULL,
    FOREIGN KEY ([LeagueId]) REFERENCES [Leagues]([Id])
);

CREATE TABLE [Players] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Name] NVARCHAR(100) NOT NULL,
    [Position] NVARCHAR(20) NOT NULL
);

CREATE TABLE [Matches] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [HomeTeamId] INT NOT NULL,
    [AwayTeamId] INT NOT NULL,
    [MatchDate] DATETIME2 NOT NULL,
    [HomeTeamGoals] INT NOT NULL DEFAULT 0,
    [AwayTeamGoals] INT NOT NULL DEFAULT 0,
    [LeagueId] INT NOT NULL,
    FOREIGN KEY ([HomeTeamId]) REFERENCES [Teams]([Id]),
    FOREIGN KEY ([AwayTeamId]) REFERENCES [Teams]([Id]),
    FOREIGN KEY ([LeagueId]) REFERENCES [Leagues]([Id])
);

CREATE TABLE [PlayersTeams] (
    [PlayerId] INT NOT NULL,
    [TeamId] INT NOT NULL,
    CONSTRAINT [PK_PlayersTeams] PRIMARY KEY ([PlayerId], [TeamId]),
    CONSTRAINT [FK_PlayersTeams_Players] FOREIGN KEY ([PlayerId]) REFERENCES [Players]([Id]),
    CONSTRAINT [FK_PlayersTeams_Teams] FOREIGN KEY ([TeamId]) REFERENCES [Teams]([Id])
);

CREATE TABLE [PlayerStats] (
    [PlayerId] INT PRIMARY KEY NOT NULL,
    [Goals] INT NOT NULL DEFAULT 0,
    [Assists] INT NOT NULL DEFAULT 0,
    FOREIGN KEY ([PlayerId]) REFERENCES [Players]([Id])
);

CREATE TABLE [TeamStats] (
    [TeamId] INT PRIMARY KEY NOT NULL,
    [Wins] INT NOT NULL DEFAULT 0,
    [Draws] INT NOT NULL DEFAULT 0,
    [Losses] INT NOT NULL DEFAULT 0,
    FOREIGN KEY ([TeamId]) REFERENCES [Teams]([Id])
);
--02
/*USE [EuroLeagues];
GO

INSERT INTO [Leagues] ([Name])
VALUES ('Eredivisie');
USE [EuroLeagues];
GO

INSERT INTO [Teams] ([Name], [City], [LeagueId])
VALUES 
    ('PSV', 'Eindhoven', 6),
    ('Ajax', 'Amsterdam', 6);

USE [EuroLeagues];
GO

INSERT INTO [Players] ([Name], [Position])
VALUES 
    ('Luuk de Jong', 'Forward'),
    ('Josip Sutalo', 'Defender');

INSERT INTO [Matches] ([HomeTeamId], [AwayTeamId], [MatchDate], [HomeTeamGoals], [AwayTeamGoals], [LeagueId])
VALUES (98, 97, '2024-11-02 20:45:00', 3, 2, 6);

INSERT INTO [PlayersTeams] ([PlayerId], [TeamId])
VALUES 
    (2305, 97),
    (2306, 98);

INSERT INTO [PlayerStats] ([PlayerId], [Goals], [Assists])
VALUES 
    (2305, 2, 0),
    (2306, 2, 0);

INSERT INTO [TeamStats] ([TeamId], [Wins], [Draws], [Losses])
VALUES 
    (97, 15, 1, 3),
    (98, 14, 3, 2);
--03
UPDATE [PlayerStats]
SET [Goals] = [Goals] + 1
WHERE [PlayerId] IN (
    SELECT p.[Id]
    FROM [Players] AS p
    JOIN [PlayersTeams] AS pt ON p.[Id] = pt.[PlayerId]
    JOIN [Teams] AS t ON pt.[TeamId] = t.[Id]
    JOIN [Leagues] AS l ON t.[LeagueId] = l.[Id]
    WHERE p.[Position] = 'Forward' 
        AND l.[Name] = 'La Liga'
);
--04
-- Delete from PlayerStats
DELETE FROM [PlayerStats]
WHERE [PlayerId] IN (
    SELECT p.[Id]
    FROM [Players] AS p
    JOIN [PlayersTeams] AS pt ON p.[Id] = pt.[PlayerId]
    JOIN [Teams] AS t ON pt.[TeamId] = t.[Id]
    JOIN [Leagues] AS l ON t.[LeagueId] = l.[Id]
    WHERE l.[Name] = 'Eredivisie' 
        AND p.[Name] IN ('Luuk de Jong', 'Josip Sutalo')
);

-- Delete from PlayersTeams
DELETE FROM [PlayersTeams]
WHERE [PlayerId] IN (
    SELECT p.[Id]
    FROM [Players] AS p
    JOIN [PlayersTeams] AS pt ON p.[Id] = pt.[PlayerId]
    JOIN [Teams] AS t ON pt.[TeamId] = t.[Id]
    JOIN [Leagues] AS l ON t.[LeagueId] = l.[Id]
    WHERE l.[Name] = 'Eredivisie' 
        AND p.[Name] IN ('Luuk de Jong', 'Josip Sutalo')
);

-- Delete from Players
DELETE FROM [Players]
WHERE [Id] IN (
    SELECT p.[Id]
    FROM [Players] AS p
    JOIN [PlayersTeams] AS pt ON p.[Id] = pt.[PlayerId]
    JOIN [Teams] AS t ON pt.[TeamId] = t.[Id]
    JOIN [Leagues] AS l ON t.[LeagueId] = l.[Id]
    WHERE l.[Name] = 'Eredivisie' 
        AND p.[Name] IN ('Luuk de Jong', 'Josip Sutalo')
);
--05
SELECT 
    FORMAT(m.[MatchDate], 'yyyy-MM-dd') AS [MatchDate],
    m.[HomeTeamGoals],
    m.[AwayTeamGoals],
    (m.[HomeTeamGoals] + m.[AwayTeamGoals]) AS [TotalGoals]
FROM [Matches] AS m
WHERE (m.[HomeTeamGoals] + m.[AwayTeamGoals]) >= 5
ORDER BY [TotalGoals] DESC, m.[MatchDate] ASC;
GO
--06
SELECT 
    p.[Name],
    t.[City]
FROM [Players] AS p
JOIN [PlayersTeams] AS pt ON p.[Id] = pt.[PlayerId]
JOIN [Teams] AS t ON pt.[TeamId] = t.[Id]
WHERE p.[Name] LIKE '%Aaron%'
ORDER BY p.[Name] ASC;
GO
--07
SELECT 
    p.[Id],
    p.[Name],
    p.[Position]
FROM [Players] AS p
JOIN [PlayersTeams] AS pt ON p.[Id] = pt.[PlayerId]
JOIN [Teams] AS t ON pt.[TeamId] = t.[Id]
WHERE t.[City] = 'London'
ORDER BY p.[Name] ASC;
GO
--08
SELECT TOP 10
    ht.[Name] AS [HomeTeamName],
    at.[Name] AS [AwayTeamName],
    l.[Name] AS [LeagueName],
    FORMAT(m.[MatchDate], 'yyyy-MM-dd') AS [MatchDate]
FROM [Matches] AS m
JOIN [Teams] AS ht ON m.[HomeTeamId] = ht.[Id]
JOIN [Teams] AS at ON m.[AwayTeamId] = at.[Id]
JOIN [Leagues] AS l ON m.[LeagueId] = l.[Id]
WHERE m.[MatchDate] >= '2024-09-01' 
    AND m.[MatchDate] <= '2024-09-15'
    AND m.[LeagueId] % 2 = 0
ORDER BY m.[MatchDate] ASC, ht.[Name] ASC;
GO
--09
SELECT 
    t.[Id],
    t.[Name],
    SUM(m.[AwayTeamGoals]) AS [TotalAwayGoals]
FROM [Teams] AS t
JOIN [Matches] AS m ON t.[Id] = m.[AwayTeamId]
GROUP BY t.[Id], t.[Name]
HAVING SUM(m.[AwayTeamGoals]) >= 6
ORDER BY [TotalAwayGoals] DESC, t.[Name] ASC;
GO
--10
SELECT 
    l.[Name] AS [LeagueName],
    ROUND(CAST(SUM(m.[HomeTeamGoals] + m.[AwayTeamGoals]) AS FLOAT) / COUNT(m.[Id]), 2) AS [AvgScoringRate]
FROM [Leagues] AS l
JOIN [Matches] AS m ON l.[Id] = m.[LeagueId]
GROUP BY l.[Name]
ORDER BY [AvgScoringRate] DESC;
GO
--11
CREATE FUNCTION [udf_LeagueTopScorer](@leagueName NVARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT TOP 1 WITH TIES
        p.[Name] AS [PlayerName],
        ps.[Goals] AS [TotalGoals]
    FROM [Players] AS p
    JOIN [PlayerStats] AS ps ON p.[Id] = ps.[PlayerId]
    JOIN [PlayersTeams] AS pt ON p.[Id] = pt.[PlayerId]
    JOIN [Teams] AS t ON pt.[TeamId] = t.[Id]
    JOIN [Leagues] AS l ON t.[LeagueId] = l.[Id]
    WHERE l.[Name] = @leagueName
    ORDER BY ps.[Goals] DESC
);
GO
--12
CREATE PROCEDURE [usp_UpdatePlayerStats]
    @PlayerId INT,
    @GoalsDelta INT = NULL,
    @AssistsDelta INT = NULL
AS
BEGIN
    IF @GoalsDelta IS NOT NULL
    BEGIN
        UPDATE [PlayerStats]
        SET [Goals] = [Goals] + @GoalsDelta
        WHERE [PlayerId] = @PlayerId;
    END

    IF @AssistsDelta IS NOT NULL
    BEGIN
        UPDATE [PlayerStats]
        SET [Assists] = [Assists] + @AssistsDelta
        WHERE [PlayerId] = @PlayerId;
    END
END;
GO/*