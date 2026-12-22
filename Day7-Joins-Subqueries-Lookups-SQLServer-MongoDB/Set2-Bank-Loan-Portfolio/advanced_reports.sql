-- Day 7 - Set 2: Bank Loan Portfolio (SQL Server 2025)

CREATE DATABASE BankLoanPortfolioDB;
GO
USE BankLoanPortfolioDB;
GO

CREATE TABLE branches (
    branch_id   INT PRIMARY KEY,
    branch_name VARCHAR(80) NOT NULL,
    city        VARCHAR(60) NOT NULL
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    city        VARCHAR(60)  NOT NULL
);

CREATE TABLE loans (
    loan_id             INT PRIMARY KEY,
    customer_id         INT NOT NULL REFERENCES customers(customer_id),
    branch_id           INT NOT NULL REFERENCES branches(branch_id),
    guarantor_id        INT NULL REFERENCES customers(customer_id),
    loan_amount         DECIMAL(12,2) NOT NULL,
    overdue_instalments INT NOT NULL DEFAULT (0),
    loan_status         VARCHAR(20) NOT NULL
);

CREATE TABLE repayments (
    repayment_id INT PRIMARY KEY,
    loan_id      INT NOT NULL REFERENCES loans(loan_id),
    paid_amount  DECIMAL(12,2) NOT NULL,
    paid_date    DATE NOT NULL
);

INSERT INTO branches VALUES
(1, 'Chennai Main',   'Chennai'),
(2, 'Bengaluru East', 'Bengaluru'),
(3, 'Hyderabad West', 'Hyderabad'),
(4, 'Kochi Central',  'Kochi'); -- no loans

INSERT INTO customers VALUES
(101, 'Arjun Nair',   'Chennai'),
(102, 'Meera Joshi',  'Bengaluru'),
(103, 'Vikram Singh', 'Hyderabad'),
(104, 'Ananya Rao',   'Chennai'); -- guarantor only, no loan

INSERT INTO loans VALUES
(501, 101, 1, 102, 800000.00, 4, 'Active'), -- Meera (102) is guarantor AND borrower
(502, 101, 2, 104, 500000.00, 0, 'Active'), -- Arjun has loans in 2 branches
(503, 102, 2, 101, 300000.00, 1, 'Active'),
(504, 103, 3, 104, 950000.00, 5, 'Active'),
(505, 103, 3, NULL,200000.00, 0, 'Closed');

INSERT INTO repayments VALUES
(1, 501, 25000.00, '2026-06-10'), -- > 60 days old vs '2026-10-14'
(2, 502, 20000.00, '2026-09-25'), -- within 60 days
(3, 503, 15000.00, '2026-10-01'), -- within 60 days
(4, 504, 30000.00, '2026-05-01'); -- > 60 days old
GO

-- Task 1: Ten Business Questions

-- Q1: Loans overdue by more than 3 instalments with customer & branch
SELECT l.loan_id, c.full_name, b.branch_name, l.overdue_instalments, l.loan_amount
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN branches b ON l.branch_id = b.branch_id
WHERE l.overdue_instalments > 3;

-- Q2: Customers with loans in more than one branch
SELECT c.customer_id, c.full_name, COUNT(DISTINCT l.branch_id) AS branch_count
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

-- Q3 (Self/Cross-Reference Join): Guarantors who are also borrowers
SELECT DISTINCT g.customer_id AS guarantor_id, g.full_name AS guarantor_name
FROM loans l_guar
INNER JOIN customers g ON l_guar.guarantor_id = g.customer_id
INNER JOIN loans l_borr ON g.customer_id = l_borr.customer_id;

-- Q4 (LEFT JOIN): Branches with no loans
SELECT b.branch_id, b.branch_name, b.city
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;

-- Q5 (LEFT JOIN): Total repaid per loan (including loans with 0 repayments)
SELECT l.loan_id, l.loan_amount, ISNULL(SUM(r.paid_amount), 0) AS total_repaid
FROM loans l
LEFT JOIN repayments r ON l.loan_id = r.loan_id
GROUP BY l.loan_id, l.loan_amount;

-- Q6 (INNER JOIN): Branch-wise total exposure and active loan count
SELECT b.branch_name, COUNT(l.loan_id) AS active_loans, SUM(l.loan_amount) AS total_exposure
FROM branches b
INNER JOIN loans l ON b.branch_id = l.branch_id
WHERE l.loan_status = 'Active'
GROUP BY b.branch_name;

-- Q7 (LEFT JOIN): Customers with no loans (guarantor-only or prospect)
SELECT c.customer_id, c.full_name
FROM customers c
LEFT JOIN loans l ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL;

-- Q8 (INNER JOIN): Loans with guarantor names
SELECT l.loan_id, bor.full_name AS borrower, ISNULL(gua.full_name, 'No Guarantor') AS guarantor
FROM loans l
INNER JOIN customers bor ON l.customer_id = bor.customer_id
LEFT JOIN customers gua ON l.guarantor_id = gua.customer_id;

-- Q9 (INNER JOIN): Last repayment date per customer
SELECT c.customer_id, c.full_name, MAX(r.paid_date) AS last_repayment_date
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
INNER JOIN repayments r ON l.loan_id = r.loan_id
GROUP BY c.customer_id, c.full_name;

-- Q10 (FULL OUTER JOIN): Audit branches and active loans
SELECT b.branch_name, l.loan_id, l.loan_status
FROM branches b
FULL OUTER JOIN loans l ON b.branch_id = l.branch_id;

-- Task 2: Correlated vs Uncorrelated Subqueries (Customer Exposure > Branch Average)

-- 2a (Correlated): Customer exposure in that branch > that branch's average loan
SELECT l.customer_id, l.branch_id, SUM(l.loan_amount) AS customer_branch_exposure
FROM loans l
GROUP BY l.customer_id, l.branch_id
HAVING SUM(l.loan_amount) > (
    SELECT AVG(l2.loan_amount)
    FROM loans l2
    WHERE l2.branch_id = l.branch_id
);

-- 2b (Uncorrelated): Customers whose total loan exposure > overall bank average loan
SELECT l.customer_id, SUM(l.loan_amount) AS total_exposure
FROM loans l
GROUP BY l.customer_id
HAVING SUM(l.loan_amount) > (
    SELECT AVG(loan_amount) FROM loans
);

-- Task 3: EXISTS and NOT EXISTS (Loan Exists, No Repayment in Last 60 Days vs '2026-10-14')
SELECT c.customer_id, c.full_name
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM loans l WHERE l.customer_id = c.customer_id AND l.loan_status = 'Active'
)
AND NOT EXISTS (
    SELECT 1
    FROM loans l
    JOIN repayments r ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
      AND r.paid_date >= DATEADD(DAY, -60, '2026-10-14')
);

-- Task 4: Nested Subquery (Branches Whose Highest Loan > Bank-Wide Avg of Branch Maximums)
SELECT branch_id, MAX(loan_amount) AS max_branch_loan
FROM loans
GROUP BY branch_id
HAVING MAX(loan_amount) > (
    SELECT AVG(branch_max)
    FROM (
        SELECT MAX(loan_amount) AS branch_max
        FROM loans
        GROUP BY branch_id
    ) t
);
GO
