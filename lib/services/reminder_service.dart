import 'dart:async';
import 'package:flutter/material.dart';

// this service checks the time every minute
// and shows a reminder at 9am every day
class ReminderService {
  static Timer? _timer;

  // start the timer when dashboard loads
  static void start(BuildContext context) {
    // cancel any existing timer first to avoid duplicates
    _timer?.cancel();

    // check every minute if its time to show reminder
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      final now = DateTime.now();

      // show reminder at exactly 9:00 AM
      if (now.hour == 9 && now.minute == 0) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Reminder"),
            content: const Text("Complete your habits & tasks today!"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    });
  }
}