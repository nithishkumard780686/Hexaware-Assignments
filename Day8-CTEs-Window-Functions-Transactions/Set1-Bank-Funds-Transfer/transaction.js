// Day 8 - Set 1: MongoDB Multi-Document Transaction for Funds Transfer (MongoDB 8.0)

db = db.getSiblingDB("bank_transfer_db");

db.accounts.drop();
db.accounts.insertMany([
  { _id: 101, holder: "Arjun Nair",  status: "Active", balance: 50000 },
  { _id: 102, holder: "Meera Joshi", status: "Active", balance: 20000 }
]);

// Multi-document ACID transaction (requires replica set in MongoDB 8.0)
const session = db.getMongo().startSession();
session.startTransaction({
  readConcern: { level: "snapshot" },
  writeConcern: { w: "majority" }
});

try {
  const accountsColl = session.getDatabase("bank_transfer_db").accounts;
  const amount = 5000;

  const fromAcct = accountsColl.findOne({ _id: 101 });
  if (!fromAcct || fromAcct.status !== "Active" || fromAcct.balance < amount) {
    throw new Error("Insufficient balance or inactive source account");
  }

  accountsColl.updateOne({ _id: 101 }, { $inc: { balance: -amount } });
  accountsColl.updateOne({ _id: 102 }, { $inc: { balance: amount } });

  session.commitTransaction();
  print("Transaction committed successfully.");
} catch (err) {
  session.abortTransaction();
  print("Transaction aborted: " + err.message);
} finally {
  session.endSession();
}
