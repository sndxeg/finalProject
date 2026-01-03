import 'package:get/get.dart';
import '../services/hive_service.dart';
import '../models/user_model.dart';

class AuthController extends GetxController {
  var role = ''.obs;
  UserModel? currentUser;

  // Login Logic
  bool login(String username, String password) {
    final user = HiveService.usersBox.get(username);

    if (user != null && user['password'] == password) {
      role.value = user['role'];
      currentUser = UserModel(
        username: username,
        password: password,
        role: user['role'],
      );
      update();
      return true;
    }
    return false;
  }

  // Register Logic
  void register(String username, String password, String role) {
    HiveService.usersBox.put(username, {'password': password, 'role': role});
  }

  // ✅ UPDATED: Secure Profile Update
  // Returns a String? (null if success, error message if failed)
  String? updateProfile({
    required String currentPasswordInput,
    required String newUsername,
    String? newPassword,
  }) {
    if (currentUser == null) return "No user logged in";

    // 1. Verify Current Password
    if (currentPasswordInput != currentUser!.password) {
      return "Current password is incorrect!";
    }

    String oldUsername = currentUser!.username;
    String currentRole = currentUser!.role;

    // Determine the final password to save
    // If newPassword is provided and not empty, use it. Otherwise keep old one.
    String finalPassword = (newPassword != null && newPassword.isNotEmpty)
        ? newPassword
        : currentUser!.password;

    // 2. Handle Username Change
    if (newUsername != oldUsername) {
      if (HiveService.usersBox.containsKey(newUsername)) {
        return "Username already taken!";
      }
      // Delete old record
      HiveService.usersBox.delete(oldUsername);
    }

    // 3. Save to Database
    HiveService.usersBox.put(newUsername, {
      'password': finalPassword,
      'role': currentRole,
    });

    // 4. Update Local User
    currentUser = UserModel(
      username: newUsername,
      password: finalPassword,
      role: currentRole,
    );

    update(); // Refresh UI
    return null; // Success
  }

  void logout() {
    role.value = '';
    currentUser = null;
  }
}
