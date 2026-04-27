import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task.dart';

// this page shows tasks organized by day of the week
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  // map to store tasks for each day of the week
  Map<String, List<Task>> weekly = {
    "Monday": [],
    "Tuesday": [],
    "Wednesday": [],
    "Thursday": [],
    "Friday": [],
    "Saturday": [],
    "Sunday": [],
  };

  @override
  void initState() {
    super.initState();
    // check if its a new week and reset if needed
    resetIfNewWeek();
    // load saved tasks
    load();
  }

  // reset all tasks if the week has changed
  Future<void> resetIfNewWeek() async {
    final p = await SharedPreferences.getInstance();
    String? lastWeek = p.getString("lastWeek");

    // get the actual week number of the year
    int weekNumber = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays ~/ 7;

    // save as year-weeknumber like "2024-3"
    String currentWeek = "${DateTime.now().year}-$weekNumber";

    if (lastWeek != currentWeek) {
      // only resets when actual new week starts
      weekly.updateAll((key, value) => []);
      await p.setString("lastWeek", currentWeek);
    }
  }

  // save all tasks to storage
  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    p.setString("tasks", jsonEncode(weekly));
  }

  // load tasks from storage
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final data = p.getString("tasks");
    if (data != null) {
      Map decoded = jsonDecode(data);
      weekly = decoded.map((k, v) =>
          MapEntry(k, (v as List).map((e) => Task.fromJson(e)).toList()));
    }
    setState(() {});
  }

  // mark task as done or not done
  void toggleTask(String day, int index) {
    setState(() => weekly[day]![index].isDone = !weekly[day]![index].isDone);
    save();
  }

  // delete a task from a specific day
  void deleteTask(String day, int index) {
    setState(() => weekly[day]!.removeAt(index));
    save();
  }

  // add a new task to a specific day
  void addTask(String day, String title, String time) {
    setState(() => weekly[day]!.add(Task(title: title, time: time)));
    save();
  }

  // show the add task dialog for a specific day
  // i made this a separate function to keep the build method clean
  void _showAddTaskDialog(BuildContext context, String day) {
    String title = "";
    String time = "";

    showDialog(
      context: context,
      // using StatefulBuilder so the dialog can update itself
      // this fixes the bug where the time picker didnt refresh the button text
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text("Add Task — $day"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // task name input
              TextField(
                decoration: const InputDecoration(
                  labelText: "Task name",
                  prefixIcon: Icon(Icons.task_alt),
                ),
                onChanged: (v) => title = v,
              ),
              const SizedBox(height: 12),
              // time picker button
              OutlinedButton.icon(
                icon: const Icon(Icons.access_time),
                label: Text(time.isEmpty ? "Pick Time" : "Time: $time"),
                onPressed: () async {
                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) {
                    // update dialog state to show selected time
                    setDialogState(() {
                      time = picked.format(context);
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                // only add task if title is not empty
                if (title.isNotEmpty) {
                  addTask(day, title, time);
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text("Add"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Weekly Tasks")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        // loop through each day and create an expansion tile
        children: weekly.keys.map((day) {
          int total = weekly[day]!.length;
          // count how many tasks are done for this day
          int done = weekly[day]!.where((t) => t.isDone).length;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              title: Text(
                day,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              // show task completion count as subtitle
              subtitle: total > 0
                  ? Text("$done/$total completed",
                      style: const TextStyle(fontSize: 12, color: Colors.grey))
                  : const Text("No tasks",
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
              children: [
                // list all tasks for this day
                ...weekly[day]!.asMap().entries.map((e) {
                  int i = e.key;
                  Task t = e.value;
                  return ListTile(
                    // checkbox to mark task as done
                    leading: Checkbox(
                      value: t.isDone,
                      activeColor: const Color(0xFF6C63FF),
                      onChanged: (_) => toggleTask(day, i),
                    ),
                    // strikethrough text when task is done
                    title: Text(
                      t.title,
                      style: TextStyle(
                        decoration:
                            t.isDone ? TextDecoration.lineThrough : null,
                        color: t.isDone ? Colors.grey : null,
                      ),
                    ),
                    // show time if it was set
                    subtitle: t.time.isNotEmpty
                        ? Text("Time: ${t.time}",
                            style: const TextStyle(fontSize: 12))
                        : null,
                    trailing: IconButton(
                      tooltip: "Delete task",
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => deleteTask(day, i),
                    ),
                  );
                }),
                // add task button at the bottom of each day
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text("Add Task"),
                    onPressed: () => _showAddTaskDialog(context, day),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF6C63FF),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}