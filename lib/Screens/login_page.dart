import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dashboard_page.dart';
import 'register_page.dart';

// this page handles user login
// it checks if the email and password match what is saved
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // controllers to get the text from the input fields
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  // used to show error messages to the user
  String errorMsg = "";

  // used to show a loading spinner while checking the login
  bool isLoading = false;

  // this function runs when the user clicks the login button
  Future<void> login() async {
    // show loading spinner
    setState(() => isLoading = true);

    // get the saved users data from storage
    final p = await SharedPreferences.getInstance();
    final data = p.getString("users");

    // if no accounts exist yet show an error
    if (data == null) {
      setState(() {
        errorMsg = "No accounts found. Please register first.";
        isLoading = false;
      });
      return;
    }

    // convert the saved data from json to a map
    Map<String, dynamic> users = jsonDecode(data);
    String email = emailCtrl.text.trim();
    String pass = passCtrl.text;

    // check if the email exists in saved users
    if (!users.containsKey(email)) {
      setState(() {
        errorMsg = "Email not found.";
        isLoading = false;
      });
      return;
    }

    // check if the password matches
    if (users[email] != pass) {
      setState(() {
        errorMsg = "Wrong password.";
        isLoading = false;
      });
      return;
    }

    // if everything is correct go to the dashboard
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // get screen size to make the layout responsive
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          // if the screen is wide like a tablet use more padding
          padding: EdgeInsets.symmetric(
            horizontal: size.width > 600 ? size.width * 0.2 : 24,
            vertical: 40,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              // app icon at the top
              const Icon(Icons.track_changes, size: 64, color: Color(0xFF6C63FF)),
              const SizedBox(height: 16),
              // welcome text
              const Text(
                "Welcome back!",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Login to continue",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              // email input field
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: "Email",
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              // password input field text is hidden
              TextField(
                controller: passCtrl,
                decoration: const InputDecoration(
                  labelText: "Password",
                  prefixIcon: Icon(Icons.lock_outlined),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 8),
              // only show error message if there is one
              if (errorMsg.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Text(errorMsg, style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              // show spinner while loading otherwise show login button
              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: login,
                      child: const Text("Login", style: TextStyle(fontSize: 16)),
                    ),
              const SizedBox(height: 16),
              // button to go to register page
              Center(
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterPage()),
                  ),
                  child: const Text("Don't have an account? Register"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}