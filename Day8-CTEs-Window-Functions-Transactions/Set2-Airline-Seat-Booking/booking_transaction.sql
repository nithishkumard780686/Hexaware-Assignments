-- Day 8 - Set 2: Airline Seat Booking Transaction (SQL Server 2025)

CREATE DATABASE AirlineBookingDB;
GO
USE AirlineBookingDB;
GO

CREATE TABLE flights (
    flight_id   INT PRIMARY KEY,
    flight_code VARCHAR(15) NOT NULL UNIQUE
);

CREATE TABLE seats (
    seat_id   INT PRIMARY KEY,
    flight_id INT NOT NULL REFERENCES flights(flight_id),
    seat_no   VARCHAR(5) NOT NULL,
    status    VARCHAR(15) NOT NULL CHECK (status IN ('Available', 'Booked'))
);

CREATE TABLE bookings (
    booking_id     INT IDENTITY(1,1) PRIMARY KEY,
    flight_id      INT NOT NULL REFERENCES flights(flight_id),
    seat_id        INT NOT NULL REFERENCES seats(seat_id),
    passenger_name VARCHAR(100) NOT NULL,
    fare           DECIMAL(10,2) NOT NULL,
    booked_at      DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

INSERT INTO flights VALUES (1, 'AI-202'), (2, '6E-405');
INSERT INTO seats VALUES
(10, 1, '12A', 'Available'),
(11, 1, '12B', 'Available'),
(12, 1, '12C', 'Available'),
(20, 2, '04A', 'Available');
GO

-- Task 1: Atomic Seat Booking Procedure
CREATE OR ALTER PROCEDURE dbo.usp_book_seat
    @flight_id      INT,
    @seat_id        INT,
    @passenger_name VARCHAR(100),
    @fare           DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
        BEGIN TRANSACTION;

        DECLARE @seat_status VARCHAR(15);

        SELECT @seat_status = status
        FROM seats WITH (UPDLOCK, HOLDLOCK)
        WHERE seat_id = @seat_id AND flight_id = @flight_id;

        IF @seat_status IS NULL
            THROW 51001, 'Seat does not exist on this flight.', 1;
        IF @seat_status <> 'Available'
            THROW 51002, 'Seat is already booked.', 1;

        INSERT INTO bookings (flight_id, seat_id, passenger_name, fare)
        VALUES (@flight_id, @seat_id, @passenger_name, @fare);

        UPDATE seats
        SET status = 'Booked'
        WHERE seat_id = @seat_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Successful booking
EXEC dbo.usp_book_seat @flight_id = 1, @seat_id = 10, @passenger_name = 'Arjun Nair', @fare = 7500.00;

-- Second simultaneous attempt on seat 10 fails cleanly
BEGIN TRY
    EXEC dbo.usp_book_seat @flight_id = 1, @seat_id = 10, @passenger_name = 'Meera Joshi', @fare = 7500.00;
END TRY
BEGIN CATCH
    PRINT 'Booking Rejected: ' + ERROR_MESSAGE();
END CATCH;

/*
Task 2: Two-Session Simulation Scripts
-- Run in Session 1:
SET TRANSACTION ISOLATION LEVEL READ COMMITTED; -- then repeat with SERIALIZABLE
BEGIN TRAN;
SELECT status FROM seats WHERE seat_id = 11; -- both see 'Available' under READ COMMITTED without UPDLOCK
WAITFOR DELAY '00:00:05';
UPDATE seats SET status = 'Booked' WHERE seat_id = 11;
COMMIT;

-- Run in Session 2 simultaneously:
SET TRANSACTION ISOLATION LEVEL READ COMMITTED; -- then repeat with SERIALIZABLE
BEGIN TRAN;
SELECT status FROM seats WHERE seat_id = 11;
UPDATE seats SET status = 'Booked' WHERE seat_id = 11;
COMMIT;
*/
GO
