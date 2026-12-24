-- Day 9 - Set 3: Telecom Views (Row-Level Hiding of Postpaid Users, SQL Server 2025)

CREATE DATABASE TelecomFollowupDB;
GO
USE TelecomFollowupDB;
GO

CREATE TABLE plans (
    plan_id       INT PRIMARY KEY,
    plan_name     VARCHAR(60) NOT NULL,
    validity_days INT NOT NULL
);

CREATE TABLE subscribers (
    sub_id          INT PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    sub_type        VARCHAR(15)  NOT NULL CHECK (sub_type IN ('Prepaid', 'Postpaid')),
    balance         DECIMAL(10,2) NOT NULL DEFAULT (0),
    validity_end_dt DATE NOT NULL
);

CREATE TABLE recharge_history (
    recharge_id   INT IDENTITY(1,1) PRIMARY KEY,
    sub_id        INT NOT NULL REFERENCES subscribers(sub_id),
    plan_id       INT NOT NULL REFERENCES plans(plan_id),
    amount        DECIMAL(10,2) NOT NULL,
    recharged_at  DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

INSERT INTO plans VALUES (1, 'Smart 299', 28), (2, 'Super 599', 84);

INSERT INTO subscribers VALUES
(101, 'Aarav Menon', 'Prepaid',   35.00, DATEADD(DAY, 10, CAST(GETDATE() AS DATE))), -- below 50
(102, 'Divya Nair',  'Prepaid',  140.00, DATEADD(DAY, 25, CAST(GETDATE() AS DATE))),
(103, 'Rahul Verma', 'Postpaid',   0.00, DATEADD(DAY, 30, CAST(GETDATE() AS DATE))), -- hidden by view
(104, 'Pooja Hegde', 'Prepaid',   20.00, DATEADD(DAY,  5, CAST(GETDATE() AS DATE))); -- below 50

INSERT INTO recharge_history (sub_id, plan_id, amount) VALUES
(101, 1, 299.00), (102, 2, 599.00), (104, 1, 299.00);
GO

-- 1. vw_prepaid_subscribers (row-level hiding of Postpaid users)
CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers AS
SELECT sub_id, full_name, balance, validity_end_dt
FROM subscribers
WHERE sub_type = 'Prepaid';
GO

-- 2. vw_recharge_summary
CREATE OR ALTER VIEW dbo.vw_recharge_summary AS
SELECT
    s.sub_id,
    s.full_name,
    COUNT(r.recharge_id) AS total_recharges,
    ISNULL(SUM(r.amount), 0) AS total_spent
FROM dbo.vw_prepaid_subscribers s
LEFT JOIN recharge_history r ON s.sub_id = r.sub_id
GROUP BY s.sub_id, s.full_name;
GO

SELECT * FROM dbo.vw_prepaid_subscribers;
SELECT * FROM dbo.vw_recharge_summary;
GO
