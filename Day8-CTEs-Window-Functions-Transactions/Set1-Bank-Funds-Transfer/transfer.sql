-- Day 8 - Set 1: Bank Funds Transfer with Transactions & Savepoint (SQL Server 2025)

CREATE DATABASE BankTransferDB;
GO
USE BankTransferDB;
GO

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    holder     VARCHAR(80) NOT NULL,
    status     VARCHAR(15) NOT NULL CHECK (status IN ('Active', 'Frozen')),
    balance    DECIMAL(12,2) NOT NULL CHECK (balance >= 0)
);

CREATE TABLE transfer_log (
    log_id      INT IDENTITY(1,1) PRIMARY KEY,
    from_acct   INT NOT NULL,
    to_acct     INT NOT NULL,
    amount      DECIMAL(12,2) NOT NULL,
    log_type    VARCHAR(20) NOT NULL,
    logged_at   DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

INSERT INTO accounts VALUES
(101, 'Arjun Nair',   'Active', 50000.00),
(102, 'Meera Joshi',  'Active', 20000.00),
(103, 'Vikram Singh', 'Frozen', 15000.00);
GO

-- Task 1: Valid Funds Transfer (BEGIN TRAN, TRY...CATCH, THROW, COMMIT/ROLLBACK)
CREATE OR ALTER PROCEDURE dbo.usp_transfer_funds
    @from_id INT,
    @to_id   INT,
    @amount  DECIMAL(12,2),
    @simulate_credit_failure BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @from_status VARCHAR(15), @from_bal DECIMAL(12,2), @to_status VARCHAR(15);

        SELECT @from_status = status, @from_bal = balance
        FROM accounts WITH (UPDLOCK, ROWLOCK)
        WHERE account_id = @from_id;

        SELECT @to_status = status
        FROM accounts WITH (UPDLOCK, ROWLOCK)
        WHERE account_id = @to_id;

        IF @from_status IS NULL OR @to_status IS NULL
            THROW 50001, 'Source or destination account does not exist.', 1;
        IF @from_status <> 'Active' OR @to_status <> 'Active'
            THROW 50002, 'Both accounts must be Active.', 1;
        IF @amount <= 0 OR @from_bal < @amount
            THROW 50003, 'Insufficient balance or invalid transfer amount.', 1;

        UPDATE accounts SET balance = balance - @amount WHERE account_id = @from_id;

        IF @simulate_credit_failure = 1
            THROW 50004, 'Simulated failure after debit before credit.', 1;

        UPDATE accounts SET balance = balance + @amount WHERE account_id = @to_id;

        INSERT INTO transfer_log (from_acct, to_acct, amount, log_type)
        VALUES (@from_id, @to_id, @amount, 'TRANSFER');

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Successful transfer: 101 -> 102 for 5,000.00
EXEC dbo.usp_transfer_funds @from_id = 101, @to_id = 102, @amount = 5000.00;
SELECT 'After Successful Transfer' AS step, * FROM accounts;

-- Task 2: Deliberate failure after debit -> ROLLBACK leaves balances unchanged (45,000 & 25,000)
BEGIN TRY
    EXEC dbo.usp_transfer_funds @from_id = 101, @to_id = 102, @amount = 3000.00, @simulate_credit_failure = 1;
END TRY
BEGIN CATCH
    PRINT 'Rollback Evidence: ' + ERROR_MESSAGE();
END CATCH;
SELECT 'After Rolled-Back Failure' AS step, * FROM accounts;

-- Task 3: SAVEPOINT to roll back only the fee-posting step and retain the transfer
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE accounts SET balance = balance - 2000.00 WHERE account_id = 101;
    UPDATE accounts SET balance = balance + 2000.00 WHERE account_id = 102;
    INSERT INTO transfer_log (from_acct, to_acct, amount, log_type)
    VALUES (101, 102, 2000.00, 'TRANSFER');

    SAVE TRANSACTION sp_before_fee;

    BEGIN TRY
        -- Fee posting step fails deliberately (e.g., invalid fee rule)
        UPDATE accounts SET balance = balance - 50.00 WHERE account_id = 101;
        THROW 50005, 'Fee waiver applies - roll back fee only.', 1;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION sp_before_fee;
        PRINT 'Fee rolled back to savepoint; transfer retained.';
    END CATCH;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT 'After Savepoint Commit (101=43000, 102=27000)' AS step, * FROM accounts;
GO
