# Join Selection, Readability & Embedding Note – Set 1 (Logistics)

## 1. Join Type Chosen for Each Question (Task 1)

| Question | Join Type | Why Chosen |
|---|---|---|
| **Q1 (Delayed > 2d with carrier)** | `INNER JOIN` | Only shipments with an assigned carrier are relevant. |
| **Q2 (Hubs with no outbound)** | `LEFT JOIN ... IS NULL` | Must keep hubs that have zero matching rows in `shipments`. |
| **Q3 (Employees & supervisors)** | `LEFT` **Self Join** | Matches `employees.supervisor_id` to `employees.emp_id` while keeping the top manager (`NULL`). |
| **Q4 (Customer spend)** | `INNER JOIN` | Aggregates only customers with actual shipments. |
| **Q5 (Shipments + events)** | `LEFT JOIN` | Preserves shipments even before any delivery event is logged. |
| **Q6 (Unassigned/unused audit)** | `FULL OUTER JOIN` | Returns unmatched rows from both `shipments` and `carriers`. |
| **Q7 (Origin & dest hub codes)** | Multiple `INNER JOIN`s | Joins `hubs` twice using aliases (`h1`, `h2`). |
| **Q8 (Carrier stats)** | `LEFT JOIN` | Ensures carriers with zero shipments still appear with `0` count. |
| **Q9 (Employees at delayed hubs)** | `INNER JOIN` | Only employees at hubs with delayed shipments are needed. |
| **Q10 (Hubs & employees audit)** | `FULL OUTER JOIN` | Surfaces both empty hubs and any unassigned employees. |

## 2. Subquery vs. Join Readability (Task 3)
- **Joins (`INNER JOIN` / `LEFT JOIN`)** are generally more readable when combining columns from multiple tables (`cu.full_name` + `c.carrier_name`) and avoid duplicate logic.
- **`EXISTS` / `NOT EXISTS`** subqueries are more readable for **relational division** (*"shipped to every hub"*) and **existence checks** because they express intent without multiplying rows.

## 3. When Embedding Is Better Than `$lookup` in MongoDB (Task 5)
**Embedding** is better than `$lookup` when:
1. Child records are **small, bounded**, and always read together with the parent (e.g., 3–10 `delivery_events` inside a `shipment` document).
2. You need **single-read performance** without cross-collection join overhead.
Use **`$lookup`** (referencing) when child arrays grow unboundedly (e.g., thousands of shipments per customer/carrier) or are queried independently.
