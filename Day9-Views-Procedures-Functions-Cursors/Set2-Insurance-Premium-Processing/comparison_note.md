# Comparison Note – Set 2 (Insurance Premium Processing)

- **Cursor vs. Set-Based (`cursor.sql`):**  
  The cursor updates one lapsed policy per loop iteration and inserts one audit row at a time (`2N` separate statements). The set-based `UPDATE ... OUTPUT inserted.policy_id INTO lapse_audit` updates all qualifying policies and writes their audit logs in **one atomic statement**, cutting lock duration and transaction log overhead.
- **View Security (`vw_policy_due`):**  
  Exposing `vw_policy_due` lets renewal teams read policy due dates and customer emails without granting access to `pan_number` or `phone` in the base `customers` table.
- **MongoDB View (`vw_unresolved_complaints`):**  
  Applies `$match` and `$project` dynamically at query time, acting as a read-only filtered lens over `customer_communications`.
