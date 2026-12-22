-- Day 7 - Set 3: Retail Returns and Refunds (SQL Server 2025)

CREATE DATABASE RetailReturnsDB;
GO
USE RetailReturnsDB;
GO

CREATE TABLE stores (
    store_id   INT PRIMARY KEY,
    store_name VARCHAR(80) NOT NULL,
    region     VARCHAR(40) NOT NULL
);

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    total_sold   INT NOT NULL
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL
);

CREATE TABLE employees (
    emp_id     INT PRIMARY KEY,
    emp_name   VARCHAR(100) NOT NULL,
    store_id   INT NOT NULL REFERENCES stores(store_id),
    manager_id INT NULL REFERENCES employees(emp_id)
);

CREATE TABLE returns (
    return_id   INT PRIMARY KEY,
    store_id    INT NOT NULL REFERENCES stores(store_id),
    product_id  INT NOT NULL REFERENCES products(product_id),
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    return_qty  INT NOT NULL,
    return_date DATE NOT NULL
);

CREATE TABLE refunds (
    refund_id     INT PRIMARY KEY,
    return_id     INT NULL REFERENCES returns(return_id), -- NULL demonstrates NOT IN pitfall
    refund_amount DECIMAL(10,2) NOT NULL,
    refund_date   DATE NOT NULL
);

INSERT INTO stores VALUES
(1, 'Chennai Express',  'South'),
(2, 'Bengaluru Flagship','South'),
(3, 'Hyderabad Hub',    'South'),
(4, 'Delhi Central',    'North');

INSERT INTO products VALUES
(101, 'Running Shoes',  50),
(102, 'Cotton Shirt',  100),
(103, 'Smart Watch',    20);

INSERT INTO customers VALUES
(201, 'Arjun Nair'),
(202, 'Meera Joshi'),
(203, 'Vikram Singh');

INSERT INTO employees VALUES
(1, 'Ramesh Iyer',  1, NULL),
(2, 'Kavya Menon',  1, 1),
(3, 'Suresh Rao',   2, 1),
(4, 'Neha Kapoor',  4, NULL);

INSERT INTO returns VALUES
(1001, 1, 101, 201, 8, '2026-10-02'),  -- 8/50 = 16% return rate
(1002, 2, 102, 202, 4, '2026-10-04'),  -- 4/100 = 4%
(1003, 3, 103, 203, 4, '2026-10-05'),  -- 4/20 = 20%
(1004, 1, 101, 202, 2, '2026-10-06');  -- no refund yet

INSERT INTO refunds VALUES
(9001, 1001, 4000.00, '2026-10-03'),
(9002, 1002, 1200.00, '2026-10-05'),
(9003, 1003, 8500.00, '2026-10-06'),
(9004, NULL,  500.00, '2026-10-07'); -- goodwill refund without return_id (NULL)
GO

-- Task 1: Ten Business Questions

-- Q1: Products with return rate above 10%
SELECT p.product_id, p.product_name, SUM(r.return_qty) AS returned_qty, p.total_sold,
       ROUND(SUM(r.return_qty) * 100.0 / p.total_sold, 2) AS return_rate_pct
FROM products p
INNER JOIN returns r ON p.product_id = r.product_id
GROUP BY p.product_id, p.product_name, p.total_sold
HAVING (SUM(r.return_qty) * 100.0 / p.total_sold) > 10;

-- Q2: Customers with returns but no refund
SELECT DISTINCT c.customer_id, c.full_name, r.return_id
FROM customers c
INNER JOIN returns r ON c.customer_id = r.customer_id
LEFT JOIN refunds rf ON r.return_id = rf.return_id
WHERE rf.refund_id IS NULL;

-- Q3: Stores with the highest total refund value
SELECT TOP 1 s.store_id, s.store_name, SUM(rf.refund_amount) AS total_refunds
FROM stores s
INNER JOIN returns r ON s.store_id = r.store_id
INNER JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name
ORDER BY total_refunds DESC;

