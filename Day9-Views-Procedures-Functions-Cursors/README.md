# Day 9 – Views, Stored Procedures, Functions and Cursors – SQL Server 2025 & MongoDB 8.0

## Set 1 – Retail Order Fulfilment
- **Views (`vw_order_summary`, `vw_low_stock`, `WITH CHECK OPTION`):** [views.sql](./Set1-Retail-Order-Fulfilment/views.sql)
- **Stored Procedure & Functions (`usp_PlaceOrder`, `fn_OrderTotalWithTax`, `fn_CustomerOrders`):** [procedures.sql](./Set1-Retail-Order-Fulfilment/procedures.sql)
- **Cursor vs. Set-Based Rewrite:** [cursor.sql](./Set1-Retail-Order-Fulfilment/cursor.sql)
- **MongoDB View (`vw_order_status_counts`):** [mongo_view.js](./Set1-Retail-Order-Fulfilment/mongo_view.js)
- **Comparison Note:** [comparison_note.md](./Set1-Retail-Order-Fulfilment/comparison_note.md)

## Set 2 – Insurance Premium Processing
- **Views (`vw_policy_due`):** [views.sql](./Set2-Insurance-Premium-Processing/views.sql)
- **Stored Procedure & Functions (`usp_RenewPolicy`, `fn_PremiumWithNoClaimDiscount`, `fn_AgentRenewalQuotes`):** [procedures.sql](./Set2-Insurance-Premium-Processing/procedures.sql)
- **Cursor vs. Set-Based Rewrite (`Lapsed` status):** [cursor.sql](./Set2-Insurance-Premium-Processing/cursor.sql)
- **MongoDB View (`vw_unresolved_complaints`):** [mongo_view.js](./Set2-Insurance-Premium-Processing/mongo_view.js)
- **Comparison Note:** [comparison_note.md](./Set2-Insurance-Premium-Processing/comparison_note.md)

## Set 3 – Telecom Low-Balance Follow-up
- **Views (`vw_prepaid_subscribers`, `vw_recharge_summary`):** [views.sql](./Set3-Telecom-Low-Balance-Follow-up/views.sql)
- **Stored Procedure & Functions (`usp_Recharge`, `fn_ValidityDaysLeft`, `fn_LastFiveRecharges`):** [procedures.sql](./Set3-Telecom-Low-Balance-Follow-up/procedures.sql)
- **Cursor vs. Set-Based Timing (`INSERT...SELECT`):** [cursor.sql](./Set3-Telecom-Low-Balance-Follow-up/cursor.sql)
- **MongoDB View (`vw_unread_notifications`):** [mongo_view.js](./Set3-Telecom-Low-Balance-Follow-up/mongo_view.js)
- **Timing Comparison Note:** [timing_comparison.md](./Set3-Telecom-Low-Balance-Follow-up/timing_comparison.md)
