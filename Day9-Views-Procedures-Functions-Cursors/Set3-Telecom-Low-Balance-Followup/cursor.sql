-- Day 9 - Set 3: Low-Balance Notification Cursor vs Set-Based Timing (SQL Server 2025)

USE TelecomFollowupDB;
GO

CREATE TABLE notifications (
    notif_id   INT IDENTITY(1,1) PRIMARY KEY,
    sub_id     INT NOT NULL REFERENCES subscribers(sub_id),
    message    VARCHAR(200) NOT NULL,
    created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Task 4a: Cursor-based notification insert (with timing)
DECLARE @t1 DATETIME2 = SYSDATETIME();
DECLARE @sid INT, @bal DECIMAL(10,2);

DECLARE cur_low_bal CURSOR LOCAL FAST_FORWARD FOR
    SELECT sub_id, balance
    FROM subscribers
    WHERE sub_type = 'Prepaid' AND balance < 50.00;

OPEN cur_low_bal;
FETCH NEXT FROM cur_low_bal INTO @sid, @bal;

WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT INTO notifications (sub_id, message)
    VALUES (@sid, CONCAT('Cursor Alert: Balance is low (', @bal, ')'));
    FETCH NEXT FROM cur_low_bal INTO @sid, @bal;
END

CLOSE cur_low_bal;
DEALLOCATE cur_low_bal;

DECLARE @cursor_us INT = DATEDIFF(MICROSECOND, @t1, SYSDATETIME());

-- Task 4b: Set-based INSERT...SELECT (with timing)
DECLARE @t2 DATETIME2 = SYSDATETIME();

INSERT INTO notifications (sub_id, message)
SELECT sub_id, CONCAT('Set-Based Alert: Balance is low (', balance, ')')
FROM subscribers
WHERE sub_type = 'Prepaid' AND balance < 50.00;

DECLARE @set_us INT = DATEDIFF(MICROSECOND, @t2, SYSDATETIME());

SELECT @cursor_us AS cursor_microseconds, @set_us AS set_based_microseconds;
SELECT * FROM notifications;
GO
