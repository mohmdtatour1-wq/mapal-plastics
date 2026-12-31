# Mapal Plastics - Production Management System

## Sprints 01 and 02

A Flutter application for managing production plans,
recording actual production and monitoring factory performance.

## Team Members

- Mohammad Tatour
- Mohammad Zoubi

## Implemented Features

1. F01 - Local demo account creation, login and logout.
2. F02 - Production plan creation and validation.
3. F03 - Actual production entry.
4. F04 - Production plans and filtering.
5. F05 - Production dashboard and KPI calculations.
6. F06 - Production deviation alerts and acknowledgement.
7. F07 - Persistent local production data storage.
8. F08 - Edit production plans with validation.
9. F09 - Timestamped production history.
10. F10 - Downtime recording with duration and reason.
11. F11 - Performance charts grouped by machine, date or shift.
12. F12 - CSV export of production plan totals.

## Technologies

- Flutter
- Dart
- Material Design
- Crypto package
- shared_preferences
- Git and GitHub

## Running the Application

Make sure Flutter is installed.

Run the following commands from the project directory:

    flutter pub get
    flutter run -d chrome

For Android, connect an Android device or start an emulator,
then run:

    flutter run

## Using the Application

1. Create a local demo account with a username and a password
   containing at least eight characters.
2. View and filter production plans.
3. Create new production plans.
4. Record additional actual production quantities.
5. Monitor production performance through the dashboard.
6. Review and acknowledge production deviation alerts.
7. Edit plans from the plans screen; use the app-bar actions for history, downtime, performance charts and CSV export.
8. Log out when finished.

## Testing

    flutter analyze
    flutter test

## Current Limitations

This is a prototype. Production plans, reported entries and downtime records are stored locally using shared_preferences.

The demo account resets on refresh. CSV export contains plan totals only, not separate history or downtime rows. Native export has not been tested.

Authentication is for local demonstration only.
Database integration, PLC connectivity, role-based
authorization and AI capabilities are planned for future sprints.

## Academic Project

Kinneret Academic College
Developing Smart Mobile Apps with AI
2026-2027
