# Habit & Task Tracker App

A Flutter app to help users track daily habits and weekly tasks.



## Features

- User registration and login with email and password
- Habits tracker with progress bar and rewards
- Weekly tasks organized by day
- Daily reminder at 9am
- Data saved locally on the device

## App Structure

lib/
  models/         - data models for Habit and Task
  screens/        - all app screens and pages
  services/       - reminder service
  main.dart       - app entry point and theme

## Screens

1. Login Page - user login with email and password
2. Register Page - create a new account
3. Dashboard - main screen with navigation cards
4. Habits Page - add and track daily habits
5. Tasks Page - manage weekly tasks by day

## Architecture

The app follows a clean folder structure separating
models, screens and services. Data is stored locally
using SharedPreferences and converted to JSON format
for saving and loading. 
guidelines with a responsive layout that works on
both phones and tablets.

## AI Disclosure

I used Claude AI by Anthropic to assist with parts
of this project. Specifically it helped with:
- Fixing bugs in the code like the time picker dialog
- Improving the UI design and theme setup
- Suggesting the folder structure organization

All code was reviewed and understood by me before
being used in the project.