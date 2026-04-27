import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/habit.dart';

// this page shows all habits and lets user add, delete and track them
class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  // list to store all habits
  List<Habit> habits = [];

  @override
  void initState() {
    super.initState();
    // load saved habits when page opens
    load();
  }

  // load habits from shared preferences
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final data = p.getString("habits");
    if (data != null) {
      habits = (jsonDecode(data) as List).map((e) => Habit.fromJson(e)).toList();
    }
    setState(() {});
  }

  // save habits to shared preferences
  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    p.setString("habits", jsonEncode(habits.map((e) => e.toJson()).toList()));
  }

  // mark habit as done or undo it for today
  void toggleHabit(int i) {
    // get todays date as a string like 2024-01-15
    String today = DateTime.now().toIso8601String().substring(0, 10);
    setState(() {
      if (habits[i].done.contains(today)) {
        // if already done today then undo it
        habits[i].done.remove(today);
        habits[i].completedDays--;
      } else {
        // mark as done today
        habits[i].done.add(today);
        habits[i].completedDays++;
      }
    });
    save();
  }

  // remove a habit from the list
  void deleteHabit(int i) {
    setState(() => habits.removeAt(i));
    save();
  }

  // add a new habit to the list
  void addHabit(String name, int target, String reward) {
    setState(() => habits.add(Habit(name: name, target: target, reward: reward)));
    save();
  }

  @override
  Widget build(BuildContext context) {
    // get todays date to check which habits are done
    String today = DateTime.now().toIso8601String().substring(0, 10);

    return Scaffold(
      appBar: AppBar(title: const Text("Habits Tracker")),
      // show empty state if no habits yet
      body: habits.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.self_improvement, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text("No habits yet",
                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                  const Text("Tap + to add your first habit",
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: habits.length,
              itemBuilder: (c, i) {
                // check if habit is done today
                bool doneToday = habits[i].done.contains(today);

                // calculate progress percentage for the progress bar
                double progress = habits[i].target > 0
                    ? habits[i].completedDays / habits[i].target
                    : 0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // habit name
                            Expanded(
                              child: Text(
                                habits[i].name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // toggle button changes icon when done
                            IconButton(
                              tooltip: "Mark habit as done",
                              icon: Icon(
                                doneToday
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: doneToday
                                    ? const Color(0xFF6C63FF)
                                    : Colors.grey,
                                size: 28,
                              ),
                              onPressed: () => toggleHabit(i),
                            ),
                            // delete button
                            IconButton(
                              tooltip: "Delete habit",
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => deleteHabit(i),
                            ),
                          ],
                        ),
                        // show the reward text
                        Text(
                          "Reward: ${habits[i].reward}",
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        // progress bar row
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                // progress bar showing how close to target
                                child: LinearProgressIndicator(
                                  value: progress.clamp(0.0, 1.0),
                                  minHeight: 8,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: const AlwaysStoppedAnimation(
                                      Color(0xFF6C63FF)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // show days completed out of target
                            Text(
                              "${habits[i].completedDays}/${habits[i].target} days",
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      // floating button to add new habit
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // temp variables to store dialog input
          String name = "";
          String target = "";
          String reward = "";

          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Add Habit"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // habit name input
                  TextField(
                    decoration: const InputDecoration(labelText: "Habit name"),
                    onChanged: (v) => name = v,
                  ),
                  const SizedBox(height: 12),
                  // target days input
                  TextField(
                    decoration: const InputDecoration(labelText: "Target days"),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => target = v,
                  ),
                  const SizedBox(height: 12),
                  // reward input
                  TextField(
                    decoration: const InputDecoration(labelText: "Reward"),
                    onChanged: (v) => reward = v,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    // only add if name and target are not empty
                    if (name.isNotEmpty && target.isNotEmpty) {
                      addHabit(name, int.parse(target), reward);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Add"),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Habit"),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
    );
  }
}