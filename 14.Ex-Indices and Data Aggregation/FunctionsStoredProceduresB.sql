--09
CREATE PROCEDURE usp_GetHoldersFullName
AS
BEGIN
    SELECT 
        [FirstName] + ' ' + [LastName] AS [Full Name]
    FROM [AccountHolders];
END;
--10
CREATE PROCEDURE usp_GetHoldersWithBalanceHigherThan
    @number DECIMAL(18,4)
AS
BEGIN
    SELECT 
        ah.[FirstName] AS [First Name],
        ah.[LastName] AS [Last Name]
    FROM [AccountHolders] AS ah
    JOIN [Accounts] AS a ON ah.[Id] = a.[AccountHolderId]
    GROUP BY ah.[Id], ah.[FirstName], ah.[LastName]
    HAVING SUM(a.[Balance]) > @number
    ORDER BY ah.[FirstName], ah.[LastName];
END;
--11
CREATE FUNCTION ufn_CalculateFutureValue
    (@sum DECIMAL(18,4), @yearlyInterestRate FLOAT, @numberOfYears INT)
RETURNS DECIMAL(18,4)
AS
BEGIN
    DECLARE @futureValue DECIMAL(18,4);
    
    SET @futureValue = @sum * POWER((1 + @yearlyInterestRate), @numberOfYears);
    
    RETURN @futureValue;
END;
--12
CREATE PROCEDURE usp_CalculateFutureValueForAccount
    (@accountId INT, @interestRate FLOAT)
AS
BEGIN
    SELECT 
        a.[Id] AS [Account Id],
        ah.[FirstName] AS [First Name],
        ah.[LastName] AS [Last Name],
        a.[Balance] AS [Current Balance],
        dbo.ufn_CalculateFutureValue(a.[Balance], @interestRate, 5) AS [Balance in 5 years]
    FROM [Accounts] AS a
    JOIN [AccountHolders] AS ah ON a.[AccountHolderId] = ah.[Id]
    WHERE a.[Id] = @accountId;
END;