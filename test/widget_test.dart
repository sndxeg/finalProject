// widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:sharazwr_terminal/screens/driver/add_ride_screen.dart';
import 'package:sharazwr_terminal/controllers/auth_controller.dart';
import 'package:sharazwr_terminal/controllers/ride_controller.dart';

void main() {
  setUp(() {
    // Register controllers before each test
    Get.put(AuthController(), permanent: true);
    Get.put(RideController(), permanent: true);

    // Mock a logged-in driver user
    final authCtrl = Get.find<AuthController>();
    authCtrl.role.value = "driver"; // Pretend current user is driver
  });

  tearDown(() {
    // Clean up controllers after each test
    Get.delete<AuthController>();
    Get.delete<RideController>();
  });

  testWidgets('AddRideScreen UI loads and allows adding a ride', (
    WidgetTester tester,
  ) async {
    // Build the AddRideScreen as the home for this test
    await tester.pumpWidget(const GetMaterialApp(home: AddRideScreen()));

    // Check that key dropdowns exist
    expect(find.text('From'), findsOneWidget);
    expect(find.text('Stop Point'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);

    // Enter total seats
    await tester.enterText(find.byType(TextField).first, '4');

    // Enter remaining hours
    await tester.enterText(find.byType(TextField).at(1), '2');

    // Tap "Add Ride" button
    await tester.tap(find.text('Add Ride'));
    await tester.pump();

    // Verify snackbar shows success
    expect(find.text('Ride Added'), findsOneWidget);
  });
}
