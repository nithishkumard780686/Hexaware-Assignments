-- Day 9 - Set 1: Cursor Procedure vs Set-Based Rewrite (SQL Server 2025)

USE RetailFulfilmentDB;
GO

CREATE TABLE order_followups (
    followup_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id    INT NOT NULL REFERENCES orders(order_id),
    note        VARCHAR(200) NOT NULL,
    created_at  DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

-- Seed an older pending order (> 3 days old vs '2026-10-14')
INSERT INTO orders (customer_id, order_date, status) VALUES (105, '2026-10-08', 'Pending');
GO

-- Task 4a: Cursor-based procedure for pending orders > 3 days old
CREATE OR ALTER PROCEDURE dbo.usp_CreatePendingFollowups_Cursor
    @as_of_date DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @oid INT;

    DECLARE cur_pending CURSOR LOCAL FAST_FORWARD FOR
        SELECT order_id
        FROM orders
        WHERE status = 'Pending'
          AND DATEDIFF(DAY, order_date, @as_of_date) > 3;

    OPEN cur_pending;
    FETCH NEXT FROM cur_pending INTO @oid;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO order_followups (order_id, note)
        VALUES (@oid, 'Cursor follow-up: pending > 3 days');
        FETCH NEXT FROM cur_pending INTO @oid;
    END

    CLOSE cur_pending;
    DEALLOCATE cur_pending;
END;
GO

EXEC dbo.usp_CreatePendingFollowups_Cursor @as_of_date = '2026-10-14';

-- Task 4b: Set-based rewrite (single INSERT...SELECT)
INSERT INTO order_followups (order_id, note)
SELECT order_id, 'Set-based follow-up: pending > 3 days'
FROM orders
WHERE status = 'Pending'
  AND DATEDIFF(DAY, order_date, '2026-10-14') > 3;

SELECT * FROM order_followups;
GO
