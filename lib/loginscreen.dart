import 'dart:convert';
import 'package:IBadmin/bussiness/commonbaseurl.dart';
import 'package:IBadmin/bussiness/notification_service.dart';
import 'package:IBadmin/main_screen.dart';
import 'package:IBadmin/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
Future<void> _login() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => _loading = true);

  try {
    final response = await http.post(
      Uri.parse("${base.baseUrl}/api/admin/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": _email.text.trim(),
        "password": _password.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      // ✅ 1️⃣ Extract token & user
      final token = data["token"];
      final user = data["user"];

      // ✅ 2️⃣ SAVE LOGIN DATA FIRST (CRITICAL)
      await SharedPrefService.saveLoginData(
        token: token,
        role: user["role"],
        name: user["name"],
        email: user["email"],
        user_id: user["user_id"],
      );

      // ✅ 3️⃣ NOW send FCM token to backend
      final fcmToken = await SharedPrefService.getFcmToken();
      if (fcmToken != null) {
        await NotificationService.sendTokenAfterLogin(fcmToken);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Welcome ${user["name"]}!")),
      );

      // ✅ 4️⃣ Navigate
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data["error"] ?? "Login failed"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  } finally {
    setState(() => _loading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Admin / Support Login",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 30),
                    TextFormField(
                      controller: _email,
                      decoration: InputDecoration(
                        labelText: "Email",
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => v == null || !v.contains("@")
                          ? "Enter a valid email"
                          : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _loading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "LOGIN",
                              style: TextStyle(fontSize: 18),
                            ),
                    ),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: () {
                        _email.clear();
                        _password.clear();
                      },
                      child: const Text(
                        "Clear Fields",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
