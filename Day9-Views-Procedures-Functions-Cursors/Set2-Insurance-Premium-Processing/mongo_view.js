// Day 9 - Set 2: MongoDB View for Unresolved Customer Complaints (MongoDB 8.0)

db = db.getSiblingDB("insurance_renewal_db");

db.customer_communications.drop();
db.customer_communications.insertMany([
  { comm_id: 1, customer_id: 1, type: "Complaint", subject: "Delay in claim", status: "Unresolved" },
  { comm_id: 2, customer_id: 2, type: "Complaint", subject: "Wrong premium",  status: "Resolved" },
  { comm_id: 3, customer_id: 1, type: "Inquiry",   subject: "Policy copy",    status: "Unresolved" },
  { comm_id: 4, customer_id: 2, type: "Complaint", subject: "Portal login",   status: "Unresolved" }
]);

db.vw_unresolved_complaints.drop();
db.createView("vw_unresolved_complaints", "customer_communications", [
  { $match: { type: "Complaint", status: "Unresolved" } },
  { $project: { _id: 0, comm_id: 1, customer_id: 1, subject: 1, status: 1 } }
]);

print("=== Unresolved Complaints View ===");
printjson(db.vw_unresolved_complaints.find().toArray());
