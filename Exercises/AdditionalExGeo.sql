--08
SELECT 
    p.PeakName,
    m.MountainRange AS Mountain,
    p.Elevation
FROM Peaks AS p
JOIN Mountains AS m 
    ON p.MountainId = m.Id
ORDER BY 
    p.Elevation DESC,
    p.PeakName ASC
    GO
--09
SELECT 
    p.PeakName,
    m.MountainRange AS Mountain,
    c.CountryName,
    cont.ContinentName
FROM Peaks AS p
JOIN Mountains AS m 
    ON p.MountainId = m.Id
JOIN MountainsCountries AS mc 
    ON m.Id = mc.MountainId
JOIN Countries AS c 
    ON mc.CountryCode = c.CountryCode
JOIN Continents AS cont 
    ON c.ContinentCode = cont.ContinentCode
ORDER BY 
    p.PeakName ASC,
    c.CountryName ASC
    GO
--10
SELECT 
    c.CountryName,
    cont.ContinentName,
    COUNT(r.Id) AS RiversCount,
    ISNULL(SUM(r.Length), 0) AS TotalLength
FROM Countries AS c
JOIN Continents AS cont 
    ON c.ContinentCode = cont.ContinentCode
LEFT JOIN CountriesRivers AS cr 
    ON c.CountryCode = cr.CountryCode
LEFT JOIN Rivers AS r 
    ON cr.RiverId = r.Id
GROUP BY c.CountryName, cont.ContinentName
ORDER BY 
    COUNT(r.Id) DESC,
    ISNULL(SUM(r.Length), 0) DESC,
    c.CountryName ASC
    GO
--11
SELECT 
    cur.CurrencyCode,
    cur.Description AS Currency,
    COUNT(c.CountryCode) AS NumberOfCountries
FROM Currencies AS cur
LEFT JOIN Countries AS c 
    ON cur.CurrencyCode = c.CurrencyCode
GROUP BY cur.CurrencyCode, cur.Description
ORDER BY 
    COUNT(c.CountryCode) DESC,
    cur.Description ASC
    GO
--12
SELECT 
    con.ContinentName,
    SUM(c.AreaInSqKm) AS CountriesArea,
    SUM(CAST(c.Population AS BIGINT)) AS CountriesPopulation
FROM Continents AS con
JOIN Countries AS c ON con.ContinentCode = c.ContinentCode
GROUP BY con.ContinentName
ORDER BY CountriesPopulation DESC;
--13
CREATE TABLE [Monasteries]( 
    [Id] INT PRIMARY KEY IDENTITY(1, 1),
    [Name] VARCHAR(150) NOT NULL,
    [CountryCode] CHAR(2) NOT NULL REFERENCES [Countries]([CountryCode])
)
 
GO
 
INSERT INTO [Monasteries]([Name], [CountryCode])
VALUES
('Rila Monastery “St. Ivan of Rila”', 'BG'),
('Bachkovo Monastery “Virgin Mary”', 'BG'),
('Troyan Monastery “Holy Mother''s Assumption”', 'BG'),
('Kopan Monastery', 'NP'),
('Thrangu Tashi Yangtse Monastery', 'NP'),
('Shechen Tennyi Dargyeling Monastery', 'NP'),
('Benchen Monastery', 'NP'),
('Southern Shaolin Monastery', 'CN'),
('Dabei Monastery', 'CN'),
('Wa Sau Toi', 'CN'),
('Lhunshigyia Monastery', 'CN'),
('Rakya Monastery', 'CN'),
('Monasteries of Meteora', 'GR'),
('The Holy Monastery of Stavronikita', 'GR'),
('Taung Kalat Monastery', 'MM'),
('Pa-Auk Forest Monastery', 'MM'),
('Taktsang Palphug Monastery', 'BT'),
('Sümela Monastery', 'TR')
 
UPDATE [Countries]
   SET [IsDeleted] = 1
 WHERE [CountryCode] IN (SELECT [c].[CountryCode]
                           FROM [Countries]
                             AS [c]
                           JOIN [CountriesRivers]
                             AS [cr]
                             ON [c].[CountryCode] = [cr].[CountryCode]
                           JOIN [Rivers] 
                             AS [r]
                             ON [cr].[RiverId] = [r].[Id]
                       GROUP BY [c].[CountryCode]
                         HAVING COUNT(r.Id) > 3)
 
GO
 
  SELECT [m].[Name]
      AS [Monastery],
         [c].[CountryName]
      AS [Country]
    FROM [Monasteries]
      AS [m]
    JOIN [Countries]
      AS [c]
      ON [m].[CountryCode] = [c].[CountryCode]
   WHERE [c].[IsDeleted] = 0
ORDER BY [Monastery] ASC

    
--14
UPDATE Countries
SET CountryName = 'Burma'
WHERE CountryName = 'Myanmar'

INSERT INTO Monasteries([Name], CountryCode)
VALUES ('Hanga Abbey', (SELECT CountryCode FROM Countries WHERE CountryName = 'Tanzania'))

INSERT INTO Monasteries([Name], CountryCode)
VALUES ('Myin-Tin-Daik', (SELECT CountryCode FROM Countries WHERE CountryName = 'Myanmar'))

SELECT 
    cont.ContinentName,
    c.CountryName,
    COUNT(m.Id) AS MonasteriesCount
FROM Continents AS cont
JOIN Countries AS c 
    ON cont.ContinentCode = c.ContinentCode
LEFT JOIN Monasteries AS m 
    ON c.CountryCode = m.CountryCode
WHERE c.IsDeleted = 0
GROUP BY cont.ContinentName, c.CountryName
ORDER BY 
    COUNT(m.Id) DESC,
    c.CountryName ASC
    GO