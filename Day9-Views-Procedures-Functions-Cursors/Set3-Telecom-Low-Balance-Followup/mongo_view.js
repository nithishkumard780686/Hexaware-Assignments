// Day 9 - Set 3: MongoDB View for Unread Notification Count per Subscriber (MongoDB 8.0)

db = db.getSiblingDB("telecom_followup_db");

db.notification_log.drop();
db.notification_log.insertMany([
  { sub_id: 101, message: "Low balance < 50", read: false },
  { sub_id: 101, message: "Plan expiring soon", read: false },
  { sub_id: 101, message: "Recharge confirmed", read: true },
  { sub_id: 104, message: "Low balance < 50", read: false }
]);

db.vw_unread_notifications.drop();
db.createView("vw_unread_notifications", "notification_log", [
  { $match: { read: false } },
  { $group: { _id: "$sub_id", unread_count: { $sum: 1 } } },
  { $sort: { unread_count: -1 } }
]);

print("=== Unread Notifications per Subscriber ===");
printjson(db.vw_unread_notifications.find().toArray());
