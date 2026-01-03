import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/ride_controller.dart';
import '../../controllers/auth_controller.dart';

class AddRideScreen extends StatefulWidget {
  const AddRideScreen({super.key});

  @override
  State<AddRideScreen> createState() => _AddRideScreenState();
}

class _AddRideScreenState extends State<AddRideScreen> {
  final RideController rideCtrl = Get.find<RideController>();
  final AuthController authCtrl = Get.find<AuthController>();

  String from = "Slemani";
  String stop = "None";
  String to = "Hawler";
  String vehicle = "Taxi";
  int seats = 1;

  // ✅ No more manual "remainingHours" text input
  DateTime? selectedTime;

  final cities = [
    "Slemani",
    "Hawler",
    "Dukan",
    "Bazyan",
    "Tasllwja",
    "Piramagrwn",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Add Ride",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Card(
              elevation: 2.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _dropdown("From", from, cities, (v) => from = v),
                    const SizedBox(height: 12),
                    _dropdown("Stop Point", stop, [
                      "None",
                      ...cities,
                    ], (v) => stop = v),
                    const SizedBox(height: 12),
                    _dropdown("To", to, cities, (v) => to = v),
                    const SizedBox(height: 12),
                    _dropdown("Vehicle", vehicle, [
                      "Taxi",
                      "Bus",
                      "Mini Bus",
                    ], (v) => vehicle = v),
                    const SizedBox(height: 12),
                    TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Total Seats",
                        prefixIcon: const Icon(Icons.event_seat_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (v) => seats = int.tryParse(v) ?? 1,
                    ),
                    const SizedBox(height: 20),

                    // ✅ DATE & TIME PICKER (The only way to set time now)
                    ElevatedButton(
                      onPressed: () async {
                        // 1. Pick Date
                        final DateTime? date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                        );
                        if (date == null) return;

                        // 2. Pick Time
                        if (!mounted) return;
                        final TimeOfDay? time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time == null) return;

                        // 3. Combine and Save
                        setState(() {
                          selectedTime = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          );
                        });

                        Get.snackbar(
                          "Time Selected",
                          "Ride set for ${time.format(context)}",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.black54,
                          colorText: Colors.white,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: const Color(0xff2563eb),
                      ),
                      // Dynamic Button Text
                      child: Text(
                        selectedTime == null
                            ? "Select Date & Time"
                            : "Selected: ${_formatDateTime(selectedTime!)}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    // Optional: Small hint text showing the calculation
                    if (selectedTime != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          "Starts in: ${_calculateHours(selectedTime!).toStringAsFixed(1)} hours",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ✅ ADD RIDE BUTTON (With Auto-Calculation)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final user = authCtrl.currentUser;
                  if (user == null || user.role != "driver") {
                    Get.snackbar("Error", "Only drivers can add rides");
                    return;
                  }

                  // 1. Check if Date/Time is picked
                  if (selectedTime == null) {
                    Get.snackbar("Required", "Please select a Date and Time");
                    return;
                  }

                  // 2. Validate Time (Cannot be in the past)
                  if (selectedTime!.isBefore(DateTime.now())) {
                    Get.snackbar(
                      "Error",
                      "You cannot select a time in the past!",
                    );
                    return;
                  }

                  // 3. ✅ AUTO-CALCULATE Remaining Hours
                  // Logic: (Target Time - Now) in minutes, divided by 60
                  final difference = selectedTime!.difference(DateTime.now());
                  final double calculatedHours = difference.inMinutes / 60.0;

                  // 4. Send to Controller
                  rideCtrl.addRide(
                    from: from,
                    stop: stop,
                    to: to,
                    vehicle: vehicle,
                    time: selectedTime!, // The real truth
                    totalSeats: seats,
                    remainingHours:
                        calculatedHours, // The auto-calculated value
                    driverName: user.username,
                  );

                  Get.back();
                  Get.snackbar("Success", "Ride Added Successfully");
                },
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  backgroundColor: const Color(0xff22c55e),
                ),
                child: const Text("Add Ride", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper to calculate hours for display
  double _calculateHours(DateTime target) {
    final diff = target.difference(DateTime.now());
    if (diff.isNegative) return 0.0;
    return diff.inMinutes / 60.0;
  }

  // Helper to format date/time string
  String _formatDateTime(DateTime dt) {
    return "${dt.day}/${dt.month} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> items,
    Function(String) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) => onChanged(v!),
    );
  }
}
