# Offline-First Task Planner 📝

A high-performance, professional-grade task management and planner application built with Flutter. Designed with a priority on an **offline-first** architecture, ensuring seamless user experience without an internet connection, while effortlessly synchronizing with the cloud when online.

## ✨ Features

- **Offline-First Architecture**: Uses [Sqflite](https://pub.dev/packages/sqflite) for robust local data persistence.
- **Cloud Synchronization**: Integrated with [Firebase Firestore](https://pub.dev/packages/cloud_firestore) for seamless background data syncing across devices.
- **State Management**: Clean and reactive state management powered by [GetX](https://pub.dev/packages/get).
- **Modern UI/UX**: Minimalist design with premium glassmorphism effects, delivering a professional feel.
- **Task Management**:
  - Slidable task actions for quick edit/delete operations (using `flutter_slidable`).
  - Horizontal calendar strip for timeline tracking (using `table_calendar`).
  - Progress indicators (using `percent_indicator`).
- **Reminders & Alerts**: Scheduled local notifications using `flutter_local_notifications` (supports core library desugaring for older Android APIs).

## 🛠️ Tech Stack & Packages

- **Framework**: [Flutter](https://flutter.dev/)
- **State Management & Routing**: `get`
- **Local Database**: `sqflite`, `path_provider`
- **Backend Services**: `firebase_core`, `firebase_auth`, `cloud_firestore`
- **Notifications**: `flutter_local_notifications`, `timezone`
- **UI Tools**: `flutter_slidable`, `table_calendar`, `percent_indicator`, `cupertino_icons`
- **Utilities**: `intl`, `uuid`

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.11.0 or higher)
- Android Studio / VS Code
- A valid Firebase Project (ensure your `google-services.json` and `GoogleService-Info.plist` are configured correctly).

### Installation

1. **Clone the repository:**

   ```bash
   git clone <YOUR_REPOSITORY_URL>
   ```

2. **Navigate to the project directory:**

   ```bash
   cd flutterprojectfromantigravity
   ```

3. **Install dependencies:**

   ```bash
   flutter pub get
   ```

4. **Connect to Firebase:**
   - Create a Firebase project in your [Firebase Console](https://console.firebase.google.com/).
   - Add your Android/iOS platforms (don't forget to enable Firestore Database and Authentication).
   - Place the `google-services.json` file inside `android/app/`.
   - Place the `GoogleService-Info.plist` file inside `ios/Runner/`.

5. **Run the App:**

   ```bash
   flutter run
   ```

## 🏗️ Architecture Overview

The app is built following a clean and modular architecture for maintainability:

- **`lib/controllers/`**: GetX controllers managing business logic and state (`TaskController`, `AuthController`).
- **`lib/data/local/`**: Contains code for the local SQLite initialization and queries.
- **`lib/data/sync/`**: Contains the synchronization logic between local state and custom cloud Firestore databases.
- **`lib/ui/`**: Houses all screens, visual widgets, and components leveraging modern app aesthetics.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

## 📝 License

This project is [MIT](https://choosealicense.com/licenses/mit/) licensed.
