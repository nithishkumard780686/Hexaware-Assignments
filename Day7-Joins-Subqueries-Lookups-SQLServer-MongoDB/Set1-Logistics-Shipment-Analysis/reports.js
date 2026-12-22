// Day 7 - Set 1: Logistics $lookup Pipelines (MongoDB 8.0)

db = db.getSiblingDB("logistics_joins_db");

db.customers.drop();
db.carriers.drop();
db.shipments.drop();
db.delivery_events.drop();

db.customers.insertMany([
  { _id: 101, full_name: "Arjun Nair", city: "Chennai" },
  { _id: 102, full_name: "Meera Joshi", city: "Bengaluru" }
]);

db.carriers.insertMany([
  { _id: 10, carrier_name: "SwiftFreight" },
  { _id: 11, carrier_name: "BlueDartX" }
]);

db.shipments.insertMany([
  { _id: 1001, customer_id: 101, carrier_id: 10, delay_days: 3, shipping_cost: 1200 },
  { _id: 1002, customer_id: 101, carrier_id: 11, delay_days: 0, shipping_cost: 950 },
  { _id: 1005, customer_id: 102, carrier_id: 10, delay_days: 5, shipping_cost: 1800 }
]);

db.delivery_events.insertMany([
  { shipment_id: 1001, event_type: "PickedUp", event_time: new Date("2026-10-01T09:00:00Z") },
  { shipment_id: 1001, event_type: "Delayed",  event_time: new Date("2026-10-03T18:00:00Z") },
  { shipment_id: 1002, event_type: "Delivered",event_time: new Date("2026-10-02T17:00:00Z") }
]);

// Pipeline 1: Shipments with delivery events
print("=== Pipeline 1: Shipments with Delivery Events ===");
printjson(
  db.shipments.aggregate([
    {
      $lookup: {
        from: "delivery_events",
        localField: "_id",
        foreignField: "shipment_id",
        as: "events"
      }
    }
  ]).toArray()
);

// Pipeline 2: Customers with their shipments
print("=== Pipeline 2: Customers with Shipments ===");
printjson(
  db.customers.aggregate([
    {
      $lookup: {
        from: "shipments",
        localField: "_id",
        foreignField: "customer_id",
        as: "shipments"
      }
    }
  ]).toArray()
);

// Pipeline 3: Carriers with delay statistics
print("=== Pipeline 3: Carriers with Delay Statistics ===");
printjson(
  db.carriers.aggregate([
    {
      $lookup: {
        from: "shipments",
        localField: "_id",
        foreignField: "carrier_id",
        as: "carrier_shipments"
      }
    },
    {
      $project: {
        carrier_name: 1,
        shipment_count: { $size: "$carrier_shipments" },
        avg_delay_days: { $avg: "$carrier_shipments.delay_days" }
      }
    }
  ]).toArray()
);
