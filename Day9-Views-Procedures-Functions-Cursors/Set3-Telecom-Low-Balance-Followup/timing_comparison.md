# Cursor vs. Set-Based Timing Comparison – Set 3 (Telecom Follow-up)

- **Cursor Approach (`WHILE @@FETCH_STATUS = 0`):**  
  Allocates a cursor structure in `tempdb`, fetches one subscriber row per loop, and executes a separate `INSERT` statement per row. As subscriber count grows (e.g., 10,000+ low-balance users), per-row context switches and log flushes make cursor runtime scale poorly.
- **Set-Based Approach (`INSERT ... SELECT`):**  
  Evaluates `sub_type = 'Prepaid' AND balance < 50.00` and inserts all notification rows in a single relational pass. In `cursor.sql`, `DATEDIFF(MICROSECOND, ...)` measures both approaches directly—set-based consistently completes in a fraction of the cursor's time and scales cleanly.
