import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui'; // Required for FontFeature
import '../../models/ride_model.dart';

class RideDetailsScreen extends StatefulWidget {
  final Ride ride;

  const RideDetailsScreen({super.key, required this.ride});

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
  late Duration remainingTime;
  Timer? timer;

  static const Color primaryColor = Color(0xff4f46e5);

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  // ✅ NEW TIMER LOGIC
  void _startTimer() {
    // 1. Calculate initial difference immediately so UI doesn't jump
    final now = DateTime.now();
    final difference = widget.ride.time.difference(now);

    if (difference.isNegative) {
      remainingTime = Duration.zero;
    } else {
      remainingTime = difference;
    }

    // 2. Update every second based on Real Time (not just subtracting 1)
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      setState(() {
        final currentDiff = widget.ride.time.difference(DateTime.now());

        if (currentDiff.isNegative) {
          remainingTime = Duration.zero;
          timer?.cancel();
        } else {
          remainingTime = currentDiff;
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String formatDuration(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$hours:$minutes:$seconds";
  }

  String formatDateTime(DateTime dt) {
    return "${dt.day}/${dt.month}/${dt.year}  "
        "${dt.hour.toString().padLeft(2, '0')}:"
        "${dt.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Ride Details",
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timer Card
            _CountdownDisplay(
              remainingTime: remainingTime,
              formatDuration: formatDuration,
            ),

            const SizedBox(height: 16),

            // Route Visualizer
            _RouteCard(ride: widget.ride),

            const SizedBox(height: 16),

            // Info Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  children: [
                    _infoRow(
                      icon: Icons.person_rounded,
                      label: "Driver",
                      value: widget.ride.driverName,
                    ),
                    _infoRow(
                      icon: Icons.directions_bus_filled_rounded,
                      label: "Vehicle",
                      value: widget.ride.vehicle,
                    ),
                    _infoRow(
                      icon: Icons.access_time_rounded,
                      label: "Departure Time",
                      value: formatDateTime(widget.ride.time),
                    ),
                    _infoRow(
                      icon: Icons.event_seat_rounded,
                      label: "Seats Status",
                      value:
                          "${widget.ride.bookedSeats}/${widget.ride.totalSeats} Booked",
                      valueColor:
                          widget.ride.bookedSeats < widget.ride.totalSeats
                          ? Colors.green.shade600
                          : Colors.red.shade600,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 22),
          const SizedBox(width: 12),
          Text(
            "$label:",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Color(0xff1f2937),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: valueColor ?? Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- WIDGETS --------------------

class _CountdownDisplay extends StatelessWidget {
  final Duration remainingTime;
  final String Function(Duration) formatDuration;

  const _CountdownDisplay({
    required this.remainingTime,
    required this.formatDuration,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasStarted = remainingTime == Duration.zero;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: _RideDetailsScreenState.primaryColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            Text(
              hasStarted ? "RIDE HAS STARTED!" : "DEPARTURE IN",
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasStarted ? "Enjoy Your Trip" : formatDuration(remainingTime),
              style: TextStyle(
                color: Colors.white,
                fontSize: hasStarted ? 24 : 36,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  final Ride ride;

  const _RouteCard({required this.ride});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RouteStop(
              location: ride.from,
              label: "Departure",
              icon: Icons.my_location_rounded,
              color: Colors.green.shade600,
            ),
            if (ride.stop != "None") _verticalDivider(),
            if (ride.stop != "None")
              _RouteStop(
                location: ride.stop,
                label: "Stop",
                icon: Icons.fiber_manual_record,
                color: Colors.blue.shade600,
              ),
            _verticalDivider(),
            _RouteStop(
              location: ride.to,
              label: "Destination",
              icon: Icons.flag_rounded,
              color: Colors.red.shade600,
            ),
          ],
        ),
      ),
    );
  }

  Widget _verticalDivider() {
    return const Padding(
      padding: EdgeInsets.only(left: 8),
      child: SizedBox(
        height: 20,
        child: VerticalDivider(color: Colors.grey, thickness: 2),
      ),
    );
  }
}

class _RouteStop extends StatelessWidget {
  final String location;
  final String label;
  final IconData icon;
  final Color color;

  const _RouteStop({
    required this.location,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                location,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: label == "Departure" || label == "Destination"
                      ? FontWeight.w600
                      : FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
