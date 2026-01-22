# Cognitive Readiness App Blueprint

## Overview

This document outlines the architecture and implementation of the "Cognitive Readiness" Flutter app. The app is designed to be a mobile-first (iOS) application built with Flutter and Firebase, following a clean architecture.

## Features

*   **Anonymous Authentication:** Users are signed in anonymously on their first launch.
*   **Cloud Firestore:** All data is stored in Cloud Firestore with a user-centric data model.
*   **Cognitive Tests:** The app includes two cognitive tests:
    *   **Reaction Time Test:** A simple Psychomotor Vigilance Task (PVT).
    *   **Go/No-Go Test:** A task to measure response inhibition.
*   **Data Sync:** Users can sync their cognitive test results and daily data with Firestore.
*   **Home Screen:** A dashboard showing authentication status, sync status, and the latest session summaries.
*   **Debug Log:** A simple in-memory log for debugging purposes.

## Architecture

The app follows a clean architecture pattern, separating concerns into the following layers:

*   **UI:** The presentation layer, built with Flutter widgets.
*   **Services:** Contains the business logic of the application.
*   **Repositories:** Abstract data access from different sources (Firebase Authentication and Cloud Firestore).
*   **Models:** Defines the data structures used throughout the application.

## Project Structure

```
lib/
|-- main.dart
|-- models/
|   |-- user_model.dart
|   |-- day_model.dart
|   |-- session_model.dart
|-- repositories/
|   |-- auth_repository.dart
|   |-- firestore_repository.dart
|-- services/
|   |-- logging_service.dart
|-- ui/
|   |-- home/
|   |   |-- home_screen.dart
|   |-- reaction_time/
|   |   |-- reaction_time_screen.dart
|   |   |-- reaction_time_test_screen.dart
|   |-- go_no_go/
|   |   |-- go_no_go_screen.dart
|   |   |-- go_no_go_test_screen.dart
|   |-- widgets/
|       |-- debug_log_panel.dart
|-- firebase_options.dart
```

## Plan

1.  **Set up Firebase:** Add `firebase_core`, `firebase_auth`, and `cloud_firestore` to `pubspec.yaml`.
2.  **Implement Firebase Authentication:** Create the `AuthRepository` with `signInAnonymouslyIfNeeded()`.
3.  **Implement Firestore:** Create the `FirestoreRepository` and data models (`user_model.dart`, `day_model.dart`, `session_model.dart`).
4.  **Create UI:**
    *   **Home Screen:** Build the main dashboard with buttons for the tests and data sync.
    *   **Reaction Time Test Screen:** Implement the PVT-lite test.
    *   **Go/No-Go Test Screen:** Implement the Go/No-Go test.
5.  **Add Services:** Create a `LoggingService` for the debug log panel.
6.  **Error Handling:** Implement basic error handling and display messages in the UI.
7.  **Instructions:** Provide detailed instructions for running the app on an iOS simulator and connecting to Firebase.

