# 🚀 UniFlow — Student Academic & Attendance Assistant

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-07405E?style=for-the-badge&logo=sqlite&logoColor=white)

**UniFlow** is a cross-platform mobile academic assistant built with **Flutter** and **Dart** for Gebze Technical University (GTU) students. Designed around Material 3 and offline-first local persistence, it streamlines weighted attendance tracking, grade calculation, and deadline reminders.

> **Companion Service:** See [UniFlow-Backend](https://github.com/0zan0cak/UniFlow-Backend) for the standalone zero-dependency Java REST API built alongside this project.

## ✨ Key Features

- **Smart Dashboard:** Time-aware greeting header and a daily overview of scheduled classes and upcoming deadlines.
- **Weighted Attendance Tracking:** Accurate absence accounting across variable-length lecture blocks (1-, 2-, or 3-hour sessions).
- **Academic & Grade Management:** Manage enrolled courses, configure midterm/final/quiz weights, and compute passing grade requirements.
- **Task & Exam Reminders:** Track quizzes, assignments, and exams with scheduled local notifications for approaching deadlines.
- **Weekly Timetable View:** Consolidated weekly class schedule in a single scannable view.
- **Modern UI & Theming:** Full Material 3 design with Dark/Light theme support and Google Fonts (`Outfit`).
- **Offline-First Local Storage:** Persists all user data locally via SQLite (`sqflite`)—no continuous internet connection required.

## 🛠️ Tech Stack

- **Framework & Language:** Flutter, Dart
- **Local Database:** SQLite (`sqflite`)
- **UI & Typography:** Material 3, Google Fonts (`Outfit`)
- **Target Platform:** Android 5.0+ (Min SDK 21) & Flutter multi-platform layout

## 📂 Project Structure

```text
lib/
├── models/    # Core data models (Course, Task, Schedule)
├── screens/   # Feature views (Dashboard, Academic, Events, Timetable)
├── services/  # SQLite persistence (DBHelper) and local notification services
└── widgets/   # Reusable Material 3 UI components
```

## 🚀 Getting Started

1. Ensure the [Flutter SDK](https://docs.flutter.dev/get-started/install) is installed and configured (`flutter doctor`).
2. Clone the repository:
   ```bash
   git clone https://github.com/0zan0cak/UniFlow.git
   cd UniFlow
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app on an emulator or connected device:
   ```bash
   flutter run
   ```

---

_Developer: Ozan Ocak_
