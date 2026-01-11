--02
USE [EuroLeagues];
GO
SELECT * FROM [Leagues];

INSERT INTO Leagues ([Name])
VALUES ('Eredivisie');

INSERT INTO [Teams] ([Name], [City], [LeagueId])
VALUES 
    ('PSV', 'Eindhoven', 6),
    ('Ajax', 'Amsterdam', 6);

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
UPDATE PlayerStats
SET Goals = Goals + 1
WHERE PlayerId IN (
    SELECT Players.Id
    FROM Players
    JOIN PlayersTeams ON Players.Id = PlayersTeams.PlayerId
    JOIN Teams        ON PlayersTeams.TeamId = Teams.Id
    JOIN Leagues      ON Teams.LeagueId = Leagues.Id
    WHERE Players.Position = 'Forward'
      AND Leagues.Name = 'La Liga'
);

--04
DELETE FROM [PlayerStats]
WHERE EXISTS (
  SELECT 1
  FROM [Players] p
  JOIN [PlayersTeams] pt ON p.[Id] = pt.[PlayerId]
  JOIN [Teams] t ON pt.[TeamId] = t.[Id]
  JOIN [Leagues] l ON t.[LeagueId] = l.[Id]
  WHERE l.[Name] = N'Eredivisie'
    AND p.[Name] IN (N'Luuk de Jong', N'Josip Sutalo')
    AND p.[Id] = [PlayerStats].[PlayerId]
);

DELETE FROM [PlayersTeams]
WHERE EXISTS (
  SELECT 1
  FROM [Players] p
  JOIN [PlayersTeams] pt ON p.[Id] = pt.[PlayerId]
  JOIN [Teams] t ON pt.[TeamId] = t.[Id]
  JOIN [Leagues] l ON t.[LeagueId] = l.[Id]
  WHERE l.[Name] = N'Eredivisie'
    AND p.[Name] IN (N'Luuk de Jong', N'Josip Sutalo')
    AND p.[Id] = [PlayersTeams].[PlayerId]
);

DELETE FROM [Players]
WHERE EXISTS (
  SELECT 1
  FROM [Players] p
  JOIN [PlayersTeams] pt ON p.[Id] = pt.[PlayerId]
  JOIN [Teams] t ON pt.[TeamId] = t.[Id]
  JOIN [Leagues] l ON t.[LeagueId] = l.[Id]
  WHERE l.[Name] = N'Eredivisie'
    AND p.[Name] IN (N'Luuk de Jong', N'Josip Sutalo')
    AND p.[Id] = [Players].[Id]
);
--05
SELECT 
    FORMAT(Matches.MatchDate, 'yyyy-MM-dd') AS MatchDate,
    Matches.HomeTeamGoals,
    Matches.AwayTeamGoals,
    (Matches.HomeTeamGoals + Matches.AwayTeamGoals) AS TotalGoals
FROM Matches
WHERE (Matches.HomeTeamGoals + Matches.AwayTeamGoals) >= 5
ORDER BY TotalGoals DESC, Matches.MatchDate;
--06
SELECT 
    p.[Name],
    t.[City]
FROM [Players] p
JOIN [PlayersTeams] pt ON p.[Id] = pt.[PlayerId]
JOIN [Teams] t ON pt.[TeamId] = t.[Id]
WHERE p.[Name] LIKE '%Aaron%'
ORDER BY p.[Name];
--07
SELECT p.Id, p.Name, p.Position
FROM Players p
JOIN PlayersTeams pt ON p.Id = pt.PlayerId
JOIN Teams t ON pt.TeamId = t.Id
WHERE t.City = 'London'
ORDER BY p.Name;
--08
SELECT TOP 10
    ht.Name AS HomeTeamName,
    at.Name AS AwayTeamName,
    l.Name AS LeagueName,
    FORMAT(m.MatchDate, 'yyyy-MM-dd') AS MatchDate
