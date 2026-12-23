# MongoDB Single-Document Atomicity vs. Multi-Document Transactions – Set 3

## When Single-Document Atomic Updates (`$inc`) Are Enough
In MongoDB, operations on a **single document** are already atomic. When reserving stock for a single product (`updateOne({ _id: 101, stock_qty: { $gte: 5 } }, { $inc: { stock_qty: -5 } })`), the filter condition and decrement execute atomically—no multi-document transaction is required.

## When Multi-Document Transactions Are Required
A **multi-document ACID transaction** (`session.startTransaction()`) is required when an order:
1. Decrements stock across **multiple separate product documents** (multi-line cart), **and**
2. Inserts a document into the **`orders` collection** in the same all-or-nothing unit, so that if payment fails or any item lacks stock, **all** stock decrements and the order insert roll back together.
