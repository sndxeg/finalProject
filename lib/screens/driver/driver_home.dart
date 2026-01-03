import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/ride_controller.dart';
import 'add_ride_screen.dart';
import '../login_screen.dart';

class DriverHome extends StatefulWidget {
  const DriverHome({super.key});

  @override
  State<DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends State<DriverHome> {
  int index = 0;
  final RideController rideCtrl = Get.put(RideController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Driver — Sharazwr Terminal",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff0ea5e9), Color(0xff2563eb)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      body: SafeArea(
        child: index == 0 ? _rides() : const AddRideScreen(),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) {
          if (i == 2) {
            Get.offAll(() => LoginScreen());
          } else {
            setState(() => index = i);
          }
        },
        selectedItemColor: const Color(0xff2563eb),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list_alt_rounded), label: "Rides"),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_rounded), label: "Add"),
          BottomNavigationBarItem(icon: Icon(Icons.logout_rounded), label: "Logout"),
        ],
      ),
    );
  }

  Widget _rides() {
    return Obx(() {
      if (rideCtrl.rides.isEmpty) {
        return const Center(
          child: Text(
            "No rides",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: rideCtrl.rides.length,
        itemBuilder: (context, i) {
          final r = rideCtrl.rides[i];

          return Card(
            elevation: 2.5,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xffe0f2fe),
                child: const Icon(Icons.directions_bus, color: Color(0xff2563eb)),
              ),

              title: Text(
                "${r.from} → ${r.to}",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),

              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  "Seats: ${r.bookedSeats}/${r.totalSeats}",
                  style: const TextStyle(fontSize: 13),
                ),
              ),

              trailing: IconButton(
                icon: const Icon(Icons.delete_forever_rounded, color: Colors.red),
                onPressed: () => rideCtrl.deleteRide(i),
              ),
            ),
          );
        },
      );
    });
  }
}
