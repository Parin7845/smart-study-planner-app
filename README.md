# Smart Study Planner & Exam Preparation Tracker 📚

A production-ready, offline-first Flutter application designed to help students organize their academic life, track progress, and schedule study sessions effectively.

## 🌟 Features

- **Subject & Topic Management**: Create subjects and break them down into bite-sized study topics with estimated completion times.
- **Study Scheduling**: Plan out study sessions with an intuitive calendar strip and time-picker forms.
- **Progress Tracking Analytics**: Visual analytics using `fl_chart` to display overall completion percentages, pie charts, and linear subject progress.
- **Smart Insights & Priority Logic**: Automatically analyzes your topics and suggests the next best topic to study based on the subject with the lowest completion rate.
- **Advanced Search & Filters**: Instantly find topics using dynamic filtering by Subject, Date, and Status (Not Started, In Progress, Completed).
- **Offline-First Architecture**: Built entirely on Hive for blazing-fast local storage, equipped with a background Sync Queue ready to push changes to Firebase.
- **Local Notifications**: Send test push notifications using `flutter_local_notifications`.
- **Dynamic Theming**: Support for Dark Mode, Light Mode, and System Default aesthetics.

## 🏗️ Architecture Explanation

The app is built utilizing a Clean Architecture approach integrated tightly with **Riverpod 3.x** and **Hive**. 
- **Core**: Contains routing (`go_router`) and theming constants.
- **Models**: Defines structured entities (`Subject`, `Topic`, `StudySchedule`) with custom `TypeAdapter`s for Hive serialization.
- **Providers**: Acts as the ViewModel layer. `AsyncNotifier` is used to load Hive data, manage state securely, and trigger UI rebuilds upon changes.
- **Services**: Pure logic classes (`SubjectService`, `SyncService`) dealing exclusively with the database/Hive boxes. No UI logic is permitted here.

## 🧠 Smart Logic Explained

### Progress Tracking Logic
The `ProgressProvider` listens to changes in the `subjectsProvider`. Upon any update, it recursively tallies:
1. Total topics
2. Status breakdowns (Completed, In Progress, Not Started)
It computes `(Completed / Total) * 100` to yield real-time accurate pie charts and progress bars without redundant UI calculations.

### Priority & Suggestion Logic
Located in the Dashboard, the algorithm sorts subjects by completion percentage in ascending order. The subject with the absolute lowest percentage is flagged as "Needs Attention". The app then scans that specific subject to find an "In Progress" or "Not Started" topic to recommend as the immediate next step.

## 📸 Screenshots
*(Replace these placeholders with actual images)*
- `![Dashboard](placeholder_link_dashboard)`
- `![Subjects](placeholder_link_subjects)`
- `![Schedule](placeholder_link_schedule)`
- `![Analytics](placeholder_link_analytics)`
- `![Search](placeholder_link_search)`

## 🚀 Build Instructions (APK)

To build a release-ready APK for Android, run the following command in the root directory:

```bash
flutter build apk --release
```
The output file will be located at: `build/app/outputs/flutter-apk/app-release.apk`
