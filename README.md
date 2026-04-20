# MediTrack — Ghana Healthcare Management App

A Flutter mobile application designed to help patients in Ghana manage their health appointments and medications effectively.

## 📱 Features

### Core Features
- **Patient Registration & Profile Management** — 2-step onboarding with personal and medical info
- **Doctor Search & Booking** — Browse specialists, view profiles, and book appointments
- **Medication Tracking** — Schedule medications with dosage tracking and stock alerts
- **Appointment Management** — View, reschedule, or cancel appointments

### Local Device Features (6 implemented)

| Feature | Package | Description |
|---------|---------|-------------|
| 🔔 **Push Notifications** | `flutter_local_notifications` | Medication reminders at set times, appointment alerts 24h & 1h before |
| 📸 **Camera** | `image_picker` | Scan prescriptions, capture patient ID/insurance card |
| 💾 **Offline Use** | `hive_flutter` | View medication schedules and past appointments without internet |
| 📱 **SMS** | `url_launcher` | Send appointment confirmation/reminder to patient's phone number |
| 🚀 **Splash Screen** | Native Flutter | Branded animated loading screen on launch |
| ⚙️ **Background Task** | `workmanager` | Keeps notification scheduler running even when app is closed |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK >= 3.2.0
- Dart >= 3.2.0
- Android Studio / Xcode

### Installation

```bash
# Install dependencies
flutter pub get

# Run code generation (for Hive)
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

### Android Configuration
Add the following to `android/app/build.gradle`:
```gradle
android {
    compileOptions {
        coreLibraryDesugaringEnabled true
    }
}
dependencies {
    coreLibraryDesugaring 'com.android.tools.build:desugaring:2.0.4'
}
```

## 🏗️ Architecture

```
lib/
├── main.dart                    # App entry, initialization
├── theme/
│   └── app_theme.dart           # Material 3 theme, colors, typography
├── models/
│   ├── patient_model.dart       # Patient data model
│   ├── doctor_model.dart        # Doctor & review models
│   ├── appointment_model.dart   # Appointment with status
│   └── medication_model.dart    # Medication with schedule times
├── services/
│   ├── database_service.dart    # Hive offline storage (CRUD)
│   ├── notification_service.dart# Local notifications scheduling
│   └── app_provider.dart        # State management (Provider)
├── screens/
│   ├── splash_screen.dart       # Animated branded splash
│   ├── main_shell.dart          # Bottom nav shell
│   ├── auth/
│   │   └── registration_screen.dart
│   ├── home/
│   │   ├── home_screen.dart
│   │   └── profile_screen.dart
│   ├── doctors/
│   │   ├── doctor_search_screen.dart
│   │   └── doctor_detail_screen.dart
│   ├── appointments/
│   │   ├── appointments_screen.dart
│   │   ├── book_appointment_screen.dart
│   │   └── appointment_detail_screen.dart
│   ├── medications/
│   │   ├── medication_list_screen.dart
│   │   ├── medication_detail_screen.dart
│   │   └── add_medication_screen.dart
│   └── prescriptions/
│       ├── upload_prescription_screen.dart
│       └── prescription_review_screen.dart
└── widgets/
    ├── custom_button.dart
    ├── section_header.dart
    └── stat_chip.dart
```

## 🎨 Design System
Based on **Material Design 3** with the MediTrack color palette:
- **Primary**: `#00478D` (Deep Blue)
- **Secondary**: `#006E2D` (Green)  
- **Tertiary**: `#004E69` (Teal)
- **Surface**: `#F8F9FF` (Light Blue-White)

**Typography**: Manrope (headlines) + Inter (body)

## 🇬🇭 Target Market
Designed for private clinics, pharmacy chains, and community health centers in Ghana (e.g., Ernest Chemist, Korle-Bu, Ridge Medical Centre).

## 📦 Key Dependencies

```yaml
flutter_local_notifications: ^17.2.2   # Push notifications
image_picker: ^1.1.2                   # Camera & gallery
hive_flutter: ^1.1.0                   # Offline storage
workmanager: ^0.5.2                    # Background tasks
url_launcher: ^6.3.0                   # SMS sending
permission_handler: ^11.3.1            # Runtime permissions
provider: ^6.1.2                       # State management
google_fonts: ^6.2.1                   # Manrope + Inter fonts
uuid: ^4.5.1                           # Unique IDs
intl: ^0.19.0                          # Date formatting
```
