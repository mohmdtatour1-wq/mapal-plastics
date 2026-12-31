# Mapal Plastics - Production Management System

## Sprints 01 and 02

A Flutter application for managing production plans,
recording actual production and monitoring factory performance.

## Team Members

| Student | Sprint | Features | Responsibility |
| --- | --- | --- | --- |
| Mohammad Tatour | 01 | F01–F06 | Specification and implementation of authentication, planning, reporting, filtering, KPIs and alerts |
| Mohammad Zoubi | 02 | F07–F12 | Specification and implementation of storage, editing, history, downtime, performance charts and CSV export |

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
- cross_file for web CSV downloads
- Git and GitHub

## Running the Application

Make sure Flutter is installed.

Run the following commands from the project directory:

    flutter pub get
    flutter run -d chrome

For a repeatable web storage check, run this instead of the Chrome command.

    flutter run -d web-server --web-port=8080

Open http://localhost:8080 in the same browser profile each time. Create a plan, record a quantity, refresh and create a demo account again. Verify the plan, total and history are still visible.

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
    flutter build web

## Reading performance results

Dashboard achievement uses targets from plans with recorded output. Performance charts include all targets in the selected group, including plans without reports. Both views separate units. A group with two 100 kg targets and one 80 kg report shows 40% in Performance and 80% achievement on the Dashboard.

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


## Sprint 02 documentation

[Submission summary and responsibility table](docs/sprint-02/Sprint_02_Submission.pdf)

[F07](docs/sprint-02/PRD_F07.pdf) | [F08](docs/sprint-02/PRD_F08.pdf) | [F09](docs/sprint-02/PRD_F09.pdf) | [F10](docs/sprint-02/PRD_F10.pdf) | [F11](docs/sprint-02/PRD_F11.pdf) | [F12](docs/sprint-02/PRD_F12.pdf)
