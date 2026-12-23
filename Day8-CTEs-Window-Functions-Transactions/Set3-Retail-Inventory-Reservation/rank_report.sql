-- Day 8 - Set 3: Correlated Subquery, CTE Ranking & Month-on-Month LEAD/LAG (SQL Server 2025)

USE RetailReservationDB;
GO

CREATE TABLE monthly_product_sales (
    product_id  INT NOT NULL REFERENCES products(product_id),
    sales_month DATE NOT NULL,
    sales_amt   DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (product_id, sales_month)
);

INSERT INTO monthly_product_sales VALUES
(101, '2026-08-01', 15000.00), (101, '2026-09-01', 21000.00), (101, '2026-10-01', 19500.00),
(102, '2026-08-01', 28000.00), (102, '2026-09-01', 31500.00),
(103, '2026-09-01',  9000.00),
(104, '2026-09-01', 44000.00),
(105, '2026-09-01', 18000.00),
(106, '2026-09-01',  4800.00),
(107, '2026-09-01', 25500.00),
(108, '2026-09-01', 12600.00);
GO

-- Task 2 (Correlated Subquery): Products whose stock is below their category average
SELECT p1.product_id, p1.product_name, p1.category, p1.stock_qty
FROM products p1
WHERE p1.stock_qty < (
    SELECT AVG(CAST(p2.stock_qty AS FLOAT))
    FROM products p2
    WHERE p2.category = p1.category
)
ORDER BY p1.category, p1.stock_qty;

-- Task 3 (CTE + ROW_NUMBER + PARTITION BY): Top 3 products by total sales per category
WITH CategorySalesRank AS (
    SELECT
        p.category,
        p.product_id,
        p.product_name,
        SUM(ms.sales_amt) AS total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY p.category
            ORDER BY SUM(ms.sales_amt) DESC
        ) AS sales_rank
    FROM products p
    JOIN monthly_product_sales ms ON p.product_id = ms.product_id
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT category, sales_rank, product_id, product_name, total_sales
FROM CategorySalesRank
WHERE sales_rank <= 3
ORDER BY category, sales_rank;

-- Task 4 (LAG / LEAD): Month-on-month change in sales per product
SELECT
    p.product_name,
    FORMAT(ms.sales_month, 'yyyy-MM') AS month_label,
    ms.sales_amt AS current_sales,
    LAG(ms.sales_amt)  OVER (PARTITION BY ms.product_id ORDER BY ms.sales_month) AS prev_month_sales,
    ms.sales_amt - LAG(ms.sales_amt) OVER (PARTITION BY ms.product_id ORDER BY ms.sales_month) AS mom_change,
    LEAD(ms.sales_amt) OVER (PARTITION BY ms.product_id ORDER BY ms.sales_month) AS next_month_sales
FROM monthly_product_sales ms
JOIN products p ON ms.product_id = p.product_id
ORDER BY p.product_name, ms.sales_month;
GO
