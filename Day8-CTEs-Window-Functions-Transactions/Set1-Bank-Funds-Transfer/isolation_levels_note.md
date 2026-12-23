# Isolation Levels & MongoDB Transaction Cost – Set 1 (Bank Funds Transfer)

## 1. `READ COMMITTED` vs. `SNAPSHOT` Isolation (Two-Session Example)
Suppose **Session A** updates account `101` balance from `50000` to `45000` inside `BEGIN TRAN` (not yet committed), and **Session B** reads account `101`:
- **Under `READ COMMITTED` (Locking default in SQL Server):**  
  Session B is **blocked** waiting for Session A's exclusive lock to be released before reading. Once Session A commits, Session B reads `45000`. If Session B runs a second `SELECT` inside the same transaction after Session A commits, it can see a different value (non-repeatable read).
- **Under `SNAPSHOT` Isolation:**  
  Session B is **not blocked**; it immediately reads the last committed row version (`50000`) from `tempdb` version store, and sees a consistent point-in-time snapshot for its entire transaction.

## 2. Cost of MongoDB Multi-Document Transactions
- **Replica Set Requirement:** Multi-document transactions require a replica set (oplog) and majority write concern.
- **Latency & Lock Overhead:** Holding WiredTiger snapshots and write locks across multiple documents increases latency and memory/cache pressure, and triggers `TransientTransactionError` retries on write conflicts—so single-document atomic updates (`$inc`) are preferred whenever data can be co-located.
