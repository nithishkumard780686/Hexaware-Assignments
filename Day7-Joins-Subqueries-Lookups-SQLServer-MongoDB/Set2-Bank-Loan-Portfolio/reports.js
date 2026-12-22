// Day 7 - Set 2: Bank Loan $lookup Pipelines (MongoDB 8.0)

db = db.getSiblingDB("bank_loan_portfolio_db");

db.customers.drop();
db.loans.drop();
db.repayments.drop();

db.customers.insertMany([
  { _id: 101, full_name: "Arjun Nair", city: "Chennai" },
  { _id: 102, full_name: "Meera Joshi", city: "Bengaluru" }
]);

db.loans.insertMany([
  { _id: 501, customer_id: 101, branch: "Chennai Main", loan_amount: 800000 },
  { _id: 502, customer_id: 101, branch: "Bengaluru East", loan_amount: 500000 },
  { _id: 503, customer_id: 102, branch: "Bengaluru East", loan_amount: 300000 }
]);

db.repayments.insertMany([
  { loan_id: 501, paid_amount: 25000, paid_date: new Date("2026-06-10") },
  { loan_id: 501, paid_amount: 25000, paid_date: new Date("2026-07-10") },
  { loan_id: 502, paid_amount: 20000, paid_date: new Date("2026-09-25") },
  { loan_id: 503, paid_amount: 15000, paid_date: new Date("2026-10-01") }
]);

// Pipeline 1: Loans joined with customer details
print("=== Pipeline 1: Loans with Customer Details ===");
printjson(
  db.loans.aggregate([
    {
      $lookup: {
        from: "customers",
        localField: "customer_id",
        foreignField: "_id",
        as: "customer"
      }
    },
    { $unwind: "$customer" }
  ]).toArray()
);

// Pipeline 2: Loans with all repayments and total repaid
print("=== Pipeline 2: Loans with Repayments & Total ===");
printjson(
  db.loans.aggregate([
    {
      $lookup: {
        from: "repayments",
        localField: "_id",
        foreignField: "loan_id",
        as: "repayments"
      }
    },
    {
      $project: {
        branch: 1,
        loan_amount: 1,
        total_repaid: { $sum: "$repayments.paid_amount" }
      }
    }
  ]).toArray()
);

// Pipeline 3: Return the LAST repayment for each loan
print("=== Pipeline 3: Last Repayment per Loan ===");
printjson(
  db.loans.aggregate([
    {
      $lookup: {
        from: "repayments",
        let: { lid: "$_id" },
        pipeline: [
          { $match: { $expr: { $eq: ["$loan_id", "$$lid"] } } },
          { $sort: { paid_date: -1 } },
          { $limit: 1 }
        ],
        as: "last_repayment"
      }
    },
    {
      $project: {
        loan_amount: 1,
        last_repayment: { $arrayElemAt: ["$last_repayment", 0] }
      }
    }
  ]).toArray()
);
