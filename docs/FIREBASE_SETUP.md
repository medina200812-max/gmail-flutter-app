# Firebase Setup Guide

## 1. Create the Firebase Project

1. Open Firebase Console.
2. Create a new project.
3. Add an Android app and an iOS app.
4. Use the current package identifiers or replace them consistently before downloading configs:
   - Android: `com.example.gmail`
   - iOS bundle id: match the Xcode Runner bundle identifier

## 2. Enable Firebase Services

Enable these products:

- Authentication
  - Sign-in method: `Email/Password`
- Cloud Firestore
- Firebase Storage

## 3. Add Native Config Files

Place the downloaded Firebase files here:

- Android: `android/app/google-services.json`
- iOS: `ios/Runner/GoogleService-Info.plist`

## 4. Install Dependencies

Run:

```bash
flutter pub get
```

## 5. Generate Branding Assets

Run:

```bash
dart run flutter_launcher_icons:generate
dart run flutter_native_splash:create
```

## 6. Deploy Firestore Rules and Indexes

If Firebase CLI is installed and logged in:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

Files already included in this repository:

- `firestore.rules`
- `firestore.indexes.json`
- `storage.rules`

## 7. Authentication Checklist

In Firebase Authentication:

- Enable `Email/Password`
- Disable unused providers if you want a clean teacher demo
- Use real inboxes so password reset emails can be received

## 8. Firestore Data Model

### `users/{uid}`

```json
{
  "uid": "user uid",
  "displayName": "Full Name",
  "email": "user@email.com",
  "emailLower": "user@email.com",
  "photoUrl": "https://...",
  "bio": "optional bio",
  "notificationsEnabled": true,
  "signatureEnabled": true,
  "syncOnlyOnWifi": false,
  "createdAt": "Firestore Timestamp",
  "updatedAt": "Firestore Timestamp"
}
```

### `emails/{emailId}`

```json
{
  "id": "email id",
  "threadId": "thread id",
  "ownerId": "mailbox owner uid",
  "senderId": "sender uid",
  "senderName": "Sender Name",
  "senderEmail": "sender@email.com",
  "recipientEmails": ["recipient@email.com"],
  "recipientNames": ["Recipient Name"],
  "subject": "Subject",
  "body": "Message body",
  "preview": "Collapsed preview",
  "mailbox": "inbox | sent | archive | spam | trash",
  "previousMailbox": "inbox",
  "isRead": false,
  "isStarred": false,
  "hasAttachments": false,
  "isArchived": false,
  "isSpam": false,
  "isTrash": false,
  "attachments": [],
  "sentAt": "Firestore Timestamp",
  "updatedAt": "Firestore Timestamp"
}
```

### `drafts/{draftId}`

```json
{
  "id": "draft id",
  "ownerId": "user uid",
  "recipientEmails": ["recipient@email.com"],
  "subject": "Subject",
  "body": "Message body",
  "attachments": [],
  "createdAt": "Firestore Timestamp",
  "updatedAt": "Firestore Timestamp"
}
```

### `notifications/{notificationId}`

```json
{
  "id": "notification id",
  "ownerId": "user uid",
  "title": "New email from Alice",
  "body": "Project update",
  "type": "email | sent | general",
  "isRead": false,
  "createdAt": "Firestore Timestamp",
  "emailId": "optional email id"
}
```

## 9. Teacher Demo Tips

- Use two real devices or one real device plus one emulator.
- Create both demo accounts before the presentation starts.
- Preload a few accounts and emails so the interface looks alive.
- Keep Firebase Console open in case you want to show live document updates.
