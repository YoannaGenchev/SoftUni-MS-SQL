--12
SELECT  [CountryName] AS [Country Name],
        [ISOCode] AS [ISO Code]
FROM [Countries]
WHERE LEN([CountryName]) - LEN(REPLACE(LOWER([CountryName]), 'a', '')) >= 3
ORDER BY  [ISOCode];
GO
--13
SELECT 
    p.PeakName,
    r.RiverName,
    LOWER(p.PeakName + SUBSTRING(r.RiverName, 2, LEN(r.RiverName))) AS Mix
FROM Peaks AS p
CROSS JOIN Rivers AS r
WHERE RIGHT(p.PeakName, 1) = LEFT(r.RiverName, 1)
ORDER BY Mix ASC;
