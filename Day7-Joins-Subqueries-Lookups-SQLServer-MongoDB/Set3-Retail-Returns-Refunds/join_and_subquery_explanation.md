# Join, Subquery & MongoDB `$lookup` Explanation – Set 3 (Retail Returns)

## 1. Join & Subquery Choices
- **Self Join (`Q4`):** Joins `employees.manager_id` back to `employees.emp_id` with `LEFT JOIN` so top-level managers still appear.
- **`LEFT JOIN ... IS NULL` (`Q2`, `Q7`):** Identifies returns with no refund and products never returned.
- **`FULL OUTER JOIN` (`Q8`):** Captures both unlinked goodwill refunds (`return_id IS NULL`) and unrefunded returns.
- **`NOT IN` `NULL` Pitfall (Task 2):** Because `refunds.return_id` contains `NULL` (row `9004`), `return_id NOT IN (SELECT return_id FROM refunds)` evaluates to `UNKNOWN` and returns **0 rows**. Replacing it with **`NOT EXISTS`** safely returns `return_id = 1004`.
- **`ANY` / `ALL` (Task 3):** Compares each store's total refunds against peers in the same region (`> ANY` beats at least one store; `>= ALL` identifies the top store in the region: `Hyderabad Hub` at `8500.00`).
- **Nested Subqueries (Task 4):**
  - *Nested 1:* Returns store `3` (`8500.00`), which exceeds the store average `(4000 + 1200 + 8500) / 3 = 4566.67`.
  - *Nested 2:* Returns `Arjun Nair`, who filed the largest return quantity (`8`).

## 2. MongoDB `$lookup` vs. SQL Server Joins (Task 5)
- SQL Server **`INNER JOIN` / `LEFT JOIN`** produce flat tabular rows and are optimised by the relational query planner using foreign-key indexes.
- MongoDB **`$lookup`** works like a **left outer join**, nesting matched documents into an array field (which can be flattened with `$unwind`). It is best used sparingly for reporting; frequently co-accessed data (such as a single feedback note per return) is often embedded directly in the parent document.
