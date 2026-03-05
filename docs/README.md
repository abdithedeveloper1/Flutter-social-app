# Project Documentation

This document contains detailed notes for the Flutter Social App.

## Table of Contents

- [Overview](#overview)
- [Core User Flows](#core-user-flows)
- [Architecture Notes](#architecture-notes)
- [Project Structure](#project-structure)
- [Setup Guide](#setup-guide)
- [Firebase Configuration Checklist](#firebase-configuration-checklist)

## Overview

The app is a lightweight social feed where users can authenticate, publish short posts, and manage profile information.

Implemented modules:

- Firebase Authentication (email/password)
- Firestore for user profiles and tweet documents
- Firebase Storage for profile photo uploads
- Riverpod providers/notifiers for app state and actions

## Core User Flows

1. **Authentication flow**
   - User signs up or logs in.
   - Auth state listener in `main.dart` routes to either `Home` or `LoginScreen`.

2. **Feed flow**
   - `tweetPostProvider` streams `tweets` from Firestore.
   - Home screen renders latest-first feed.
   - User can dismiss a tweet to delete (with confirmation).

3. **Create tweet flow**
   - User opens `CreateTweet` via floating action button.
   - Tweet is posted with current user metadata and server timestamp.

4. **Profile/settings flow**
   - User can update display name.
   - User can upload profile image from gallery.
   - Profile photo URL is stored in Firestore and reflected in UI.

## Architecture Notes

- `UserNotifier` in `provider/user_provider.dart`
  - Handles sign up, login, logout, profile updates, and loading user by UID.
- `tweetPostProvider` + `TweetApi` in `provider/tweet_provider.dart`
  - Real-time stream subscription and tweet creation/deletion.
- Models:
  - `FirebaseUser` in `models/user_model.dart`
  - `Tweet` in `models/tweet_model.dart`

## Project Structure

- `lib/main.dart` — app bootstrap + Firebase initialization + auth routing
- `lib/login_screen.dart` — login UI + form validation
- `lib/signup_screen.dart` — signup UI + validation
- `lib/home.dart` — timeline, drawer, delete interaction
- `lib/create.dart` — tweet composer screen
- `lib/setting.dart` — profile edit and image upload
- `lib/provider/` — Riverpod providers/notifiers
- `lib/models/` — app data models
- `test/` — unit and widget tests
- `integration/` — integration test placeholder

## Setup Guide

1. Install Flutter SDK.
2. Open the project root (`demo/`).
3. Install dependencies:
   - `flutter pub get`
4. Configure Firebase files (see checklist below).
5. Run the app:
   - `flutter run`

## Firebase Configuration Checklist

Ensure these files/configs are present and valid:
- `lib/firebase_options.dart`
- `android/app/google-services.json`
- iOS/macOS Firebase config (if running on Apple platforms)
- Firebase project with enabled services:
  - Authentication (Email/Password)
  - Cloud Firestore
  - Storage

## Future Improvements
- Add edit tweet and like/comment interactions
- Add CI workflow for lint + test automation
