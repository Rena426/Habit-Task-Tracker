# Habit & Task Tracker App

A Flutter web app to help users track daily habits and weekly tasks.
Built with Flutter and Material Design 3.

## How to Run the App

### Requirements
- Flutter SDK installed on your computer
- Google Chrome browser
- VS Code

### Steps to Run

1. Download or clone the project to your computer

2. Open the project folder in VS Code

3. Install all dependencies by running:
flutter pub get

4. Run the app on Chrome:
flutter run -d chrome

## Features

- User registration and login with email and password
- Habits tracker with progress bar and daily tracking
- Rewards system for completing habits
- Weekly tasks organized by each day of the week
- Task completion with strikethrough text
- Daily reminder at 9am
- Auto reset of tasks every new week
- Data saved locally on the device
- Responsive layout works on different screen sizes
- Material Design 3 UI with purple color theme
- Empty state screens when no data exists
- Logout functionality

## App Structure

lib/
  models/
    habit.dart         - Habit data model
    task.dart          - Task data model
  screens/
    login_page.dart    - User login screen
    register_page.dart - User registration screen
    dashboard_page.dart- Main dashboard screen
    habits_page.dart   - Habits tracking screen
    tasks_page.dart    - Weekly tasks screen
  services/
    reminder_service.dart - Reminder service
  main.dart            - App entry point and theme

## Screens

1. Login Page - user login with email and password
2. Register Page - create a new account
3. Dashboard - main screen with navigation cards
4. Habits Page - add track and delete daily habits
5. Tasks Page - manage weekly tasks by day

## Architecture

The app follows a clean folder structure separating
models screens and services. Data is stored locally
using SharedPreferences and converted to JSON format
for saving and loading. The UI follows Material Design
3 guidelines with a responsive layout that adapts to
different screen sizes using MediaQuery.

## Dependencies

- shared_preferences - local data storage

## Note

This is the web version of the app. Push notifications
and secure storage are not supported on web. The full
Android version includes these features.

## AI Disclosure

I used two AI tools to help with different parts
of this project:

### ChatGPT
- Helped with writing and fixing parts of the code
- Helped fix bugs like the time picker dialog
- Helped with data saving and loading logic
- Explained Flutter concepts during development

### Claude AI by Anthropic
- Helped with the UI design and layout
- Suggested Material Design 3 theme and colors
- Helped improve the look of each screen
- Suggested responsive layout improvements

All code and UI was reviewed and understood by me
before being used in the project. The app idea and
final decisions were my own.