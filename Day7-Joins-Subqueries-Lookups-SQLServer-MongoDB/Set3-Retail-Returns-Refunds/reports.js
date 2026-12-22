// Day 7 - Set 3: Returns Feedback $lookup Pipelines (MongoDB 8.0)

db = db.getSiblingDB("retail_returns_db");

db.products.drop();
db.returns.drop();
db.returns_feedback.drop();

db.products.insertMany([
  { _id: 101, product_name: "Running Shoes", category: "Footwear" },
  { _id: 102, product_name: "Cotton Shirt", category: "Apparel" },
  { _id: 103, product_name: "Smart Watch", category: "Electronics" }
]);

db.returns.insertMany([
  { _id: 1001, product_id: 101, store: "Chennai Express", refund_amount: 4000 },
  { _id: 1002, product_id: 102, store: "Bengaluru Flagship", refund_amount: 1200 },
  { _id: 1003, product_id: 103, store: "Hyderabad Hub", refund_amount: 8500 }
]);

db.returns_feedback.insertMany([
  { return_id: 1001, reason: "Size too small", rating: 3 },
  { return_id: 1002, reason: "Color mismatch", rating: 4 },
  { return_id: 1003, reason: "Battery issue",  rating: 2 }
]);

// Pipeline 1: Returns joined with feedback
print("=== Pipeline 1: Returns with Feedback ===");
printjson(
  db.returns.aggregate([
    {
      $lookup: {
        from: "returns_feedback",
        localField: "_id",
        foreignField: "return_id",
        as: "feedback"
      }
    }
  ]).toArray()
);

// Pipeline 2: Feedback joined with return + product info (multi-stage $lookup)
print("=== Pipeline 2: Feedback with Return & Product ===");
printjson(
  db.returns_feedback.aggregate([
    {
      $lookup: {
        from: "returns",
        localField: "return_id",
        foreignField: "_id",
        as: "return_doc"
      }
    },
    { $unwind: "$return_doc" },
    {
      $lookup: {
        from: "products",
        localField: "return_doc.product_id",
        foreignField: "_id",
        as: "product_doc"
      }
    },
    { $unwind: "$product_doc" }
  ]).toArray()
);

// Pipeline 3: Average feedback rating and total refund by return reason
print("=== Pipeline 3: Refund Total by Return Reason ===");
printjson(
  db.returns_feedback.aggregate([
    {
      $lookup: {
        from: "returns",
        localField: "return_id",
        foreignField: "_id",
        as: "ret"
      }
    },
    { $unwind: "$ret" },
    {
      $group: {
        _id: "$reason",
        avg_rating: { $avg: "$rating" },
        total_refund: { $sum: "$ret.refund_amount" }
      }
    },
    { $sort: { total_refund: -1 } }
  ]).toArray()
);
