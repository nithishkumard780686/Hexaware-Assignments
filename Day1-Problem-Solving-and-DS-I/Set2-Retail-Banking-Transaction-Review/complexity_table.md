# Complexity Table & Justification – Set 2 (Retail Banking Transaction Review)

| Task | Algorithm / Structure | Best | Average | Worst | Space | Justification |
|---|---|---|---|---|---|---|
| **1. Transaction Lookup** | Binary Search (100,000 sorted IDs) | O(1) | O(log n) | O(log n) | O(1) | Max **16** comparisons vs. up to **100,000** in linear search. |
| **2a. Statement Sort (Small)** | Insertion Sort | O(n) | O(n²) | O(n²) | O(1) | Stable and fast for small or nearly-sorted statements. |
| **2b. Statement Sort (Large)** | Merge Sort | O(n log n) | O(n log n) | O(n log n) | O(n) | Guaranteed O(n log n) and stable when merging with `<=`. |
| **3. Duplicate Postings (60s)** | Hash Map (`dict` by `(account, amount, merchant)`) | O(n log n) | O(n log n) | O(n log n) | O(n) | Sorting by timestamp takes O(n log n), then O(1) average hash lookup checks the 60s window. |
| **4. Backlog & Adjustments** | Linked-List Queue & Array Stack | O(1) | O(1) | O(1) | O(n) | Implemented without `collections`; FIFO for review backlog, LIFO for reversing adjustments. |
| **5. Min & Max Amount** | Divide-and-Conquer vs. Brute-Force | O(n) | O(n) | O(n) | D&C: O(log n), BF: O(1) | D&C uses fewer comparisons (**82,766** vs. **99,998**), though a simple loop has less Python call overhead. |

## Why Stability Matters (Task 2)
A **stable** sort preserves the relative order of equal-key items. When **Salary Credit** (`+5000.00`), **Rent Debit** (`-1200.00`), and **Utility Bill** (`-150.00`) share the timestamp `10:30:00`, both Insertion Sort and Merge Sort keep `Salary Credit` first so the statement never shows a false negative balance.
