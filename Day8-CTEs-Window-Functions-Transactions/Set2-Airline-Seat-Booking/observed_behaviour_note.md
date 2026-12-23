# Observed Behaviour & Window Functions Note – Set 2 (Airline Seat Booking)

## 1. Simultaneous Bookings: `READ COMMITTED` vs. `SERIALIZABLE`
- **Under `READ COMMITTED` (without `UPDLOCK`):** Both Session 1 and Session 2 can read `status = 'Available'` before either commits, causing a race condition where Session 2 overwrites Session 1's booking (lost update / double-booking).
- **Under `SERIALIZABLE` (or `UPDLOCK, HOLDLOCK`):** Session 1 acquires a range/key lock on `seat_id = 11`. Session 2 is blocked until Session 1 commits (or fails with a deadlock/serialization error if both already held shared locks), so only one passenger books the seat.

## 2. `RANK()` vs. `DENSE_RANK()` With Tied Fares
On Flight `AI-202` with fares `9200`, `7500`, `7500` (and if another fare `6000` existed):
- **`RANK()`** leaves gaps after ties: `1, 2, 2, 4`.
- **`DENSE_RANK()`** does **not** leave gaps after ties: `1, 2, 2, 3`.
