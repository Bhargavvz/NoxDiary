# NOXDIARY 🌙

<p align="center">
  <img src="assets/icons/app_icon.png" width="120" alt="NOXDIARY Logo" />
</p>

<p align="center">
  <b>Your Private Mind. Encrypted. Intelligent. Timeless.</b>
  <br>
  A secure, local-first mood tracking and journaling application built with Flutter.
</p>

---

## 🔒 Private & Secure
NOXDIARY puts privacy first. All your thoughts are yours and yours alone.
- **Local-First Architecture**: Your data lives on your device, not in the cloud.
- **AES-256 Encryption**: Every diary entry is encrypted before being stored.
- **Biometric & Pattern Lock**: Secure your app with a custom pattern or fingerprint/FaceID.
- **Auto-Lock**: Configurable timeout safeguards your session.

## ✨ Key Features

### 📝 Advanced Journaling
- **Rich Text Editor**: Format your thoughts with bold, italics, and lists.
- **Markdown Support**: Toggle markdown preview for power users.
- **Mood Tracking**: Associate entries with 5 distinct mood levels (Terrible to Excellent).
- **Tagging System**: Organize entries with custom tags (e.g., #Work, #Family).
- **Edit History**: View previous versions of your entries with diff highlighting.

### 📊 Analytics & Insights
- **Interactive Charts**: Visualize mood trends over weeks, months, or years.
- **Streak Tracking**: Maintain your writing habit with daily streak counters.
- **Detailed Stats**: Track total words, average mood, and most active writing times.
- **Mood Distribution**: Understand your emotional balance.

### 🧘 Mental Wellness
- **Gratitude Journal**: Dedicated section for daily gratitude prompts.
- **Positive Reflections**: Track small wins and positive moments.
- **Focus Mode**: Distraction-free writing environment.

### ☁️ Backup & Sync
- **Google Drive Backup**: Encrypted cloud backup to safeguard your data.
- **Data Export**: Export your journals if you ever decide to leave.

## 🛠️ Technology Stack

- **Framework**: [Flutter](https://flutter.dev/) (Dart)
- **State Management**: [Riverpod](https://riverpod.dev/)
- **Database**: [Hive](https://docs.hivedb.dev/) (NoSQL, fast, encrypted)
- **Secure Storage**: [Flutter Secure Storage](https://pub.dev/packages/flutter_secure_storage) (Keychain/Keystore)
- **Charts**: [FL Chart](https://pub.dev/packages/fl_chart)
- **Biometrics**: [Local Auth](https://pub.dev/packages/local_auth)
- **Design System**: Custom theme engine with Dark/Light mode support.

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.2.0)
- Android Studio / VS Code
- Dart SDK

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/noxdiary.git
   cd noxdiary
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run code generation (for Riverpod/Hive/Freezed)**
   ```bash
   dart run build_runner build -d
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Build for Android

To generate a release APK:

1. Enable Java 8 desugaring in `android/app/build.gradle`.
2. Run the build command:
   ```bash
   flutter build apk --release
   ```
   Output will be at `build/app/outputs/flutter-apk/app-release.apk`.

## 📂 Architecture

NOXDIARY follows a feature-first, Clean Architecture approach using Riverpod:
- **Presentation Layer**: Widgets, Screens, Riverpod Providers (Notifiers).
- **Domain Layer**: Entities, Repository Interfaces.
- **Data Layer**: Repository Implementations, Data Sources (Hive, Secure Storage).

For a deep dive into the data flow, storage, and key management, see [data_architecture.md](data_architecture.md).

---

Made with ❤️ and Flutter.
