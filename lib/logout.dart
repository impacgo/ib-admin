import 'package:IBadmin/bussiness/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:IBadmin/loginscreen.dart';
import 'package:IBadmin/shared_preferences.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const LogoutDialog(),
    );
  }
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      title: const Text(
        "Confirm Logout",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: const Text("Are you sure you want to log out?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "Cancel",
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton.icon(
          icon: const Icon(Icons.logout, size: 18),
          label: const Text("Logout"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            Navigator.pop(context); // Close dialog
            await SharedPrefService.logout();
            await NotificationService.removeAdminFcmToken(); // Clear local data

            // Navigate back to login screen
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
              (route) => false,
            );
          },
        ),
      ],
    );
  }
}
