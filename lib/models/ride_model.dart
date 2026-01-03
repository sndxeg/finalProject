class Ride {
  final String from;
  final String stop;
  final String to;
  final String vehicle;
  final DateTime time;
  final int totalSeats;
  final double remainingHours;
  int bookedSeats;

  final String driverName; // 👈 NEW

  Ride({
    required this.from,
    required this.stop,
    required this.to,
    required this.vehicle,
    required this.time,
    required this.remainingHours,
    required this.totalSeats,
    required this.bookedSeats,
    required this.driverName, // 👈 NEW
  });
}
