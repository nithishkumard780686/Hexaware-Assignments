-- Day 9 - Set 2: Lapsed Policy Cursor vs Set-Based Rewrite (SQL Server 2025)

USE InsuranceRenewalDB;
GO

CREATE TABLE lapse_audit (
    log_id    INT IDENTITY(1,1) PRIMARY KEY,
    policy_id INT NOT NULL REFERENCES policies(policy_id),
    note      VARCHAR(150) NOT NULL,
    logged_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Task 4a: Cursor looping over policies with lapsed premium (> 30 days overdue)
DECLARE @pid INT;
DECLARE cur_lapsed CURSOR LOCAL FAST_FORWARD FOR
    SELECT policy_id
    FROM policies
    WHERE status = 'Active' AND grace_days_overdue > 30;

OPEN cur_lapsed;
FETCH NEXT FROM cur_lapsed INTO @pid;

WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE policies SET status = 'Lapsed' WHERE policy_id = @pid;
    INSERT INTO lapse_audit (policy_id, note)
    VALUES (@pid, 'Marked Lapsed via cursor');
    FETCH NEXT FROM cur_lapsed INTO @pid;
END

CLOSE cur_lapsed;
DEALLOCATE cur_lapsed;
GO

-- Task 4b: Set-based rewrite (single UPDATE with OUTPUT into lapse_audit)
UPDATE policies
SET status = 'Lapsed'
OUTPUT inserted.policy_id, 'Marked Lapsed via set-based UPDATE'
INTO lapse_audit (policy_id, note)
WHERE status = 'Active' AND grace_days_overdue > 30;

SELECT * FROM lapse_audit;
GO
