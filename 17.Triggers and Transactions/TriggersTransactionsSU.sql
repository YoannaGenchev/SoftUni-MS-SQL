--08
CREATE PROCEDURE [usp_AssignProject]
    @employeeId INT,
    @projectId  INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @CurrentProjects INT =
        (
            SELECT COUNT(*)
            FROM [EmployeesProjects]
            WHERE [EmployeeID] = @employeeId
        );

        IF (@CurrentProjects >= 3)
        BEGIN
            RAISERROR('The employee has too many projects!', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        INSERT INTO [EmployeesProjects] ([EmployeeID], [ProjectID])
        VALUES (@employeeId, @projectId);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        RAISERROR('The employee has too many projects!', 16, 1);
        RETURN;
    END CATCH
END;
--09

DROP TABLE IF EXISTS Deleted_Employees;

CREATE TABLE Deleted_Employees (
    EmployeeId INT PRIMARY KEY IDENTITY,
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    MiddleName NVARCHAR(50),
    JobTitle NVARCHAR(50),
    DepartmentId INT,
    Salary DECIMAL(15,2)
);

EXEC('
CREATE TRIGGER tr_DeletedEmployees
ON Employees
AFTER DELETE
AS
BEGIN
    INSERT INTO Deleted_Employees (FirstName, LastName, MiddleName, JobTitle, DepartmentId, Salary)
    SELECT FirstName, LastName, MiddleName, JobTitle, DepartmentId, Salary
    FROM deleted;
END;
');