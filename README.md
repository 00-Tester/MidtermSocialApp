# social_feed

A Flutter Instagram-style social app with Firebase (auth, Firestore, storage).

## Firebase setup

1. Create a project at [Firebase Console](https://console.firebase.google.com).
2. Enable **Authentication** (Email/Password sign-in).
3. Create a **Firestore** database and **Storage** bucket.
4. Add your app (Android/iOS/Web) and download config:
   - **Android:** place `google-services.json` in `android/app/`.
   - **iOS:** add `GoogleService-Info.plist` to the Xcode project.
5. Optional: run `dart pub global activate flutterfire_cli` then `flutterfire configure` in the project to generate `lib/firebase_options.dart` for all platforms.

If Firebase is not configured, the app falls back to placeholder feed data and shows a retry message.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
