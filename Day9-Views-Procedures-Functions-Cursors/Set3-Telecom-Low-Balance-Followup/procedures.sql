-- Day 9 - Set 3: Recharge Procedure & Functions (SQL Server 2025)

USE TelecomFollowupDB;
GO

-- Task 2: usp_Recharge with validation, transaction, history insert, OUTPUT new_balance
CREATE OR ALTER PROCEDURE dbo.usp_Recharge
    @sub_id      INT,
    @plan_id     INT,
    @amount      DECIMAL(10,2),
    @new_balance DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @sub_type VARCHAR(15), @days INT;
        SELECT @sub_type = sub_type FROM subscribers WITH (UPDLOCK, ROWLOCK) WHERE sub_id = @sub_id;
        SELECT @days = validity_days FROM plans WHERE plan_id = @plan_id;

        IF @sub_type IS NULL
            THROW 55001, 'Subscriber not found.', 1;
        IF @sub_type <> 'Prepaid'
            THROW 55002, 'Recharge applies only to Prepaid subscribers.', 1;
        IF @days IS NULL OR @amount <= 0
            THROW 55003, 'Invalid plan or recharge amount.', 1;

        UPDATE subscribers
        SET balance = balance + @amount,
            validity_end_dt = DATEADD(DAY, @days, CAST(GETDATE() AS DATE))
        WHERE sub_id = @sub_id;

        SELECT @new_balance = balance FROM subscribers WHERE sub_id = @sub_id;

        INSERT INTO recharge_history (sub_id, plan_id, amount)
        VALUES (@sub_id, @plan_id, @amount);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

DECLARE @bal DECIMAL(10,2);
EXEC dbo.usp_Recharge @sub_id = 101, @plan_id = 1, @amount = 299.00, @new_balance = @bal OUTPUT;
SELECT @bal AS updated_balance;
GO

-- Task 3a: Scalar function fn_ValidityDaysLeft
CREATE OR ALTER FUNCTION dbo.fn_ValidityDaysLeft (@sub_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @days INT;
    SELECT @days = DATEDIFF(DAY, CAST(GETDATE() AS DATE), validity_end_dt)
    FROM subscribers
    WHERE sub_id = @sub_id;

    RETURN CASE WHEN @days IS NULL OR @days < 0 THEN 0 ELSE @days END;
END;
GO

-- Task 3b: Inline TVF returning a subscriber's last 5 recharges
CREATE OR ALTER FUNCTION dbo.fn_LastFiveRecharges (@sub_id INT)
RETURNS TABLE
AS
RETURN (
    SELECT TOP 5
        r.recharge_id,
        p.plan_name,
        r.amount,
        r.recharged_at
    FROM recharge_history r
    JOIN plans p ON r.plan_id = p.plan_id
    WHERE r.sub_id = @sub_id
    ORDER BY r.recharged_at DESC, r.recharge_id DESC
);
GO

SELECT dbo.fn_ValidityDaysLeft(101) AS days_left;
SELECT * FROM dbo.fn_LastFiveRecharges(101);
GO
