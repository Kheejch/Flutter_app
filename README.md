# 📱 Task Management Application

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.10.1-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Cloud%20Firestore-FFCA28?logo=firebase&logoColor=black)
![License](https://img.shields.io/badge/License-MIT-green.svg)
![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Android%20%7C%20iOS-lightgrey)

**A comprehensive, feature-rich task management application built with Flutter and Firebase Firestore**

[Features](#-features) • [Installation](#-installation) • [Usage](#-usage) • [Project Structure](#-project-structure) • [Technologies](#-technologies)

</div>

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Screenshots](#-screenshots)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Usage](#-usage)
- [Project Structure](#-project-structure)
- [Technologies](#-technologies)
- [Project Requirements](#-project-requirements)
- [Development](#-development)
- [Testing](#-testing)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🎯 Overview

This Task Management Application is a comprehensive Flutter-based solution designed to help users efficiently manage their daily tasks, track progress, and stay organized. The application provides a modern, intuitive interface with powerful features including task repetition, local notifications, progress tracking, and data export capabilities.

### Key Highlights

- ✅ **Complete CRUD Operations** - Create, Read, Update, and Delete tasks seamlessly
- 🔄 **Task Repetition** - Daily and weekly task repetition with automatic reset
- 🔔 **Smart Notifications** - Local notifications for task reminders
- 📊 **Progress Tracking** - Subtask management with visual progress indicators
- 🎨 **Theme Customization** - Light and dark mode support
- 📤 **Data Export** - Export tasks to CSV and PDF formats
- 🌐 **Cross-Platform** - Works on Web, Android, and iOS

---

## ✨ Features

### 1. Task Management
- **Add Tasks**: Create tasks with title, description, due date, and optional repeat settings
- **Edit Tasks**: Modify task details at any time
- **Delete Tasks**: Remove tasks with confirmation
- **Mark as Completed**: Automatically move tasks to completed section
- **Task Details**: View comprehensive task information with subtasks and progress

### 2. Task Views
- **Today's Tasks**: View all tasks due on the current day
- **Completed Tasks**: Browse all completed tasks
- **Repeated Tasks**: Manage tasks with daily or weekly repetition

### 3. Advanced Features

#### Task Repetition
- **Daily Repeat**: Tasks automatically reset every day
- **Weekly Repeat**: Tasks repeat on selected days of the week (Mon-Sun)
- **Automatic Processing**: Tasks are automatically created based on repeat settings

#### Progress Tracking
- **Subtasks**: Add multiple subtasks to break down tasks
- **Progress Bar**: Visual progress indicator showing completion percentage
- **Real-time Updates**: Progress updates automatically as subtasks are completed

#### Notifications
- **Local Notifications**: Receive reminders for upcoming tasks
- **Scheduled Notifications**: Notifications based on task due dates and times
- **Repeating Notifications**: Support for daily and weekly repeating notifications
- **Notification Management**: View and manage pending notifications

#### Data Export
- **CSV Export**: Export all tasks to CSV format for spreadsheet applications
- **PDF Export**: Generate professional PDF reports of tasks
- **Web-Compatible**: Export functionality works seamlessly on web platform

#### Customization
- **Theme Toggle**: Switch between light and dark themes
- **Material Design 3**: Modern UI following Material Design guidelines
- **Responsive Layout**: Optimized for various screen sizes

---

## 📸 Screenshots

> *Note: Add screenshots of your application here*

### Main Screens
- Home Screen with Bottom Navigation
- Today's Tasks View
- Completed Tasks View
- Repeated Tasks View
- Task Details Screen
- Add/Edit Task Screen
- Settings Screen

---

## 🚀 Installation

### Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (3.10.1 or higher)
- **Dart SDK** (included with Flutter)
- **Firebase Account** (for Firestore database)
- **Android Studio** / **Xcode** (for mobile development)
- **VS Code** or **Android Studio** (recommended IDE)

### Step 1: Clone the Repository

```bash
git clone <your-repository-url>
cd my_web_app
```

### Step 2: Install Dependencies

```bash
flutter pub get
```

### Step 3: Firebase Setup

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable **Cloud Firestore** in your Firebase project
3. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Place the configuration files in the appropriate directories:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`
5. The `firebase_options.dart` file should already be configured

### Step 4: Run the Application

#### For Web:
```bash
flutter run -d chrome
# or
flutter run -d edge
```

#### For Android:
```bash
flutter run -d android
```

#### For iOS:
```bash
flutter run -d ios
```

---

## ⚙️ Configuration

### Firebase Configuration

The application uses Firebase Firestore for data storage. Ensure that:

1. **Firestore Database** is enabled in your Firebase project
2. **Security Rules** are configured appropriately:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /tasks/{document=**} {
         allow read, write: if true; // Adjust based on your security needs
       }
     }
   }
   ```

### Notification Permissions

For local notifications to work:
- **Android**: Permissions are automatically requested
- **iOS**: Ensure notification permissions are granted in device settings

---

## 📖 Usage

### Creating a Task

1. Navigate to the **Today's Tasks** screen
2. Tap the **"Add Task"** floating action button
3. Fill in the task details:
   - **Title** (required)
   - **Description** (optional)
   - **Due Date**: Select from date picker
   - **Due Time**: Select from time picker
   - **Repeat Settings**: Choose daily, weekly, or none
   - **Subtasks**: Add optional subtasks
4. Tap **"Save"** to create the task

### Managing Tasks

- **View Task Details**: Tap on any task card to view full details
- **Edit Task**: Tap the edit button in task details or use the edit icon
- **Mark as Completed**: Toggle the completion status in task details
- **Delete Task**: Use the delete option in the edit screen

### Task Repetition

#### Daily Repeat
1. When creating/editing a task, select **"Daily"** repeat option
2. The task will automatically reset every day

#### Weekly Repeat
1. Select **"Weekly"** repeat option
2. Choose the days of the week (Mon-Sun) when the task should repeat
3. Tasks will automatically be created on selected days

### Subtasks and Progress

1. While creating/editing a task, add subtasks in the **"Subtasks"** section
2. Mark subtasks as completed in the task details view
3. Progress bar automatically updates based on completed subtasks

### Notifications

- Notifications are automatically scheduled when tasks are created
- Notifications trigger at the task's due date and time
- For repeating tasks, notifications repeat accordingly
- View pending notifications in **Settings** → **View Pending Notifications**

### Exporting Data

1. Navigate to **Settings** screen
2. Under **"Export Options"**, select:
   - **Export to CSV**: Downloads tasks as CSV file
   - **Export to PDF**: Generates and downloads PDF report

### Theme Customization

1. Go to **Settings** screen
2. Toggle **"Dark Mode"** switch
3. Theme changes apply immediately

---

## 📁 Project Structure

```
my_web_app/
├── lib/
│   ├── main.dart                 # Application entry point
│   ├── firebase_options.dart     # Firebase configuration
│   ├── models/
│   │   └── task.dart             # Task and Subtask models
│   ├── screens/
│   │   ├── home_screen.dart      # Main navigation screen
│   │   ├── today_tasks_screen.dart
│   │   ├── completed_tasks_screen.dart
│   │   ├── repeated_tasks_screen.dart
│   │   ├── add_task_screen.dart
│   │   ├── edit_task_screen.dart
│   │   ├── task_details_screen.dart
│   │   └── settings_screen.dart
│   └── services/
│       ├── task_service.dart     # Firestore operations
│       ├── repeat_service.dart   # Task repetition logic
│       ├── notification_service.dart  # Local notifications
│       ├── export_service.dart   # CSV/PDF export
│       └── theme_service.dart    # Theme management
├── web/
│   └── index.html                # Web entry point
├── android/                      # Android configuration
├── ios/                          # iOS configuration
├── pubspec.yaml                  # Dependencies
└── README.md                     # This file
```

---

## 🛠️ Technologies

### Core Framework
- **Flutter** (3.10.1) - Cross-platform UI framework
- **Dart** - Programming language

### Backend & Database
- **Firebase Core** (4.2.1) - Firebase integration
- **Cloud Firestore** (6.1.0) - NoSQL database

### Key Packages
- **flutter_local_notifications** (17.2.3) - Local notifications
- **timezone** (0.9.4) - Timezone handling for notifications
- **shared_preferences** (2.2.2) - Local storage
- **csv** (6.0.0) - CSV file generation
- **pdf** (3.11.1) - PDF generation
- **share_plus** (10.1.2) - File sharing
- **universal_html** (2.2.4) - Web compatibility
- **intl** (0.19.0) - Internationalization
- **path_provider** (2.1.4) - File system paths

### Design
- **Material Design 3** - Modern UI components
- **Custom Theme Extensions** - Enhanced color schemes

---

## 📚 Project Requirements

This project fulfills the requirements for the **Mobile Application Development** course mid-term project:

### Requirements Checklist

#### ✅ Setup and Configuration (10 marks)
- [x] Flutter environment setup
- [x] Project initialization
- [x] Database integration (Firebase Firestore)
- [x] UI/UX design planning

#### ✅ Database Integration (10 marks)
- [x] Cloud Firestore setup
- [x] Task model creation
- [x] Schema design for tasks and subtasks
- [x] Real-time data synchronization

#### ✅ Task Management Features (20 marks)
- [x] Add task functionality
- [x] Edit task functionality
- [x] Delete task functionality
- [x] Mark as completed functionality
- [x] Task details view

#### ✅ Advanced Features (20 marks)
- [x] Theme customization (light/dark mode)
- [x] Subtask functionality
- [x] Progress tracking with progress bar
- [x] CSV export
- [x] PDF export
- [x] Web-compatible export functionality

#### ✅ Repeat Functionality (10 marks)
- [x] Daily repeat option
- [x] Weekly repeat (selected days)
- [x] Automatic task reset logic
- [x] Background processing on app startup

#### ✅ Notifications (10 marks)
- [x] Local notification setup
- [x] Notification scheduling based on due dates/times
- [x] Repeating notifications (daily/weekly)
- [x] Notification management and viewing

#### ✅ User Interface (10 marks)
- [x] Modern, intuitive design
- [x] Material Design 3 implementation
- [x] Responsive layout
- [x] Smooth animations and transitions
- [x] Accessibility considerations

#### ✅ Documentation (10 marks)
- [x] Comprehensive README.md
- [x] Code structure and organization
- [x] Feature documentation
- [x] Installation and usage guides

**Total: 100 marks**

---

## 💻 Development

### Running in Development Mode

```bash
# Run with hot reload
flutter run

# Run on specific device
flutter run -d <device-id>

# List available devices
flutter devices
```

### Building for Production

#### Web
```bash
flutter build web
```

#### Android
```bash
flutter build apk
# or for app bundle
flutter build appbundle
```

#### iOS
```bash
flutter build ios
```

### Code Structure Guidelines

- **Models**: Data structures and serialization
- **Services**: Business logic and external integrations
- **Screens**: UI components and user interactions
- **Main**: App configuration and routing

---

## 🧪 Testing

### Manual Testing Checklist

- [ ] Create, edit, and delete tasks
- [ ] Mark tasks as completed
- [ ] Add and manage subtasks
- [ ] Test daily task repetition
- [ ] Test weekly task repetition with selected days
- [ ] Verify notifications are scheduled correctly
- [ ] Test CSV export functionality
- [ ] Test PDF export functionality
- [ ] Toggle between light and dark themes
- [ ] Test on different screen sizes
- [ ] Verify web compatibility

### Known Issues

- Web platform has limited notification support (browser permissions required)
- Some features may require device-specific permissions

---

## 🤝 Contributing

This is a semester project. For contributions:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

## 👤 Author

**Your Name**
- Course: Mobile Application Development
- Instructor: Ghulam Fatima
- Institution: [Your Institution Name]
- Semester: Fall 2025

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase team for backend services
- All package maintainers for their contributions
- Course instructor for project guidance

---

## 📞 Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Contact: [your-email@example.com]

---

<div align="center">

**Made with ❤️ using Flutter**

⭐ Star this repo if you find it helpful!

</div>
