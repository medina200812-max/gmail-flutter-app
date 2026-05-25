# Gmail

A polished Gmail-inspired mobile application built with Flutter and Firebase. The app focuses on secure email/password authentication, a responsive inbox experience, and real-time Firestore-backed messaging workflows.

## Tech Stack

- Flutter
- Firebase Authentication
- Cloud Firestore
- Riverpod

## Authentication

- Secure Firebase email/password sign up
- Secure Firebase email/password sign in
- Persistent auth session with a simple auth gate
- Password reset flow
- Logout support

## Core Features

- Real-time messaging powered by Firestore streams
- CRUD operations for emails and drafts
- Inbox, sent, archive, spam, trash, and starred views
- Compose flow with attachment upload support
- Search across mailbox content
- Profile and settings management

## Firebase Collections

- `users`
- `emails`
- `drafts`
- `notifications`

## Setup Instructions

### 1. Create and configure Firebase

1. Create a Firebase project in Firebase Console.
2. Add Android and iOS apps to the project.
3. Enable:
   - Firebase Authentication with `Email/Password`
   - Cloud Firestore
4. Download and place the platform config files:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Generate launcher and splash assets

```bash
dart run flutter_launcher_icons:generate
dart run flutter_native_splash:create
```

### 4. Run the app

```bash
flutter run
```

### 5. Optional Firebase deployment

If you are using Firebase CLI for rules and indexes:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

## Project Structure

```text
lib/
  main.dart
  src/
    app.dart
    constants/
    models/
    providers/
    repositories/
    routing/
    screens/
      auth/
      mail/
    services/
    theme/
    utils/
    widgets/
```

## Notes

- The authentication entry point uses a `StreamBuilder<User?>` over `FirebaseAuth.instance.authStateChanges()`.
- Riverpod remains responsible for repositories, Firebase service access, stream-backed mailbox state, and app-wide data flow.
- Firestore and Storage rules, indexes, and additional setup details are included in the repository.
