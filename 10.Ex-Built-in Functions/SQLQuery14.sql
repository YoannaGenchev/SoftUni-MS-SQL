--14
SELECT TOP (50)
    [Name],
    CONVERT(VARCHAR(10), [Start], 120) AS [Start]
FROM [Games]
WHERE YEAR([Start]) IN (2011, 2012)
ORDER BY [Start] ASC, [Name] ASC;
GO
--15
SELECT 
    [Username],
    SUBSTRING([Email], CHARINDEX('@', [Email]) + 1, LEN([Email])) AS [Email Provider]
FROM [Users]
ORDER BY [Email Provider] ASC, [Username] ASC;
GO
--16
SELECT 
    [Username], 
    [IpAddress]
FROM [Users]
WHERE [IpAddress] LIKE '___.1%.%.___'
ORDER BY [Username] ASC;
GO

--17
SELECT 
    [Name] AS [Game],
    CASE 
        WHEN DATEPART(HOUR, [Start]) BETWEEN 0 AND 11  THEN 'Morning'
        WHEN DATEPART(HOUR, [Start]) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS [Part of the Day],
    CASE 
        WHEN [Duration] IS NULL            THEN 'Extra Long'
        WHEN [Duration] <= 3               THEN 'Extra Short'
        WHEN [Duration] BETWEEN 4 AND 6    THEN 'Short'
        ELSE 'Long'
    END AS [Duration]
FROM [Games]
ORDER BY [Name] ASC, [Duration] ASC, [Part of the Day] ASC;
GO
