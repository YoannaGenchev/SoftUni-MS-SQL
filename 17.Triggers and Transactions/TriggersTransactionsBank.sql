--01
CREATE TABLE Logs(
    LogId INT PRIMARY KEY IDENTITY,
    AccountId INT NOT NULL,
    OldSum DECIMAL(18,4) NOT NULL,
    NewSum DECIMAL(18,4) NOT NULL
);
GO

CREATE TRIGGER tr_AccountBalanceChange
ON Accounts
AFTER UPDATE
AS
BEGIN
    INSERT INTO Logs(AccountId, OldSum, NewSum)
    SELECT 
        i.Id,
        d.Balance,
        i.Balance
    FROM inserted AS i
    JOIN deleted AS d ON i.Id = d.Id
    WHERE i.Balance != d.Balance;
END;

--02
CREATE TABLE NotificationEmails(
    Id INT PRIMARY KEY IDENTITY,
    Recipient INT NOT NULL,
    Subject NVARCHAR(200) NOT NULL,
    Body NVARCHAR(500) NOT NULL
);
GO

CREATE TRIGGER tr_LogsToEmails
ON Logs
AFTER INSERT
AS
BEGIN
    INSERT INTO NotificationEmails(Recipient, Subject, Body)
    SELECT 
        i.AccountId,
        'Balance change for account: ' + CAST(i.AccountId AS NVARCHAR(20)),
        'On ' + CONVERT(NVARCHAR(30), GETDATE(), 100) + ' your balance was changed from ' + 
        CAST(i.OldSum AS NVARCHAR(20)) + ' to ' + CAST(i.NewSum AS NVARCHAR(20)) + '.'
    FROM inserted AS i;
END;
--03
CREATE PROCEDURE usp_DepositMoney(@AccountId INT, @MoneyAmount DECIMAL(15,4))
AS
BEGIN
    BEGIN TRANSACTION;
    
    IF (@MoneyAmount <= 0)
    BEGIN
        ROLLBACK;
        RETURN;
    END
    
    UPDATE Accounts
    SET Balance = Balance + @MoneyAmount
    WHERE Id = @AccountId;
    
    COMMIT;
END;
--04
CREATE PROCEDURE usp_WithdrawMoney(@AccountId INT, @MoneyAmount DECIMAL(15,4))
AS
BEGIN
    IF (@MoneyAmount > 0)
    BEGIN
        UPDATE Accounts
        SET Balance = Balance - @MoneyAmount
        WHERE Id = @AccountId;
    END
END;
--05
CREATE PROCEDURE usp_TransferMoney(@SenderId INT, @ReceiverId INT, @Amount DECIMAL(18,4))
AS
BEGIN
    BEGIN TRANSACTION;
    
    IF (@Amount <= 0)
    BEGIN
        ROLLBACK;
        RAISERROR('Amount must be positive!', 16, 1);
        RETURN;
    END
    
    EXEC usp_WithdrawMoney @SenderId, @Amount;
    
    EXEC usp_DepositMoney @ReceiverId, @Amount;

    DECLARE @senderBalance DECIMAL(18,4) = (
        SELECT Balance 
        FROM Accounts 
        WHERE Id = @SenderId
    );
    
    IF (@senderBalance < 0)
    BEGIN
        ROLLBACK;
        RAISERROR('Insufficient funds!', 16, 1);
        RETURN;
    END
    
    COMMIT;
END;