-- Q4 (SELF JOIN): Employees and their managers
SELECT e.emp_name AS employee, ISNULL(m.emp_name, 'Store Head') AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Q5: Store-wise return counts including stores with 0 returns
SELECT s.store_name, COUNT(r.return_id) AS return_count
FROM stores s
LEFT JOIN returns r ON s.store_id = r.store_id
GROUP BY s.store_name;

-- Q6: Return and refund breakdown per customer
SELECT c.full_name, COUNT(r.return_id) AS returns_filed, ISNULL(SUM(rf.refund_amount), 0) AS total_refunded
FROM customers c
LEFT JOIN returns r ON c.customer_id = r.customer_id
LEFT JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY c.full_name;

-- Q7: Products never returned
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN returns r ON p.product_id = r.product_id
WHERE r.return_id IS NULL;

-- Q8: All refunds with matching return info (FULL OUTER JOIN to catch goodwill refunds)
SELECT rf.refund_id, rf.refund_amount, r.return_id, r.return_date
FROM refunds rf
FULL OUTER JOIN returns r ON rf.return_id = r.return_id;

-- Q9: Region-wise total refunded amount
SELECT s.region, SUM(rf.refund_amount) AS region_refunds
FROM stores s
INNER JOIN returns r ON s.store_id = r.store_id
INNER JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.region;

-- Q10: Employees working at stores that issued refunds above 3000
SELECT DISTINCT e.emp_name, s.store_name
FROM employees e
INNER JOIN stores s ON e.store_id = s.store_id
INNER JOIN returns r ON s.store_id = r.store_id
INNER JOIN refunds rf ON r.return_id = rf.return_id
WHERE rf.refund_amount > 3000;

-- Task 2: IN / NOT IN and the NULL Pitfall Fixed With NOT EXISTS

-- (a) IN works as expected: returns that have refunds
SELECT return_id FROM returns WHERE return_id IN (SELECT return_id FROM refunds);

-- (b) NOT IN PITFALL: returns 0 rows because refunds.return_id contains NULL (row 9004)
SELECT return_id FROM returns WHERE return_id NOT IN (SELECT return_id FROM refunds);

-- (c) Corrected using NOT EXISTS: accurately finds return_id = 1004
SELECT r.return_id
FROM returns r
WHERE NOT EXISTS (
    SELECT 1 FROM refunds rf WHERE rf.return_id = r.return_id
);

-- Task 3: ANY and ALL Comparing Store Refunds Within the Same Region
SELECT s.store_id, s.store_name, s.region, SUM(rf.refund_amount) AS store_refund
FROM stores s
JOIN returns r ON s.store_id = r.store_id
JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name, s.region
HAVING SUM(rf.refund_amount) > ANY (
    SELECT SUM(rf2.refund_amount)
    FROM stores s2
    JOIN returns r2 ON s2.store_id = r2.store_id
    JOIN refunds rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region = s.region AND s2.store_id <> s.store_id
    GROUP BY s2.store_id
);

SELECT s.store_id, s.store_name, s.region, SUM(rf.refund_amount) AS store_refund
FROM stores s
JOIN returns r ON s.store_id = r.store_id
JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name, s.region
HAVING SUM(rf.refund_amount) >= ALL (
    SELECT SUM(rf2.refund_amount)
    FROM stores s2
    JOIN returns r2 ON s2.store_id = r2.store_id
    JOIN refunds rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region = s.region
    GROUP BY s2.store_id
);

-- Task 4: Two Nested Subqueries

-- Nested 1: Stores whose total refund exceeds the average store refund
SELECT store_id, SUM(rf.refund_amount) AS store_total
FROM returns r
JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY store_id
HAVING SUM(rf.refund_amount) > (
    SELECT AVG(store_sum)
    FROM (
        SELECT SUM(rf2.refund_amount) AS store_sum
        FROM returns r2
        JOIN refunds rf2 ON r2.return_id = rf2.return_id
        GROUP BY r2.store_id
    ) avg_tbl
);

-- Nested 2: Customers who returned the product with the highest return quantity
SELECT full_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM returns
    WHERE return_qty = (SELECT MAX(return_qty) FROM returns)
);
GO
