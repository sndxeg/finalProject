import 'package:get/get.dart';
import '../models/ride_model.dart';
import '../services/hive_service.dart';

class RideController extends GetxController {
  var rides = <Ride>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadRides();
  }

  void loadRides() {
    final data = HiveService.ridesBox.values.toList();

    rides.value = data.map((e) {
      return Ride(
        from: e['from'],
        stop: e['stop'],
        to: e['to'],
        vehicle: e['vehicle'],
        time: DateTime.parse(e['time']),
        totalSeats: e['totalSeats'],
        bookedSeats: e['bookedSeats'],
        remainingHours: e['remainingHours'] ?? 0,
        driverName: e['driverName'] ?? 'Unknown', // ✅ NEW (safe)
      );
    }).toList();
  }

  void addRide({
    required String from,
    required String stop,
    required String to,
    required String vehicle,
    required DateTime time,
    required int totalSeats,
    required double remainingHours,
    required String driverName, // ✅ NEW
  }) {
    HiveService.ridesBox.add({
      'from': from,
      'stop': stop,
      'to': to,
      'vehicle': vehicle,
      'time': time.toIso8601String(),
      'totalSeats': totalSeats,
      'bookedSeats': 0,
      'remainingHours': remainingHours,
      'driverName': driverName, // ✅ STORE IT
    });

    loadRides();
  }

  void bookSeat(int index) {
    final ride = rides[index];

    if (ride.bookedSeats < ride.totalSeats) {
      ride.bookedSeats++;

      HiveService.ridesBox.putAt(index, {
        'from': ride.from,
        'stop': ride.stop,
        'to': ride.to,
        'vehicle': ride.vehicle,
        'time': ride.time.toIso8601String(),
        'totalSeats': ride.totalSeats,
        'bookedSeats': ride.bookedSeats,
        'remainingHours': ride.remainingHours,
        'driverName': ride.driverName, // ✅ PRESERVE DRIVER
      });

      loadRides();
    }
  }

  void deleteRide(int index) {
    HiveService.ridesBox.deleteAt(index);
    loadRides();
  }
}
