import 'package:flutter/material.dart';
import 'package:get/get.dart';
// Note: Assuming these paths point to valid, error-free files
import '../../controllers/ride_controller.dart'; 
import 'ride_details_screen.dart';
import 'profile_screen.dart';
import '../login_screen.dart';

// You will need to define a simple, placeholder PassengerProfile and LoginScreen
// if they don't exist yet, to avoid compilation errors on the imports.
// Example:
// class PassengerProfile extends StatelessWidget { const PassengerProfile({super.key}); @override Widget build(BuildContext context) => const Center(child: Text("Profile Screen")); }
// class LoginScreen extends StatelessWidget { const LoginScreen({super.key}); @override Widget build(BuildContext context) => const Center(child: Text("Login Screen")); }


class PassengerHome extends StatefulWidget {
  const PassengerHome({super.key});

  @override
  State<PassengerHome> createState() => _PassengerHomeState();
}

class _PassengerHomeState extends State<PassengerHome> {
  int index = 0;
  // Assuming RideController is correctly defined
  final RideController rideCtrl = Get.put(RideController());

  // Define the primary color for reuse
  static const Color primaryColor = Color(0xff4f46e5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb), 

      // --- AppBar (Maintained with Gradient) ---
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Passenger — Sharazwr Terminal",
          style: TextStyle(
            fontWeight: FontWeight.w700, 
            color: Colors.white,
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, Color(0xff6366f1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      // --- Body Content (Switches between Rides and Profile) ---
      body: SafeArea(
        child: index == 0 ? _rides() : const PassengerProfile(),
      ),

      // --- Bottom Navigation Bar ---
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) {
          if (i == 2) {
            Get.offAll(() => LoginScreen());
          } else {
            setState(() => index = i);
          }
        },
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey.shade600,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list_alt_rounded), label: "Rides"),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.logout_rounded), label: "Logout"),
        ],
      ),
    );
  }

  // --- Rides List Widget ---
  Widget _rides() {
    return Obx(() {
      if (rideCtrl.rides.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.directions_bus_filled, size: 60, color: Colors.grey.shade400),
              const SizedBox(height: 10),
              Text(
                "No rides available",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rideCtrl.rides.length,
        itemBuilder: (context, i) {
          final r = rideCtrl.rides[i];
          final available = r.totalSeats - r.bookedSeats;

          final bool isFull = available == 0;
          final Color seatStatusColor = isFull ? Colors.red.shade700 : Colors.green.shade600;
          final Color cardColor = isFull ? Colors.grey.shade100 : Colors.white; // Highlight change

          // The onTap logic is complex enough to merit its own function or conditional builder, 
          // but we will use an InkWell wrapped in a Material widget for the same effect.
          Widget rideContent = Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // --- Icon (Left) ---
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    // Fixed deprecated withOpacity by using withAlpha
                    color: isFull ? Colors.grey.shade300 : primaryColor.withAlpha(25), 
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.directions_bus, 
                    color: isFull ? Colors.grey.shade600 : primaryColor, 
                    size: 28
                  ),
                ),
                
                const SizedBox(width: 16),

                // --- Ride Details (Center) ---
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Route Title
                      Text(
                        "${r.from} → ${r.to}",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          color: isFull ? Colors.grey.shade700 : const Color(0xff1f2937),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 6),

                      // Available Seats Info
                      Row(
                        children: [
                          Icon(
                            Icons.event_seat_rounded,
                            size: 18,
                            color: seatStatusColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isFull ? "FULL - Unavailable" : "Seats: $available available",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: seatStatusColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 16),

                // --- Action Button (Right) ---
                ElevatedButton(
                  onPressed: isFull ? null : () => rideCtrl.bookSeat(i),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    backgroundColor: primaryColor,
                    disabledBackgroundColor: Colors.grey.shade300,
                    foregroundColor: isFull ? Colors.grey.shade500 : Colors.white,
                  ),
                  child: Text(
                    isFull ? "Full" : "Book",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          );

          return Card(
            elevation: 4, 
            color: cardColor, // Conditional card color
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              // Optional: Add a subtle border for full rides
              side: isFull ? BorderSide(color: Colors.grey.shade300, width: 1) : BorderSide.none, 
            ),
            child: isFull 
              ? rideContent // If full, just show the content (no tap effect)
              : InkWell( // If available, wrap content in InkWell for tap/ripple effect
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RideDetailsScreen(ride: r),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: rideContent,
                ),
          );
        },
      );
    });
  }
}