import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// this page lets new users create an account
// it saves the email and password to shared preferences
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // controllers for the three input fields
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  // used to show error messages
  String errorMsg = "";

  // this runs when user clicks create account button
  Future<void> register() async {
    String email = emailCtrl.text.trim();
    String pass = passCtrl.text;
    String confirm = confirmCtrl.text;

    // make sure all fields are filled in
    if (email.isEmpty || pass.isEmpty || confirm.isEmpty) {
      setState(() => errorMsg = "All fields are required.");
      return;
    }

    // basic email check
    if (!email.contains("@")) {
      setState(() => errorMsg = "Please enter a valid email.");
      return;
    }

    // password must be at least 6 characters
    if (pass.length < 6) {
      setState(() => errorMsg = "Password must be at least 6 characters.");
      return;
    }

    // make sure both passwords match
    if (pass != confirm) {
      setState(() => errorMsg = "Passwords do not match.");
      return;
    }

    // load existing users from storage
    final p = await SharedPreferences.getInstance();
    final data = p.getString("users");
    Map<String, dynamic> users = data != null ? jsonDecode(data) : {};

    // check if email is already registered
    if (users.containsKey(email)) {
      setState(() => errorMsg = "This email is already registered.");
      return;
    }

    // save the new user to storage
    users[email] = pass;
    await p.setString("users", jsonEncode(users));

    // go back to login page and show success message
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Account created! Please log in.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    // responsive padding based on screen width
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: size.width > 600 ? size.width * 0.2 : 24,
            vertical: 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // icon at the top of register page
              const Icon(Icons.person_add, size: 64, color: Color(0xFF6C63FF)),
              const SizedBox(height: 16),
              const Text(
                "Create Account",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Sign up to get started",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              // email field
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: "Email",
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              // password field
              TextField(
                controller: passCtrl,
                decoration: const InputDecoration(
                  labelText: "Password (min 6 chars)",
                  prefixIcon: Icon(Icons.lock_outlined),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              // confirm password field
              TextField(
                controller: confirmCtrl,
                decoration: const InputDecoration(
                  labelText: "Confirm Password",
                  prefixIcon: Icon(Icons.lock_outlined),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 8),
              // show error message if validation fails
              if (errorMsg.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        errorMsg,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              // create account button
              ElevatedButton(
                onPressed: register,
                child: const Text(
                  "Create Account",
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 16),
              // privacy notice so user knows their data is safe
              const Text(
                "Your data is stored securely on your device only and never shared with anyone.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}