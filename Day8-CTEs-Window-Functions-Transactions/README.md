# Day 8 – CTEs, Window Functions and Transactions – SQL Server 2025 & MongoDB 8.0

## Set 1 – Bank Funds Transfer
- **Funds Transfer, Rollback & Savepoint:** [transfer.sql](./Set1-Bank-Funds-Transfer/transfer.sql)
- **Monthly Statement CTE (`ROW_NUMBER` & `LAG`):** [statement_cte.sql](./Set1-Bank-Funds-Transfer/statement_cte.sql)
- **MongoDB Multi-Document Transaction:** [transaction.js](./Set1-Bank-Funds-Transfer/transaction.js)
- **Isolation Levels & Transaction Cost Note:** [isolation_levels_note.md](./Set1-Bank-Funds-Transfer/isolation_levels_note.md)

## Set 2 – Airline Seat Booking
- **Booking Transaction & Concurrency Simulation:** [booking_transaction.sql](./Set2-Airline-Seat-Booking/booking_transaction.sql)
- **Passenger Ranking (`RANK`, `DENSE_RANK`, `SUM() OVER`):** [ranking_report.sql](./Set2-Airline-Seat-Booking/ranking_report.sql)
- **MongoDB Seat Booking Transaction:** [booking_txn.js](./Set2-Airline-Seat-Booking/booking_txn.js)
- **Observed Behaviour & Tie Ranking Note:** [observed_behaviour_note.md](./Set2-Airline-Seat-Booking/observed_behaviour_note.md)

## Set 3 – Retail Inventory Reservation
- **Stock Reservation & Rollback Proof:** [reservation.sql](./Set3-Retail-Inventory-Reservation/reservation.sql)
- **Correlated Subquery, CTE Top-3 & `LAG`/`LEAD`:** [rank_report.sql](./Set3-Retail-Inventory-Reservation/rank_report.sql)
- **MongoDB Single-Document `$inc` Update:** [stock_update.js](./Set3-Retail-Inventory-Reservation/stock_update.js)
- **Single-Document vs. Multi-Document Transactions Note:** [explanation_note.md](./Set3-Retail-Inventory-Reservation/explanation_note.md)
