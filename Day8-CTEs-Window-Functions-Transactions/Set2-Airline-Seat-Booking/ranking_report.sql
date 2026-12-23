-- Day 8 - Set 2: Passenger Fare Ranking & Running Revenue (SQL Server 2025)

USE AirlineBookingDB;
GO

INSERT INTO bookings (flight_id, seat_id, passenger_name, fare) VALUES
(1, 11, 'Divya Raj',     9200.00),
(1, 12, 'Karthik Mohan', 7500.00), -- tied fare with Arjun Nair (7500.00)
(2, 20, 'Sneha Devi',    6400.00);
GO

-- Task 3: RANK vs DENSE_RANK by Fare per Flight
SELECT
    f.flight_code,
    b.passenger_name,
    b.fare,
    RANK()       OVER (PARTITION BY b.flight_id ORDER BY b.fare DESC) AS fare_rank,
    DENSE_RANK() OVER (PARTITION BY b.flight_id ORDER BY b.fare DESC) AS fare_dense_rank
FROM bookings b
JOIN flights f ON b.flight_id = f.flight_id
ORDER BY f.flight_code, fare_rank;

-- Task 4: Rewrite as CTE + Running Total of Revenue per Flight
WITH RankedBookingsCTE AS (
    SELECT
        f.flight_code,
        b.booking_id,
        b.passenger_name,
        b.fare,
        RANK()       OVER (PARTITION BY b.flight_id ORDER BY b.fare DESC) AS fare_rank,
        DENSE_RANK() OVER (PARTITION BY b.flight_id ORDER BY b.fare DESC) AS fare_dense_rank,
        SUM(b.fare)  OVER (
            PARTITION BY b.flight_id
            ORDER BY b.fare DESC, b.booking_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_flight_revenue
    FROM bookings b
    JOIN flights f ON b.flight_id = f.flight_id
)
SELECT *
FROM RankedBookingsCTE
ORDER BY flight_code, fare_rank, booking_id;
GO
