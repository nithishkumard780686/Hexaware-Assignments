-- Day 8 - Set 3: Retail Inventory Reservation Transaction (SQL Server 2025)

CREATE DATABASE RetailReservationDB;
GO
USE RetailReservationDB;
GO

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category     VARCHAR(60)  NOT NULL,
    stock_qty    INT          NOT NULL CHECK (stock_qty >= 0),
    unit_price   DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id   INT IDENTITY(1,1) PRIMARY KEY,
    customer   VARCHAR(100) NOT NULL,
    status     VARCHAR(20)  NOT NULL,
    created_at DATETIME2    NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE order_lines (
    line_id    INT IDENTITY(1,1) PRIMARY KEY,
    order_id   INT NOT NULL REFERENCES orders(order_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    qty        INT NOT NULL CHECK (qty > 0)
);

INSERT INTO products VALUES
(101, 'USB-C Hub',       'Electronics', 40, 1500.00),
(102, 'Mechanical Keyb', 'Electronics', 10, 3500.00),
(103, 'Wireless Mouse',  'Electronics',  5,  900.00),
(104, '4K Monitor',      'Electronics', 25, 22000.00),
(105, 'Desk Lamp',       'Home',        30, 1200.00),
(106, 'Coffee Mug',      'Home',         8,  400.00),
(107, 'Office Chair',    'Home',        18, 8500.00),
(108, 'Bookshelf',       'Home',        12, 4200.00);
GO

CREATE OR ALTER PROCEDURE dbo.usp_place_order_with_reservation
    @customer   VARCHAR(100),
    @product_id INT,
    @qty        INT,
    @payment_ok BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @avail INT;
        SELECT @avail = stock_qty
        FROM products WITH (UPDLOCK, ROWLOCK)
        WHERE product_id = @product_id;

        IF @avail IS NULL
            THROW 52001, 'Product not found.', 1;
        IF @avail < @qty
            THROW 52002, 'Insufficient stock to reserve order.', 1;

        UPDATE products
        SET stock_qty = stock_qty - @qty
        WHERE product_id = @product_id;

        INSERT INTO orders (customer, status) VALUES (@customer, 'Reserved');
        DECLARE @new_order_id INT = SCOPE_IDENTITY();

        INSERT INTO order_lines (order_id, product_id, qty)
        VALUES (@new_order_id, @product_id, @qty);

        IF @payment_ok = 0
            THROW 52003, 'Payment failed - releasing reserved stock.', 1;

        UPDATE orders SET status = 'Confirmed' WHERE order_id = @new_order_id;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- 1. Successful reservation (101 stock drops from 40 -> 35)
EXEC dbo.usp_place_order_with_reservation @customer = 'Arjun Nair', @product_id = 101, @qty = 5, @payment_ok = 1;
SELECT 'After Successful Order' AS step, product_id, stock_qty FROM products WHERE product_id = 101;

-- 2. Insufficient stock -> ROLLBACK leaves stock_qty (5) and orders unchanged
BEGIN TRY
    EXEC dbo.usp_place_order_with_reservation @customer = 'Meera Joshi', @product_id = 103, @qty = 12, @payment_ok = 1;
END TRY
BEGIN CATCH
    PRINT 'Rollback Proof (Insufficient Stock): ' + ERROR_MESSAGE();
END CATCH;
SELECT 'After Insufficient Stock Rollback' AS step, product_id, stock_qty FROM products WHERE product_id = 103;
SELECT * FROM orders;
GO
