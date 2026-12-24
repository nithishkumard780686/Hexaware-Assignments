# Comparison Note – Set 1 (Retail Order Fulfilment)

## 1. Cursor vs. Set-Based Statement
- **Cursor (`usp_CreatePendingFollowups_Cursor`):** Fetches and inserts one row at a time (`RBAR` — Row-By-Agonizing-Row), acquiring locks and generating log overhead per iteration.
- **Set-Based (`INSERT ... SELECT`):** Processes all qualifying pending orders in a single engine pass, allowing SQL Server to use bulk/set optimisation and dramatically reducing execution time.

## 2. Functions vs. Stored Procedures
- **Functions (`fn_OrderTotalWithTax`, `fn_CustomerOrders`):** Must return a value/table, can be called directly inside `SELECT`/`WHERE`, and **cannot** perform `INSERT`/`UPDATE`/`DELETE` on base tables or manage transactions.
- **Stored Procedures (`usp_PlaceOrder`):** Can return `OUTPUT` parameters, execute `INSERT`/`UPDATE`/`DELETE`, use `BEGIN TRAN`/`COMMIT`/`ROLLBACK` and `TRY...CATCH`, and are invoked via `EXEC`.

## 3. MongoDB View vs. SQL Server View
- **SQL Server View:** Defined via `CREATE VIEW` over relational tables; simple single-table views can be **updatable** (and enforced with `WITH CHECK OPTION`).
- **MongoDB View:** Defined via `db.createView(name, source, pipeline)` using an aggregation pipeline; it is **always read-only** and computed on demand when queried.
