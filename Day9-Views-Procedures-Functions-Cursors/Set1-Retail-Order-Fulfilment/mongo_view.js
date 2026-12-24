// Day 9 - Set 1: MongoDB View for Order Status Counts (MongoDB 8.0)

db = db.getSiblingDB("retail_fulfilment_db");

db.orders.drop();
db.orders.insertMany([
  { order_id: 1001, customer_id: 101, status: "Pending" },
  { order_id: 1002, customer_id: 102, status: "Shipped" },
  { order_id: 1003, customer_id: 103, status: "Pending" },
  { order_id: 1004, customer_id: 104, status: "Delivered" }
]);

// Create read-only view exposing order status counts
db.vw_order_status_counts.drop();
db.createView("vw_order_status_counts", "orders", [
  { $group: { _id: "$status", order_count: { $sum: 1 } } },
  { $sort: { order_count: -1 } }
]);

print("=== Order Status Counts View ===");
printjson(db.vw_order_status_counts.find().toArray());
