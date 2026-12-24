-- Day 9 - Set 1: Views (SQL Server 2025)

CREATE DATABASE RetailFulfilmentDB;
GO
USE RetailFulfilmentDB;
GO

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL,
    cost_price   DECIMAL(10,2) NOT NULL, -- sensitive: hidden in vw_order_summary
    supplier     VARCHAR(100) NOT NULL,  -- sensitive: hidden in vw_order_summary
    stock_qty    INT NOT NULL CHECK (stock_qty >= 0),
    reorder_lvl  INT NOT NULL DEFAULT (15)
);

CREATE TABLE orders (
    order_id    INT IDENTITY(1001,1) PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date  DATE NOT NULL DEFAULT (CAST(GETDATE() AS DATE)),
    status      VARCHAR(20) NOT NULL DEFAULT ('Pending')
);

CREATE TABLE order_lines (
    line_id    INT IDENTITY(1,1) PRIMARY KEY,
    order_id   INT NOT NULL REFERENCES orders(order_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    qty        INT NOT NULL CHECK (qty > 0),
    unit_price DECIMAL(10,2) NOT NULL
);

INSERT INTO products VALUES
(1, 'USB-C Hub',       1500.00,  900.00, 'Apex Tech',   40, 15),
(2, 'Mechanical Keyb', 3500.00, 2100.00, 'KeyWorks',     8, 15), -- low stock
(3, 'Desk Lamp',       1200.00,  700.00, 'BrightHome',  10, 15); -- low stock
GO

-- 1. vw_order_summary (hides cost_price and supplier columns)
CREATE OR ALTER VIEW dbo.vw_order_summary AS
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.status,
    p.product_name,
    ol.qty,
    ol.unit_price,
    (ol.qty * ol.unit_price) AS line_total
FROM orders o
JOIN order_lines ol ON o.order_id = ol.order_id
JOIN products p ON ol.product_id = p.product_id;
GO

-- 2. vw_low_stock
CREATE OR ALTER VIEW dbo.vw_low_stock AS
SELECT product_id, product_name, stock_qty, reorder_lvl
FROM products
WHERE stock_qty < reorder_lvl;
GO

-- 3. Updatable view with WITH CHECK OPTION
CREATE OR ALTER VIEW dbo.vw_pending_orders_updatable AS
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE status = 'Pending'
WITH CHECK OPTION;
GO

-- Valid update through view (remains Pending) succeeds; changing status to 'Cancelled' fails WITH CHECK OPTION
INSERT INTO orders (customer_id, order_date, status) VALUES (101, '2026-10-10', 'Pending');
UPDATE dbo.vw_pending_orders_updatable SET customer_id = 102 WHERE order_id = 1001;

BEGIN TRY
    UPDATE dbo.vw_pending_orders_updatable SET status = 'Cancelled' WHERE order_id = 1001;
END TRY
BEGIN CATCH
    PRINT 'WITH CHECK OPTION blocked invalid update: ' + ERROR_MESSAGE();
END CATCH;
GO
