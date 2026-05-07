# 🗺️ Smart Checkpoint Status App

A Flutter mobile application for real-time checkpoint status monitoring. Built for the SWER354B course project.

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue) ![Firebase](https://img.shields.io/badge/Firebase-Firestore-orange) ![Google Maps](https://img.shields.io/badge/Google%20Maps-SDK-green)

---

## 📱 Features

| Feature | Admin | Standard User |
|---|---|---|
| Google Sign-In | ✅ | ✅ |
| View checkpoints on map | ✅ | ✅ |
| Update entrance/exit status | ✅ | ✅ |
| Add new checkpoint (long-press or FAB) | ✅ | ❌ |
| Delete checkpoints | ✅ | ❌ |
| Real-time status sync | ✅ | ✅ |

### Status Values
| Direction | Statuses |
|---|---|
| Entrance | 🟢 Open · 🔴 Closed · 🟡 Crowded |
| Exit | 🟢 Open · 🔴 Closed · 🟡 Crowded |

---

## 🛠️ Setup Instructions

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Android Studio / VS Code
- Firebase account
- Google Cloud account (for Maps API key)

---

### Step 1 — Clone & Install Dependencies
```bash
git clone <your-repo-url>
cd smart_checkpoint_app
flutter pub get
```

---

### Step 2 — Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create project: `smart-checkpoint-app`
3. **Authentication** → Enable **Google Sign-In**
4. **Firestore Database** → Create in production mode
5. Add Android app with package: `com.checkpoint.smart_checkpoint_app`
6. Download `google-services.json` → place in `android/app/`

#### Firestore Security Rules
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /checkpoints/{id} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

---

### Step 3 — Generate firebase_options.dart

```bash
dart pub global activate flutterfire_cli
firebase login
flutterfire configure
```

This auto-generates `lib/firebase_options.dart` with your real credentials.

---

### Step 4 — Add Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Enable **Maps SDK for Android**
3. Create an API Key
4. Open `android/app/src/main/AndroidManifest.xml`
5. Replace `YOUR_GOOGLE_MAPS_API_KEY` with your key

---

### Step 5 — Set Admin Email

Open `lib/services/auth_service.dart` and add your admin email:
```dart
static const List<String> adminEmails = [
  'your-admin-email@gmail.com',
];
```

---

### Step 6 — Run the App

```bash
flutter run
```

---

## 📂 Project Structure

```
lib/
├── main.dart                    # App entry point + auth gate
├── firebase_options.dart        # Firebase config (auto-generated)
├── models/
│   ├── checkpoint.dart          # Checkpoint data model + status enum
│   └── app_user.dart            # AppUser model with role
├── services/
│   ├── auth_service.dart        # Google Sign-In + role management
│   └── checkpoint_service.dart  # Firestore CRUD for checkpoints
├── screens/
│   ├── login_screen.dart        # Google sign-in UI
│   └── map_screen.dart          # Main map with markers
└── widgets/
    ├── status_button.dart           # Animated status selector button
    └── checkpoint_bottom_sheet.dart # Checkpoint detail + status update sheet
```

---

## 🔥 Firestore Data Structure

```
checkpoints/
  {docId}/
    name: "Qalandia Checkpoint"
    lat: 31.8617
    lng: 35.2257
    entranceStatus: "open" | "closed" | "crowded"
    exitStatus: "open" | "closed" | "crowded"

users/
  {uid}/
    email: "user@gmail.com"
    displayName: "John Doe"
    role: "admin" | "user"
    lastLogin: Timestamp
```

---

## 📸 Screenshots

> Add 3+ screenshots of the app here after running it:
> - Login screen
> - Map with checkpoints
> - Status update bottom sheet

---

## 👥 Team Members

| Name | Student ID |
|---|---|
| Member 1 | |
| Member 2 | |
| Member 3 | |
