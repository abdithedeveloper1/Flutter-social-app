# Flutter Social App.

A Twitter-style Flutter application with Firebase backend and Riverpod state management.

## Why this project

This app demonstrates my ability to build a complete Flutter product flow:

- Authentication (sign up/login/logout)
- Real-time feed with Firestore stream updates
- Create and delete posts
- Profile management (name + profile photo upload)
- Clean state management using Riverpod

## Tech Stack

- **Framework:** Flutter (Dart)
- **State management:** Riverpod
- **Backend:** Firebase (Auth, Firestore, Storage)
- **Testing:** `flutter_test`, `fake_cloud_firestore`, `firebase_auth_mocks`

## Features

- Email/password sign up and login
- Auto-navigation based on auth state
- Create post screen (up to 280 chars)
- Real-time tweet list ordered by latest post time
- Swipe-to-delete with confirmation dialog
- Settings page to update display name and profile photo

## Screenshots

> UI screenshots are stored in `docs/`.

### Login

![Login Screen](docs/LoginPage.png)

### Sign Up

![Sign Up Screen](docs/SignUpPage.png)

### Home Feed

![Home Feed](docs/HomePage.png)

### Create/Chat View

![Chat Page](docs/ChatPage.png)

## Run Locally

1. Install Flutter SDK and Firebase CLI prerequisites.
2. From project root:
	- `flutter pub get`
3. Configure Firebase for your environment (see docs).
4. Run:
	- `flutter run`

## Documentation

Detailed setup, architecture, and folder notes are here:

- [Open full docs](docs/README.md)
