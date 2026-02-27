# 📅 Schedule Generator App

A modern and clean Flutter application for managing personal schedules and agendas.
Built using **Flutter + GetX** with dynamic theme support (Light / Dark / System).

---

## ✨ Features

### 📌 Agenda Management

* Create new agenda
* Edit existing agenda
* Delete agenda
* View agenda list
* Separate upcoming & past agendas
* Local storage (device-based)

### 📊 Profile Dashboard

* Total agendas counter
* Upcoming agendas counter
* Past agendas counter
* Modern stat cards UI

### 🎨 Theme System

* Light Mode
* Dark Mode
* System Default Mode
* Dynamic theme switching (using GetX)

### 💾 Data Handling

* Stored locally on device
* Clear all data option

### 🧩 Architecture

* GetX State Management
* Clean separation:

  * Controller
  * View
* Reactive UI (Obx)

---

## 🏗 Project Structure

```
lib/
│
├── main.dart
│
├── agenda/
│   ├── agenda_controller.dart
│   └── agenda_view.dart
│
├── profile/
│   ├── profile_controller.dart
│   └── profile_view.dart
│
└── routes/
    └── app_routes.dart
```

---

## 🛠 Tech Stack

* Flutter
* Dart
* GetX (State Management + Navigation)
* Material Design 3

---

## 🚀 Installation

1. Clone this repository:

```bash
git clone https://github.com/your-username/schedule-generator.git
```

2. Navigate to project directory:

```bash
cd schedule-generator
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the app:

```bash
flutter run
```

---

## ⚙️ Dependencies

Make sure your `pubspec.yaml` includes:

```yaml
dependencies:
  flutter:
    sdk: flutter
  get: ^4.6.6
```

---

## 🎨 Theme Configuration

The app uses `ThemeMode` with reactive switching:

```dart
GetMaterialApp(
  theme: ThemeData.light(),
  darkTheme: ThemeData.dark(),
  themeMode: ProfileController.themeMode.value,
)
```

Theme can be changed dynamically from Profile → Theme Mode.

---

## 🧠 State Management

This project uses **GetX** for:

* Reactive state (`Rx`)
* Controller logic
* Navigation
* BottomSheet
* Snackbar

Example:

```dart
RxInt totalAgendas = 0.obs;
```

---

## 📦 Build Release

Android:

```bash
flutter build apk --release
```

iOS:

```bash
flutter build ios --release
```

---

## 📱 App Version

Current Version: `1.0.0`

---

## 👨‍💻 Author

Developed as a personal schedule management project using Flutter.

---
