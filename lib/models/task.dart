// this file contains the Task data model
// simple model for a single task
class Task {
  String title; // name of the task
  String time; // what time to do it
  bool isDone; // whether its completed or not

  Task({required this.title, required this.time, this.isDone = false});

  // convert to json for saving
  Map<String, dynamic> toJson() => {
        "title": title,
        "time": time,
        "isDone": isDone,
      };

  // create task from saved json
  factory Task.fromJson(Map<String, dynamic> json) => Task(
        title: json["title"],
        time: json["time"],
        isDone: json["isDone"] ?? false,
      );
}