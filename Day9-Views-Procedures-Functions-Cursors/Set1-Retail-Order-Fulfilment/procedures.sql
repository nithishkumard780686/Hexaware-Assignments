-- Day 9 - Set 1: Stored Procedure & Functions (SQL Server 2025)

USE RetailFulfilmentDB;
GO

-- Task 2: usp_PlaceOrder with OUTPUT parameter and TRY...CATCH transaction
CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrder
    @customer_id  INT,
    @product_id   INT,
    @qty          INT,
    @new_order_id INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @avail INT, @price DECIMAL(10,2);
        SELECT @avail = stock_qty, @price = selling_price
        FROM products WITH (UPDLOCK, ROWLOCK)
        WHERE product_id = @product_id;

        IF @avail IS NULL
            THROW 53001, 'Product not found.', 1;
        IF @qty <= 0 OR @avail < @qty
            THROW 53002, 'Insufficient stock for order.', 1;

        INSERT INTO orders (customer_id, status) VALUES (@customer_id, 'Pending');
        SET @new_order_id = SCOPE_IDENTITY();

        INSERT INTO order_lines (order_id, product_id, qty, unit_price)
        VALUES (@new_order_id, @product_id, @qty, @price);

        UPDATE products
        SET stock_qty = stock_qty - @qty
        WHERE product_id = @product_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Execute usp_PlaceOrder
DECLARE @created_order INT;
EXEC dbo.usp_PlaceOrder @customer_id = 101, @product_id = 1, @qty = 3, @new_order_id = @created_order OUTPUT;
SELECT @created_order AS placed_order_id;
GO

-- Task 3a: Scalar function fn_OrderTotalWithTax (18% GST)
CREATE OR ALTER FUNCTION dbo.fn_OrderTotalWithTax (@order_id INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @subtotal DECIMAL(12,2);
    SELECT @subtotal = ISNULL(SUM(qty * unit_price), 0)
    FROM order_lines
    WHERE order_id = @order_id;

    RETURN ROUND(@subtotal * 1.18, 2);
END;
GO

-- Task 3b: Inline Table-Valued Function for a customer's orders
CREATE OR ALTER FUNCTION dbo.fn_CustomerOrders (@customer_id INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        o.order_id,
        o.order_date,
        o.status,
        dbo.fn_OrderTotalWithTax(o.order_id) AS total_with_tax
    FROM orders o
    WHERE o.customer_id = @customer_id
);
GO

SELECT * FROM dbo.fn_CustomerOrders(101);
GO
