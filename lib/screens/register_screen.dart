import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});

  final AuthController auth = Get.find();
  final username = TextEditingController();
  final password = TextEditingController();
  final role = 'driver'.obs;

  final _formKey = GlobalKey<FormState>(); // ✅ Validation form key

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey, // ✅ attach form key
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: username,
                decoration: const InputDecoration(
                  labelText: "Username",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return "Username is required";
                  }
                  if (v.length < 3) {
                    return "Username must be at least 3 characters";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return "Password is required";
                  }
                  if (v.length < 6) {
                    return "Password must be at least 6 characters";
                  }
                  if (!v.contains(RegExp(r'[0-9]'))) {
                    return "Password must contain at least one number";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Obx(() => DropdownButton<String>(
                    value: role.value,
                    items: const [
                      DropdownMenuItem(value: 'driver', child: Text("Driver")),
                      DropdownMenuItem(
                          value: 'passenger', child: Text("Passenger")),
                    ],
                    onChanged: (v) => role.value = v!,
                  )),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  // ✅ Validate first
                  if (!_formKey.currentState!.validate()) {
                    Get.snackbar("Error", "Please fix the form errors");
                    return;
                  }

                  auth.register(username.text.trim(),
                      password.text.trim(), role.value);

                  Get.back();
                },
                child: const Text("Register"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
