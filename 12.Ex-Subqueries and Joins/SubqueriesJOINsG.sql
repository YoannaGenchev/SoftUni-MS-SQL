--12
SELECT 
    c.CountryCode,
    m.MountainRange,
    p.PeakName,
    p.Elevation
FROM Countries AS c
JOIN MountainsCountries AS mc ON c.CountryCode = mc.CountryCode
JOIN Mountains AS m ON mc.MountainId = m.Id
JOIN Peaks AS p ON m.Id = p.MountainId
WHERE c.CountryCode = 'BG' AND p.Elevation > 2835
ORDER BY p.Elevation DESC;
GO
--13
SELECT 
    c.CountryCode,
    COUNT(mc.MountainId) AS MountainRanges
FROM Countries AS c
JOIN MountainsCountries AS mc ON c.CountryCode = mc.CountryCode
WHERE c.CountryCode IN ('US', 'RU', 'BG')
GROUP BY c.CountryCode;
GO
--14
SELECT TOP 5
    c.CountryName,
    r.RiverName
FROM Countries AS c
LEFT JOIN CountriesRivers AS cr ON c.CountryCode = cr.CountryCode
LEFT JOIN Rivers AS r ON cr.RiverId = r.Id
JOIN Continents AS cont ON c.ContinentCode = cont.ContinentCode
WHERE cont.ContinentName = 'Africa'
ORDER BY c.CountryName ASC;
GO
--15
SELECT 
    ContinentCode,
    CurrencyCode,
    CurrencyUsage
FROM (
    SELECT 
        c.ContinentCode,
        c.CurrencyCode,
        COUNT(*) AS CurrencyUsage,
        DENSE_RANK() OVER (PARTITION BY c.ContinentCode ORDER BY COUNT(*) DESC) AS Rank
    FROM Countries AS c
    GROUP BY c.ContinentCode, c.CurrencyCode
    HAVING COUNT(*) > 1
) AS CurrencyRanking
WHERE Rank = 1
ORDER BY ContinentCode;
GO
--16
SELECT COUNT(*) AS [Count]
FROM Countries AS c
LEFT JOIN MountainsCountries AS mc ON c.CountryCode = mc.CountryCode
WHERE mc.MountainId IS NULL;
GO
--17
SELECT TOP 5
    c.CountryName,
    MAX(p.Elevation) AS HighestPeakElevation,
    MAX(r.Length) AS LongestRiverLength
FROM Countries AS c
LEFT JOIN MountainsCountries AS mc ON c.CountryCode = mc.CountryCode
LEFT JOIN Peaks AS p ON mc.MountainId = p.MountainId
LEFT JOIN CountriesRivers AS cr ON c.CountryCode = cr.CountryCode
LEFT JOIN Rivers AS r ON cr.RiverId = r.Id
GROUP BY c.CountryName
ORDER BY HighestPeakElevation DESC, LongestRiverLength DESC, c.CountryName ASC;
GO
--18
SELECT TOP 5
    c.CountryName AS Country,
    ISNULL(p.PeakName, '(no highest peak)') AS [Highest Peak Name],
    ISNULL(p.Elevation, 0) AS [Highest Peak Elevation],
    ISNULL(m.MountainRange, '(no mountain)') AS Mountain
FROM Countries AS c
LEFT JOIN MountainsCountries AS mc ON c.CountryCode = mc.CountryCode
LEFT JOIN Mountains AS m ON mc.MountainId = m.Id
LEFT JOIN Peaks AS p ON m.Id = p.MountainId AND p.Elevation = (
    SELECT MAX(p2.Elevation)
    FROM Peaks AS p2
    JOIN Mountains AS m2 ON p2.MountainId = m2.Id
    JOIN MountainsCountries AS mc2 ON m2.Id = mc2.MountainId
    WHERE mc2.CountryCode = c.CountryCode
)
ORDER BY c.CountryName ASC, [Highest Peak Name] ASC;
GO