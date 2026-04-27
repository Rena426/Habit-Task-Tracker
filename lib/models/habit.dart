// this file contains the Habit data model
// it stores all the info about one habit
class Habit {
  String name;
  int target; // how many days the user wants to complete this habit
  String reward; // what the user gets when they complete it
  int completedDays; // how many days they have done it so far
  List<String> done; // list of dates when habit was completed

  Habit({
    required this.name,
    required this.target,
    required this.reward,
    this.completedDays = 0,
    List<String>? done,
  }) : done = done ?? [];

  // convert habit to json so we can save it
  Map<String, dynamic> toJson() => {
        "name": name,
        "target": target,
        "reward": reward,
        "completedDays": completedDays,
        "done": done,
      };

  // create a habit from saved json data
  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        name: json["name"],
        target: json["target"],
        reward: json["reward"] ?? "",
        completedDays: json["completedDays"] ?? 0,
        done: List<String>.from(json["done"] ?? []),
      );
}