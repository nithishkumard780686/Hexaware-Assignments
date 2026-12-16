# Typed Trace of Selection Sort – Set 3 (Hospital Appointment Desk)

Sort key: `(urgency, arrival_min)` (ascending)  
Sample input: `[(3, 25), (1, 40), (2, 10), (1, 15), (4, 5)]`

1. **Pass 1 (`i = 0`):** Minimum in `0..4` is `(1, 15)` at index 3 → swap index 0 and 3:  
   `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]` *(1 swap)*
2. **Pass 2 (`i = 1`):** Minimum in `1..4` is `(1, 40)` at index 1 → no swap:  
   `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]` *(0 swaps)*
3. **Pass 3 (`i = 2`):** Minimum in `2..4` is `(2, 10)` at index 2 → no swap:  
   `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]` *(0 swaps)*
4. **Pass 4 (`i = 3`):** Minimum in `3..4` is `(3, 25)` at index 3 → no swap:  
   `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]` *(0 swaps)*

Sorted result: `[(1, 15), (1, 40), (2, 10), (3, 25), (4, 5)]`
