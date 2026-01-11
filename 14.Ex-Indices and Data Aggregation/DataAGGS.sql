--13
SELECT 
    DepartmentID,
    SUM(Salary) AS TotalSalary
FROM Employees
GROUP BY DepartmentID
ORDER BY DepartmentID ASC;
GO
--14
SELECT 
    DepartmentID,
    MIN(Salary) AS MinimumSalary
FROM Employees
WHERE DepartmentID IN (2, 5, 7) 
    AND HireDate > '2000-01-01'
GROUP BY DepartmentID;
GO
--15
SELECT *
INTO HighPaidEmployees
FROM Employees
WHERE Salary > 30000;

DELETE FROM HighPaidEmployees
WHERE ManagerID = 42;

UPDATE HighPaidEmployees
SET Salary = Salary + 5000
WHERE DepartmentID = 1;

SELECT 
    DepartmentID,
    AVG(Salary) AS AverageSalary
FROM HighPaidEmployees
GROUP BY DepartmentID;
GO
--16
SELECT 
    DepartmentID,
    MAX(Salary) AS MaxSalary
FROM Employees
GROUP BY DepartmentID
HAVING MAX(Salary) NOT BETWEEN 30000 AND 70000;
GO
--17
SELECT 
    COUNT(*) AS [Count]
FROM Employees
WHERE ManagerID IS NULL;
GO
--18
SELECT DISTINCT
    DepartmentID,
    Salary AS ThirdHighestSalary
FROM (
    SELECT 
        DepartmentID,
        Salary,
        DENSE_RANK() OVER (PARTITION BY DepartmentID ORDER BY Salary DESC) AS SalaryRank
    FROM Employees
) AS RankedSalaries
WHERE SalaryRank = 3;
GO
--19
SELECT TOP 10
    e.FirstName,
    e.LastName,
    e.DepartmentID
FROM Employees AS e
WHERE e.Salary > (
    SELECT AVG(Salary)
    FROM Employees
    WHERE DepartmentID = e.DepartmentID
)
ORDER BY e.DepartmentID ASC;
GO
