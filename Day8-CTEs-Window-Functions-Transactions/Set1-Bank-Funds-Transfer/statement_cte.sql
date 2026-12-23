-- Day 8 - Set 1: Monthly Statement Report Using CTE, ROW_NUMBER, and LAG (SQL Server 2025)

USE BankTransferDB;
GO

CREATE TABLE account_statement (
    tx_id          INT PRIMARY KEY,
    account_id     INT NOT NULL,
    tx_date        DATE NOT NULL,
    tx_amount      DECIMAL(12,2) NOT NULL, -- positive = credit, negative = debit
    closing_bal    DECIMAL(12,2) NOT NULL
);

INSERT INTO account_statement VALUES
(1, 101, '2026-10-01',  10000.00, 50000.00),
(2, 101, '2026-10-05',  -5000.00, 45000.00),
(3, 101, '2026-10-10',  -2000.00, 43000.00),
(4, 102, '2026-10-02',   5000.00, 25000.00),
(5, 102, '2026-10-10',   2000.00, 27000.00);
GO

WITH MonthlyStatementCTE AS (
    SELECT
        account_id,
        tx_id,
        tx_date,
        tx_amount,
        closing_bal,
        ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY tx_date, tx_id) AS line_no,
        LAG(closing_bal, 1, closing_bal - tx_amount) OVER (
            PARTITION BY account_id ORDER BY tx_date, tx_id
        ) AS previous_balance
    FROM account_statement
    WHERE tx_date BETWEEN '2026-10-01' AND '2026-10-31'
)
SELECT
    account_id,
    line_no,
    tx_id,
    tx_date,
    previous_balance,
    tx_amount,
    closing_bal AS new_balance
FROM MonthlyStatementCTE
ORDER BY account_id, line_no;
GO
