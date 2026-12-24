-- Day 9 - Set 2: Renewal Procedure & Discount Functions (SQL Server 2025)

USE InsuranceRenewalDB;
GO

CREATE TABLE renewal_audit (
    audit_id     INT IDENTITY(1,1) PRIMARY KEY,
    policy_id    INT NOT NULL REFERENCES policies(policy_id),
    old_premium  DECIMAL(12,2) NOT NULL,
    new_premium  DECIMAL(12,2) NOT NULL,
    renewed_at   DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Task 3a: Scalar function fn_PremiumWithNoClaimDiscount (10% discount if no claims)
CREATE OR ALTER FUNCTION dbo.fn_PremiumWithNoClaimDiscount (@policy_id INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @base DECIMAL(12,2), @has_claim BIT = 0;
    SELECT @base = base_premium FROM policies WHERE policy_id = @policy_id;

    IF EXISTS (SELECT 1 FROM claims WHERE policy_id = @policy_id)
        SET @has_claim = 1;

    RETURN CASE
        WHEN @base IS NULL THEN 0
        WHEN @has_claim = 0 THEN ROUND(@base * 0.90, 2)
        ELSE @base
    END;
END;
GO

-- Task 3b: Inline Table-Valued Function returning renewal quotes for an agent
CREATE OR ALTER FUNCTION dbo.fn_AgentRenewalQuotes (@agent_id INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        p.policy_id,
        p.policy_no,
        c.full_name AS customer_name,
        p.base_premium,
        dbo.fn_PremiumWithNoClaimDiscount(p.policy_id) AS renewal_quote
    FROM policies p
    JOIN customers c ON p.customer_id = c.customer_id
    WHERE p.agent_id = @agent_id
      AND p.status = 'Active'
);
GO

-- Task 2: usp_RenewPolicy (active check, no pending claim, recalculation, audit row)
CREATE OR ALTER PROCEDURE dbo.usp_RenewPolicy
    @policy_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @status VARCHAR(20), @old_prem DECIMAL(12,2), @new_prem DECIMAL(12,2);

        SELECT @status = status, @old_prem = base_premium
        FROM policies WITH (UPDLOCK, ROWLOCK)
        WHERE policy_id = @policy_id;

        IF @status IS NULL
            THROW 54001, 'Policy not found.', 1;
        IF @status <> 'Active'
            THROW 54002, 'Only Active policies can be renewed.', 1;
        IF EXISTS (SELECT 1 FROM claims WHERE policy_id = @policy_id AND status = 'Pending')
            THROW 54003, 'Cannot renew policy with a Pending claim.', 1;

        SET @new_prem = dbo.fn_PremiumWithNoClaimDiscount(@policy_id);

        UPDATE policies
        SET base_premium = @new_prem,
            due_date     = DATEADD(YEAR, 1, due_date)
        WHERE policy_id = @policy_id;

        INSERT INTO renewal_audit (policy_id, old_premium, new_premium)
        VALUES (@policy_id, @old_prem, @new_prem);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

SELECT * FROM dbo.fn_AgentRenewalQuotes(10);
EXEC dbo.usp_RenewPolicy @policy_id = 101;
SELECT * FROM renewal_audit;
GO
