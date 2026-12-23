// Day 8 - Set 2: MongoDB Session & Transaction for Seat Booking (MongoDB 8.0)

db = db.getSiblingDB("airline_booking_db");

db.seats.drop();
db.bookings.drop();

db.seats.insertMany([
  { _id: 10, flight_id: 1, seat_no: "12A", status: "Available" },
  { _id: 11, flight_id: 1, seat_no: "12B", status: "Available" }
]);

const session = db.getMongo().startSession();
session.startTransaction({
  readConcern: { level: "snapshot" },
  writeConcern: { w: "majority" }
});

try {
  const sdb = session.getDatabase("airline_booking_db");
  const seat = sdb.seats.findOne({ _id: 10, flight_id: 1 });

  if (!seat || seat.status !== "Available") {
    throw new Error("Seat is not available");
  }

  sdb.seats.updateOne(
    { _id: 10, status: "Available" },
    { $set: { status: "Booked" } }
  );

  sdb.bookings.insertOne({
    flight_id: 1,
    seat_id: 10,
    passenger_name: "Arjun Nair",
    fare: 7500,
    booked_at: new Date()
  });

  session.commitTransaction();
  print("Seat booked and booking inserted atomically.");
} catch (err) {
  session.abortTransaction();
  print("Booking failed and rolled back: " + err.message);
} finally {
  session.endSession();
}
