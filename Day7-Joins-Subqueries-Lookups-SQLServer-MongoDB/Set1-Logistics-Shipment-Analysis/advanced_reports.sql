-- Day 7 - Set 1: Logistics Shipment Analysis (SQL Server 2025)

CREATE DATABASE LogisticsJoinsDB;
GO
USE LogisticsJoinsDB;
GO

CREATE TABLE hubs (
    hub_id   INT PRIMARY KEY,
    hub_code VARCHAR(10) NOT NULL UNIQUE,
    city     VARCHAR(60) NOT NULL
);

CREATE TABLE carriers (
    carrier_id   INT PRIMARY KEY,
    carrier_name VARCHAR(80) NOT NULL
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    city        VARCHAR(60)  NOT NULL
);

CREATE TABLE employees (
    emp_id        INT PRIMARY KEY,
    emp_name      VARCHAR(100) NOT NULL,
    hub_id        INT NOT NULL REFERENCES hubs(hub_id),
    supervisor_id INT NULL REFERENCES employees(emp_id)
);

CREATE TABLE shipments (
    shipment_id   INT PRIMARY KEY,
    customer_id   INT NOT NULL REFERENCES customers(customer_id),
    carrier_id    INT NULL REFERENCES carriers(carrier_id),
    origin_hub_id INT NOT NULL REFERENCES hubs(hub_id),
    dest_hub_id   INT NOT NULL REFERENCES hubs(hub_id),
    shipping_cost DECIMAL(10,2) NOT NULL,
    delay_days    INT NOT NULL DEFAULT (0),
    ship_date     DATE NOT NULL
);

CREATE TABLE delivery_events (
    event_id    INT PRIMARY KEY,
    shipment_id INT NOT NULL REFERENCES shipments(shipment_id),
    event_type  VARCHAR(40) NOT NULL,
    event_time  DATETIME2 NOT NULL
);

INSERT INTO hubs VALUES
(1, 'MAA', 'Chennai'), (2, 'BLR', 'Bengaluru'), (3, 'HYD', 'Hyderabad'), (4, 'DEL', 'Delhi');

INSERT INTO carriers VALUES
(10, 'SwiftFreight'), (11, 'BlueDartX'), (12, 'MetroCargo');

INSERT INTO customers VALUES
(101, 'Arjun Nair', 'Chennai'), (102, 'Meera Joshi', 'Bengaluru'), (103, 'Vikram Singh', 'Delhi');

INSERT INTO employees VALUES
(1, 'Ramesh Iyer', 1, NULL),
(2, 'Kavya Menon', 1, 1),
(3, 'Suresh Rao',  2, 1),
(4, 'Neha Kapoor', 3, 2);

INSERT INTO shipments VALUES
(1001, 101, 10, 1, 2, 1200.00, 3, '2026-10-01'),
(1002, 101, 11, 2, 3,  950.00, 0, '2026-10-02'),
(1003, 101, 10, 3, 4, 1500.00, 4, '2026-10-03'),
(1004, 101, 11, 1, 1,  700.00, 1, '2026-10-04'),
(1005, 102, 10, 1, 3, 1800.00, 5, '2026-10-05'),
(1006, 102, 12, 2, 4, 1100.00, 0, '2026-10-06'),
(1007, 103, NULL, 3, 2, 600.00, 1, '2026-10-07'); -- unassigned carrier, hub 4 has no outbound

INSERT INTO delivery_events VALUES
(1, 1001, 'PickedUp', '2026-10-01 09:00'),
(2, 1001, 'Delayed',  '2026-10-03 18:00'),
(3, 1002, 'Delivered','2026-10-02 17:00');
GO

-- Task 1: Ten Business Questions Using INNER, LEFT, FULL, and SELF Joins

-- Q1 (INNER JOIN): Shipments delayed by more than 2 days with carrier names
SELECT s.shipment_id, c.carrier_name, s.delay_days, s.shipping_cost
FROM shipments s
INNER JOIN carriers c ON s.carrier_id = c.carrier_id
WHERE s.delay_days > 2;

-- Q2 (LEFT JOIN): Hubs with no outbound shipments
SELECT h.hub_id, h.hub_code, h.city
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;

-- Q3 (SELF JOIN): Employees with their supervisors
SELECT e.emp_id, e.emp_name AS employee, ISNULL(sup.emp_name, 'Top Manager') AS supervisor
FROM employees e
LEFT JOIN employees sup ON e.supervisor_id = sup.emp_id;

-- Q4 (INNER JOIN): Total shipping spend per customer
SELECT cu.customer_id, cu.full_name, SUM(s.shipping_cost) AS total_spend
FROM customers cu
INNER JOIN shipments s ON cu.customer_id = s.customer_id
GROUP BY cu.customer_id, cu.full_name;

