-- Day 9 - Set 2: Insurance Policy Views (SQL Server 2025)

CREATE DATABASE InsuranceRenewalDB;
GO
USE InsuranceRenewalDB;
GO

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(100) NOT NULL,
    pan_number  VARCHAR(15)  NOT NULL, -- sensitive: excluded from vw_policy_due
    phone       VARCHAR(20)  NOT NULL  -- sensitive: excluded from vw_policy_due
);

CREATE TABLE policies (
    policy_id    INT PRIMARY KEY,
    policy_no    VARCHAR(20) NOT NULL UNIQUE,
    customer_id  INT NOT NULL REFERENCES customers(customer_id),
    agent_id     INT NOT NULL,
    base_premium DECIMAL(12,2) NOT NULL,
    due_date     DATE NOT NULL,
    status       VARCHAR(20) NOT NULL CHECK (status IN ('Active', 'Lapsed', 'Cancelled')),
    grace_days_overdue INT NOT NULL DEFAULT (0)
);

CREATE TABLE claims (
    claim_id   INT PRIMARY KEY,
    policy_id  INT NOT NULL REFERENCES policies(policy_id),
    status     VARCHAR(20) NOT NULL CHECK (status IN ('Pending', 'Settled', 'Rejected'))
);

INSERT INTO customers VALUES
(1, 'Rajesh Kumar', 'rajesh@example.com', 'ABCDE1234F', '9876543210'),
(2, 'Sneha Patel',  'sneha@example.com',  'FGHIJ5678K', '9876543211');

INSERT INTO policies VALUES
(101, 'POL-101', 1, 10, 20000.00, DATEADD(DAY, 15, CAST(GETDATE() AS DATE)), 'Active', 0),
(102, 'POL-102', 2, 10, 15000.00, DATEADD(DAY, 25, CAST(GETDATE() AS DATE)), 'Active', 0),
(103, 'POL-103', 1, 11, 12000.00, DATEADD(DAY, -40, CAST(GETDATE() AS DATE)), 'Active', 40); -- lapsed premium

INSERT INTO claims VALUES
(501, 102, 'Pending'); -- policy 102 has a pending claim
GO

-- Task 1: vw_policy_due (policies due in next 30 days, without sensitive pan_number/phone)
CREATE OR ALTER VIEW dbo.vw_policy_due AS
SELECT
    p.policy_id,
    p.policy_no,
    p.due_date,
    p.base_premium,
    p.status,
    c.customer_id,
    c.full_name,
    c.email
FROM policies p
JOIN customers c ON p.customer_id = c.customer_id
WHERE p.status = 'Active'
  AND p.due_date BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 30, CAST(GETDATE() AS DATE));
GO

SELECT * FROM dbo.vw_policy_due;
GO
