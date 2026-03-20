# Developer Document

A Flutter mobile app for tracking Git commits and projects with GitHub integration, styled with a modern neumorphic design.

## Features

- **Authentication**: Sign up / Sign in with email & password, or connect with GitHub
- **Commit History**: View all your Git commits in card format with date and time
- **Filtering**: Filter commits by date and repository
- **Projects**: Browse your GitHub repositories and view commits per project
- **Settings**: Customize display preferences (author, repo name, date format, project list style)
- **Offline Support**: Hive caches commits and repos locally for 1 hour

## Setup

### 1. Firebase

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase (creates google-services.json and GoogleService-Info.plist)
flutterfire configure
```

Or manually:
- Create a project at [Firebase Console](https://console.firebase.google.com)
- Enable **Authentication** → Email/Password and **GitHub** providers
- Download `google-services.json` → `android/app/`
- Download `GoogleService-Info.plist` → `ios/Runner/`

### 2. GitHub OAuth App

1. Go to [GitHub Developer Settings](https://github.com/settings/developers)
2. Create a new OAuth App
3. **Authorization callback URL**: `developerdocument://auth-callback`
4. Copy Client ID and Client Secret

### 3. Add GitHub Credentials

In `lib/screens/auth/login_screen.dart`, replace:
```dart
static const String _githubClientId = 'YOUR_GITHUB_CLIENT_ID';
static const String _githubClientSecret = 'YOUR_GITHUB_CLIENT_SECRET';
```

In `lib/screens/welcome/welcome_screen.dart`, replace the same in the Connect GitHub button.

### 4. Run

```bash
flutter pub get
flutter run
```

## Project Structure

```
lib/
├── core/theme/          # App theme, colors, styles
├── models/               # Data models
├── providers/            # App state (Provider)
├── screens/              # UI screens
│   ├── auth/             # Login, Sign up
│   ├── welcome/          # Welcome, Project detail
│   └── settings/         # Settings
├── services/             # Auth, GitHub API, Hive storage
└── main.dart
```

## Tech Stack

- **Flutter** - UI
- **Firebase Auth** - Email/password + GitHub OAuth
- **Cloud Firestore** - Database (ready for future use)
- **Hive** - Local caching
- **GitHub API** - Commits and repositories
