--01
SELECT COUNT(*) AS [Count]
FROM WizzardDeposits;
GO
--02
SELECT MAX(MagicWandSize) AS LongestMagicWand
FROM WizzardDeposits;
GO
--03
SELECT 
    DepositGroup,
    MAX(MagicWandSize) AS LongestMagicWand
FROM WizzardDeposits
GROUP BY DepositGroup;
GO
--04
SELECT TOP 2
    DepositGroup
FROM WizzardDeposits
GROUP BY DepositGroup
ORDER BY AVG(MagicWandSize) ASC;
GO
--05
SELECT 
    DepositGroup,
    SUM(DepositAmount) AS TotalSum
FROM WizzardDeposits
GROUP BY DepositGroup;
GO
--06
SELECT 
    DepositGroup,
    SUM(DepositAmount) AS TotalSum
FROM WizzardDeposits
WHERE MagicWandCreator = 'Ollivander family'
GROUP BY DepositGroup;
GO
--07
SELECT 
    DepositGroup,
    SUM(DepositAmount) AS TotalSum
FROM WizzardDeposits
WHERE MagicWandCreator = 'Ollivander family'
GROUP BY DepositGroup
HAVING SUM(DepositAmount) < 150000
ORDER BY TotalSum DESC;
GO
--08
SELECT 
    DepositGroup,
    MagicWandCreator,
    MIN(DepositCharge) AS MinDepositCharge
FROM WizzardDeposits
GROUP BY DepositGroup, MagicWandCreator
ORDER BY MagicWandCreator ASC, DepositGroup ASC;
GO
--09
SELECT 
    CASE
        WHEN Age BETWEEN 0 AND 10 THEN '[0-10]'
        WHEN Age BETWEEN 11 AND 20 THEN '[11-20]'
        WHEN Age BETWEEN 21 AND 30 THEN '[21-30]'
        WHEN Age BETWEEN 31 AND 40 THEN '[31-40]'
        WHEN Age BETWEEN 41 AND 50 THEN '[41-50]'
        WHEN Age BETWEEN 51 AND 60 THEN '[51-60]'
        ELSE '[61+]'
    END AS AgeGroup,
    COUNT(*) AS WizardCount
FROM WizzardDeposits
GROUP BY 
    CASE
        WHEN Age BETWEEN 0 AND 10 THEN '[0-10]'
        WHEN Age BETWEEN 11 AND 20 THEN '[11-20]'
        WHEN Age BETWEEN 21 AND 30 THEN '[21-30]'
        WHEN Age BETWEEN 31 AND 40 THEN '[31-40]'
        WHEN Age BETWEEN 41 AND 50 THEN '[41-50]'
        WHEN Age BETWEEN 51 AND 60 THEN '[51-60]'
        ELSE '[61+]'
    END;
    GO
--10
SELECT 
    LEFT(FirstName, 1) AS FirstLetter
FROM WizzardDeposits
WHERE DepositGroup = 'Troll Chest'
GROUP BY LEFT(FirstName, 1)
ORDER BY FirstLetter ASC;
GO

--11
SELECT 
    DepositGroup,
    IsDepositExpired,
    AVG(DepositInterest) AS AverageInterest
FROM WizzardDeposits
WHERE DepositStartDate > '1985-01-01'
GROUP BY DepositGroup, IsDepositExpired
ORDER BY DepositGroup DESC, IsDepositExpired ASC;
GO

--12
SELECT 
    SUM(Difference) AS SumDifference
FROM (
    SELECT 
        DepositAmount - LEAD(DepositAmount) OVER (ORDER BY Id) AS Difference
    FROM WizzardDeposits
) AS Differences;
GO
