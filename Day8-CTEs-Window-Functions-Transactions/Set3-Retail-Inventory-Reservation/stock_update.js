// Day 8 - Set 3: Single-Document Atomic Stock Update Using $inc (MongoDB 8.0)

db = db.getSiblingDB("retail_reservation_db");

db.products.drop();
db.products.insertMany([
  { _id: 101, product_name: "USB-C Hub", category: "Electronics", stock_qty: 40 },
  { _id: 103, product_name: "Wireless Mouse", category: "Electronics", stock_qty: 5 }
]);

// Atomic single-document reservation: only decrements if stock_qty >= requested qty (5)
const res = db.products.updateOne(
  { _id: 101, stock_qty: { $gte: 5 } },
  { $inc: { stock_qty: -5 } }
);
print("Reservation matched:", res.matchedCount, "modified:", res.modifiedCount);

// Attempt to reserve 12 units of SKU 103 (only 5 in stock) -> atomically rejected
const failRes = db.products.updateOne(
  { _id: 103, stock_qty: { $gte: 12 } },
  { $inc: { stock_qty: -12 } }
);
print("Insufficient stock matched:", failRes.matchedCount, "modified:", failRes.modifiedCount);
printjson(db.products.find().toArray());
