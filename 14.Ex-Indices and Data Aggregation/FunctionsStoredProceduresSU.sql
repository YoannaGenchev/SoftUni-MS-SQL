--01
CREATE PROCEDURE [usp_GetEmployeesSalaryAbove35000]
AS
BEGIN
    SELECT 
        [FirstName],
        [LastName]
    FROM [Employees]
    WHERE [Salary] > 35000;
END;
GO


EXEC [usp_GetEmployeesSalaryAbove35000];
GO

--02
CREATE PROCEDURE usp_GetEmployeesSalaryAboveNumber(@minSalary DECIMAL(18,4))
AS
BEGIN
    SELECT 
        FirstName AS [First Name],
        LastName AS [Last Name]
    FROM Employees
    WHERE Salary >= @minSalary;
END

EXEC usp_GetEmployeesSalaryAboveNumber @minSalary = 48100;
GO
--03
CREATE PROCEDURE usp_GetTownsStartingWith
    @StartingString NVARCHAR(50)
AS
BEGIN
    SELECT 
        [Name] AS [Town]
    FROM [Towns]
    WHERE [Name] LIKE @StartingString + '%';
END;
GO

EXEC usp_GetTownsStartingWith @StartingString = 'b';
GO
--04
CREATE PROCEDURE usp_GetEmployeesFromTown
    @TownName NVARCHAR(50)
AS
BEGIN
    SELECT 
        e.[FirstName] AS [First Name],
        e.[LastName]  AS [Last Name]
    FROM [Employees] AS e
    JOIN [Addresses] AS a 
        ON e.[AddressID] = a.[AddressID]
    JOIN [Towns] AS t 
        ON a.[TownID] = t.[TownID]
    WHERE t.[Name] = @TownName;
END;
--05
CREATE FUNCTION ufn_GetSalaryLevel1 (@salary DECIMAL(18,4))
RETURNS NVARCHAR(10)
AS
BEGIN
    DECLARE @result NVARCHAR(10);

    IF (@salary < 30000)
        SET @result = 'Low';
    ELSE IF (@salary BETWEEN 30000 AND 50000)
        SET @result = 'Average';
    ELSE 
        SET @result = 'High';

    RETURN @result;
END;

--06
CREATE PROCEDURE usp_EmployeesBySalaryLevel3
    @LevelOfSalary NVARCHAR(10)
AS
BEGIN
    SELECT 
        [FirstName] AS [First Name],
        [LastName] AS [Last Name]
    FROM [Employees]
    WHERE dbo.ufn_GetSalaryLevel3([Salary]) = @LevelOfSalary;
END;

--07
CREATE FUNCTION ufn_IsWordComprised(@setOfLetters NVARCHAR(50), @word NVARCHAR(50))
RETURNS BIT
AS
BEGIN
    DECLARE @index INT = 1;
    DECLARE @currentLetter CHAR(1);
    
    WHILE (@index <= LEN(@word))
    BEGIN
        SET @currentLetter = SUBSTRING(@word, @index, 1);
        
        IF (CHARINDEX(@currentLetter, @setOfLetters) = 0)
        BEGIN
            RETURN 0;
        END
        
        SET @index = @index + 1;
    END
    
    RETURN 1;
END;
--08
CREATE PROCEDURE usp_DeleteEmployeesFromDepartment
    @departmentId INT
AS
BEGIN
    ALTER TABLE [Departments]
    ALTER COLUMN [ManagerID] INT NULL;
    
    UPDATE [Departments]
    SET [ManagerID] = NULL
    WHERE [DepartmentID] = @departmentId;
    
    UPDATE [Departments]
    SET [ManagerID] = NULL
    WHERE [ManagerID] IN (
        SELECT [EmployeeID]
        FROM [Employees]
        WHERE [DepartmentID] = @departmentId
    );
    
    UPDATE [Employees]
    SET [ManagerID] = NULL
    WHERE [ManagerID] IN (
        SELECT [EmployeeID]
        FROM [Employees]
        WHERE [DepartmentID] = @departmentId
    );

    UPDATE [Employees]
    SET [ManagerID] = NULL
    WHERE [DepartmentID] = @departmentId;
    
    DELETE FROM [EmployeesProjects]
    WHERE [EmployeeID] IN (
        SELECT [EmployeeID]
        FROM [Employees]
        WHERE [DepartmentID] = @departmentId
    );

    DELETE FROM [Employees]
    WHERE [DepartmentID] = @departmentId;
    
    DELETE FROM [Departments]
    WHERE [DepartmentID] = @departmentId;
    
    SELECT COUNT(*) AS [Employees Count]
    FROM [Employees]
    WHERE [DepartmentID] = @departmentId;
END;