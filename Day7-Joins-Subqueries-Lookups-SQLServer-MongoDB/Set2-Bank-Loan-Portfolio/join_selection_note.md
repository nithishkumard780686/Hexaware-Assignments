# Join & Subquery Selection Note – Set 2 (Bank Loan Portfolio)

## 1. Join Selection Summary
- **`INNER JOIN`** (Q1, Q2, Q6, Q9): Used when only matched borrowers/loans/repayments are valid (e.g., overdue loans, active exposure).
- **`LEFT JOIN`** (Q4, Q5, Q7, Q8): Used when unmatched parent records must remain visible (branches with no loans, loans with 0 repayments, optional guarantors).
- **Self-Referential Join** (Q3): Joins `loans` on `guarantor_id` back to `loans.customer_id` via `customers` to find guarantors who also hold loans.
- **`FULL OUTER JOIN`** (Q10): Audits both empty branches and all loan rows together.

## 2. Correlated vs. Uncorrelated Subqueries (Task 2)
- **Correlated (`2a`):** Inner query references `l.branch_id` from the outer query, computing a separate average for each branch.
- **Uncorrelated (`2b`):** Inner query runs once to compute the single bank-wide average loan amount.

## 3. `EXISTS` / `NOT EXISTS` (Task 3)
`EXISTS` confirms the customer holds at least one `Active` loan, and `NOT EXISTS` safely checks that no repayment occurred in the last 60 days without risking `NULL` issues.
