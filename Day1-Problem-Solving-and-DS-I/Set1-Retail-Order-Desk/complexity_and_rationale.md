# Complexity and Data-Structure Rationale – Set 1 (Retail Order Desk)

## Task 1: Linear Search vs. Binary Search (50,000 Orders)
- **Linear Search:** `O(n)` time, `O(1)` space. Scans sequentially from index `0`.
- **Binary Search:** `O(log n)` time, `O(1)` space. Halves the sorted `orderId` list each step, inspecting at most ~16 records instead of 50,000 (`0.373 ms` vs `90.572 ms` for 501 lookups — **243.0x faster**).

## Task 2: Sorting 10,000 Orders by Amount (Descending)
- **Selection Sort (`O(n²)` time, `O(1)` space):** Took **826.23 ms** due to ~50 million comparisons.
- **Merge Sort (`O(n log n)` time, `O(n)` space):** Took **8.47 ms**.
- **Built-in `sorted()` / Timsort (`O(n log n)` time, `O(n)` space):** Took **0.94 ms** (C implementation, stable).

### First Three Passes Trace (Selection Sort, Descending)
Sample amounts: `[120.0, 450.5, 89.0, 999.0, 310.0]`
1. **Pass 1:** Max in `0..4` is `999.0` (index 3) → swap 0 & 3: `[999.0, 450.5, 89.0, 120.0, 310.0]`
2. **Pass 2:** Max in `1..4` is `450.5` (index 1) → no swap: `[999.0, 450.5, 89.0, 120.0, 310.0]`
3. **Pass 3:** Max in `2..4` is `310.0` (index 4) → swap 2 & 4: `[999.0, 450.5, 310.0, 120.0, 89.0]`

## Task 3: Duplicate Order Detection
- **Structure:** Hash map (`dict`) keyed by `(customerId, amount, minute_bucket)`.
- **Complexity:** `O(n)` average time, `O(n)` space. Avoids `O(n²)` pairwise comparison.

## Task 4: Undo Stack & Dispatch Queue
- **Stack (LIFO):** `CustomStack` and built-in `list` both provide `O(1)` `push`/`pop` for undo.
- **Queue (FIFO):** Linked-list `CustomQueue` and `collections.deque` both provide `O(1)` `enqueue`/`dequeue`, avoiding the `O(n)` shift cost of `list.pop(0)`.

## Task 5: Refund Change (Greedy vs. Dynamic Programming)
- **Greedy (`O(k log k + k)` time, `O(1)` space):** Optimal for canonical INR denominations (`386` → 8 notes/coins), but fails on `[1, 3, 4]` for amount `6` (picks `[4, 1, 1]` = 3 coins).
- **Dynamic Programming (`O(amount × k)` time, `O(amount)` space):** Evaluates all subproblems and guarantees the optimal `[3, 3]` = 2 coins.
