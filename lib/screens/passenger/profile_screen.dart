import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';

class PassengerProfile extends StatefulWidget {
  const PassengerProfile({super.key});

  @override
  State<PassengerProfile> createState() => _PassengerProfileState();
}

class _PassengerProfileState extends State<PassengerProfile> {
  static const Color primaryColor = Color(0xff4f46e5);
  final AuthController authCtrl = Get.find<AuthController>();

  late TextEditingController nameCtrl;
  final TextEditingController currentPassCtrl =
      TextEditingController(); // Start empty
  final TextEditingController newPassCtrl =
      TextEditingController(); // Start empty
  final TextEditingController confirmPassCtrl =
      TextEditingController(); // Start empty

  @override
  void initState() {
    super.initState();
    // ✅ Pre-fill only the name
    nameCtrl = TextEditingController(
      text: authCtrl.currentUser?.username ?? "",
    );
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    currentPassCtrl.dispose();
    newPassCtrl.dispose();
    confirmPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fb),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Profile Settings",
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
          children: [
            const SizedBox(height: 20),

            // --- ✅ H2 HEADER: Hi [User] ---
            GetBuilder<AuthController>(
              builder: (ctrl) {
                return Text(
                  "Hi, ${ctrl.currentUser?.username ?? "User"}!",
                  style: const TextStyle(
                    fontSize: 28, // H2 size
                    fontWeight: FontWeight.bold,
                    color: Color(0xff1f2937),
                  ),
                );
              },
            ),

            const SizedBox(height: 10),
            const Text(
              "Update your information below",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 30),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Name Field (Pre-filled) ---
                    _label("Full Name / Username"),
                    TextField(
                      controller: nameCtrl,
                      decoration: _inputDecoration(Icons.person),
                    ),
                    const SizedBox(height: 20),

                    const Divider(),
                    const SizedBox(height: 10),

                    // --- Current Password (Required) ---
                    _label("Current Password (Required to Save)"),
                    TextField(
                      controller: currentPassCtrl,
                      obscureText: true, // Hides text while typing
                      decoration: _inputDecoration(Icons.lock_outline),
                    ),
                    const SizedBox(height: 20),

                    // --- New Password Section ---
                    Text(
                      "Change Password (Optional)",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 10),

                    _label("New Password"),
                    TextField(
                      controller: newPassCtrl,
                      obscureText: true,
                      decoration: _inputDecoration(Icons.lock),
                    ),
                    const SizedBox(height: 10),

                    _label("Confirm New Password"),
                    TextField(
                      controller: confirmPassCtrl,
                      obscureText: true,
                      decoration: _inputDecoration(Icons.lock_reset),
                    ),
                    const SizedBox(height: 30),

                    // --- Save Button ---
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _onSave,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          "Save Changes",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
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

  void _onSave() {
    // 1. Validation: Current Password is REQUIRED
    if (currentPassCtrl.text.isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter your current password to save changes.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // 2. Validation: New Passwords must match (if entered)
    if (newPassCtrl.text.isNotEmpty) {
      if (newPassCtrl.text != confirmPassCtrl.text) {
        Get.snackbar(
          "Error",
          "New passwords do not match!",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
    }

    // 3. Call Controller
    String? error = authCtrl.updateProfile(
      currentPasswordInput: currentPassCtrl.text,
      newUsername: nameCtrl.text.trim(),
      newPassword: newPassCtrl.text.isNotEmpty ? newPassCtrl.text : null,
    );

    if (error == null) {
      Get.snackbar(
        "Success",
        "Profile Updated Successfully!",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Clear password fields after success
      currentPassCtrl.clear();
      newPassCtrl.clear();
      confirmPassCtrl.clear();
    } else {
      Get.snackbar(
        "Failed",
        error,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // --- Helper Widgets for Styling ---
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.black54,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: primaryColor),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
    );
  }
}