FROM Matches m
JOIN Teams ht ON m.HomeTeamId = ht.Id
JOIN Teams at ON m.AwayTeamId = at.Id
JOIN Leagues l ON m.LeagueId = l.Id
WHERE m.MatchDate BETWEEN '2024-09-01' AND '2024-09-15'
  AND m.LeagueId % 2 = 0
ORDER BY m.MatchDate, ht.Name;
--09
SELECT 
    Teams.Id,
    Teams.Name,
    SUM(Matches.AwayTeamGoals) AS TotalAwayGoals
FROM Teams
JOIN Matches ON Teams.Id = Matches.AwayTeamId
GROUP BY Teams.Id, Teams.Name
HAVING SUM(Matches.AwayTeamGoals) >= 6
ORDER BY TotalAwayGoals DESC, Teams.Name;
--10
SELECT 
    l.Name AS LeagueName,
    ROUND(CAST(SUM(m.HomeTeamGoals + m.AwayTeamGoals) AS FLOAT) / COUNT(m.Id), 2) AS AvgScoringRate
FROM Leagues AS l
JOIN Matches AS m ON l.Id = m.LeagueId
GROUP BY l.Name
ORDER BY AvgScoringRate DESC;
--11
CREATE FUNCTION udf_LeagueTopScorer(@leagueName NVARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT TOP 1 WITH TIES
        Players.Name AS PlayerName,
        PlayerStats.Goals AS TotalGoals
    FROM Players
    JOIN PlayerStats ON Players.Id = PlayerStats.PlayerId
    JOIN PlayersTeams ON Players.Id = PlayersTeams.PlayerId
    JOIN Teams ON PlayersTeams.TeamId = Teams.Id
    JOIN Leagues ON Teams.LeagueId = Leagues.Id
    WHERE Leagues.Name = @leagueName
    ORDER BY PlayerStats.Goals DESC
);
--12
CREATE PROCEDURE usp_UpdatePlayerStats
    @PlayerId INT,
    @GoalsDelta INT = NULL,
    @AssistsDelta INT = NULL
AS
BEGIN
    IF NOT EXISTS (SELECT * FROM PlayerStats WHERE PlayerId = @PlayerId)
    BEGIN
        INSERT INTO PlayerStats (PlayerId, Goals, Assists)
        VALUES (@PlayerId, 0, 0)
    END
    
    IF @GoalsDelta IS NOT NULL
        UPDATE PlayerStats
        SET Goals = Goals + @GoalsDelta
        WHERE PlayerId = @PlayerId
    
    IF @AssistsDelta IS NOT NULL
        UPDATE PlayerStats
        SET Assists = Assists + @AssistsDelta
        WHERE PlayerId = @PlayerId
END
GO




--11.2
CREATE FUNCTION udf_LeagueTopScorer(@leagueName NVARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT TOP 1 WITH TIES
        Players.Name AS PlayerName,
        PlayerStats.Goals AS TotalGoals
    FROM Players
    JOIN PlayerStats ON Players.Id = PlayerStats.PlayerId
    JOIN PlayersTeams ON Players.Id = PlayersTeams.PlayerId
    JOIN Teams ON PlayersTeams.TeamId = Teams.Id
    JOIN Leagues ON Teams.LeagueId = Leagues.Id
    WHERE Leagues.Name = @leagueName
    ORDER BY PlayerStats.Goals DESC
);

---12.2
CREATE PROCEDURE [usp_UpdatePlayerStats]
    @PlayerId INT,
    @GoalsDelta   INT = NULL,
    @AssistsDelta INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM [PlayerStats] WHERE [PlayerId] = @PlayerId)
        INSERT INTO [PlayerStats] ([PlayerId], [Goals], [Assists])
        VALUES (@PlayerId, 0, 0);

    UPDATE [PlayerStats]
    SET
        [Goals]   = [Goals]   + COALESCE(@GoalsDelta, 0),
        [Assists] = [Assists] + COALESCE(@AssistsDelta, 0)
    WHERE [PlayerId] = @PlayerId;
END;
GO
