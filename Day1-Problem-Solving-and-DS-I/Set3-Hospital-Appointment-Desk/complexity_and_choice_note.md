# Complexity & Data-Structure Note – Set 3 (Hospital Appointment Desk)

- **Task 1 (Patient Search):** Binary Search on sorted `patient_id` (`O(log n)` time, `O(1)` space) completed 1,000 lookups over 20,000 records in **0.69 ms** vs **69.26 ms** for Linear Search (**99.8x faster**).
- **Task 2 (Appointment Sorting):** Selection Sort (`O(n²)` time, `O(1)` space) used fewer swaps (**1,992** vs **11,713**), while Quick Sort (`O(n log n)` avg time, `O(log n)` space) ran **67x faster** (**1.84 ms** vs **124.03 ms**).
- **Task 3 (Double-Booked Slots):** A hash `set` of `(patient_id, slot_label)` detects conflicts in `O(1)` average time (`O(n)` total). A list scan requires `O(n)` per check (`O(n²)` total), which is too slow at hospital scale.
- **Task 4 (Walk-In & History):** Linked-list Queue (`O(1)` FIFO) models the walk-in token line; array Stack (`O(1)` LIFO) models recently viewed patients, both built from scratch.
- **Task 5 (Max Shift Appointments):** Greedy by earliest start picks `(0, 10)` and blocks 3 shorter slots (**1** appointment). Dynamic Programming (`O(n²)` time, `O(n)` space) finds the optimal **3** appointments: `[(1, 3), (3, 6), (6, 9)]`.