-- Q5 (LEFT JOIN): All shipments with delivery events (including shipments with no events yet)
SELECT s.shipment_id, de.event_type, de.event_time
FROM shipments s
LEFT JOIN delivery_events de ON s.shipment_id = de.shipment_id;

-- Q6 (FULL OUTER JOIN): Match shipments and carriers to find unassigned shipments and unused carriers
SELECT s.shipment_id, c.carrier_name
FROM shipments s
FULL OUTER JOIN carriers c ON s.carrier_id = c.carrier_id
WHERE s.shipment_id IS NULL OR c.carrier_id IS NULL;

-- Q7 (INNER JOIN): Route summary showing origin and destination hub codes
SELECT s.shipment_id, h1.hub_code AS origin_hub, h2.hub_code AS dest_hub, s.shipping_cost
FROM shipments s
INNER JOIN hubs h1 ON s.origin_hub_id = h1.hub_id
INNER JOIN hubs h2 ON s.dest_hub_id = h2.hub_id;

-- Q8 (LEFT JOIN): Carriers with average delay and total shipments handled
SELECT c.carrier_name, COUNT(s.shipment_id) AS shipment_count, ISNULL(AVG(CAST(s.delay_days AS FLOAT)), 0) AS avg_delay
FROM carriers c
LEFT JOIN shipments s ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_name;

-- Q9 (INNER JOIN): Employees stationed at hubs that have delayed shipments
SELECT DISTINCT e.emp_name, h.hub_code
FROM employees e
INNER JOIN hubs h ON e.hub_id = h.hub_id
INNER JOIN shipments s ON h.hub_id = s.origin_hub_id
WHERE s.delay_days > 0;

-- Q10 (FULL OUTER JOIN): Full audit of hubs and employees
SELECT h.hub_code, e.emp_name
FROM hubs h
FULL OUTER JOIN employees e ON h.hub_id = e.hub_id;

-- Task 2: IN, EXISTS, ANY, and ALL Subqueries

-- 2a (NOT EXISTS / EXISTS): Customers who shipped to every hub (relational division)
SELECT cu.customer_id, cu.full_name
FROM customers cu
WHERE NOT EXISTS (
    SELECT 1 FROM hubs h
    WHERE NOT EXISTS (
        SELECT 1 FROM shipments s
        WHERE s.customer_id = cu.customer_id
          AND s.dest_hub_id = h.hub_id
    )
);

-- 2b (ALL): Carriers whose average delay is above the overall average delay
SELECT c.carrier_id, c.carrier_name, AVG(CAST(s.delay_days AS FLOAT)) AS carrier_avg_delay
FROM carriers c
JOIN shipments s ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(CAST(s.delay_days AS FLOAT)) > (
    SELECT AVG(CAST(delay_days AS FLOAT)) FROM shipments
);

-- 2c (IN): Customers who have used carrier 'SwiftFreight'
SELECT customer_id, full_name
FROM customers
WHERE customer_id IN (
    SELECT s.customer_id
    FROM shipments s
    JOIN carriers c ON s.carrier_id = c.carrier_id
    WHERE c.carrier_name = 'SwiftFreight'
);

-- 2d (ANY): Shipments costing more than ANY shipment from hub 'BLR'
SELECT shipment_id, shipping_cost
FROM shipments
WHERE shipping_cost > ANY (
    SELECT s.shipping_cost
    FROM shipments s
    JOIN hubs h ON s.origin_hub_id = h.hub_id
    WHERE h.hub_code = 'BLR'
);

-- Task 3: Two Subqueries Rewritten as Joins

-- 3a: Rewrite of 2c (IN -> INNER JOIN)
SELECT DISTINCT cu.customer_id, cu.full_name
FROM customers cu
INNER JOIN shipments s ON cu.customer_id = s.customer_id
INNER JOIN carriers c ON s.carrier_id = c.carrier_id
WHERE c.carrier_name = 'SwiftFreight';

-- 3b: Rewrite of "Hubs with no outbound shipments" (NOT EXISTS -> LEFT JOIN)
SELECT h.hub_id, h.hub_code
FROM hubs h
WHERE NOT EXISTS (
    SELECT 1 FROM shipments s WHERE s.origin_hub_id = h.hub_id
);

-- Task 4: Nested Subquery Returning Second-Highest Shipping Cost per Hub
SELECT s1.origin_hub_id, MAX(s1.shipping_cost) AS second_highest_cost
FROM shipments s1
WHERE s1.shipping_cost < (
    SELECT MAX(s2.shipping_cost)
    FROM shipments s2
    WHERE s2.origin_hub_id = s1.origin_hub_id
)
GROUP BY s1.origin_hub_id;
GO
