# CraveMe - Project Blueprint

## 1. Overview

CraveMe is a Flutter-based mobile application designed to allow users to discover, save, and manage their favorite food or restaurant findings. The application is built with a security-first approach, leveraging Firebase for its backend services, including authentication, database, and security.

**Core User Goal:** To provide a simple, intuitive, and secure way for users to maintain a personal list of favorite places or dishes.

## 2. Architecture & Design

### 2.1. Frontend

*   **Framework:** Flutter
*   **State Management:** Provider (planned for theme and user state)
*   **Routing:** GoRouter (recommended for future navigation needs)
*   **Core Feature:** A screen displaying a user's list of favorites, fetched from Firestore.

### 2.2. Backend (Firebase)

*   **Project ID:** `craveme-3b458`
*   **Primary Database:** Cloud Firestore
*   **Authentication:** Firebase Authentication (planned, user sign-in is a prerequisite for data access)
*   **Security Layer 1 (Data Rules):** Firestore Security Rules
*   **Security Layer 2 (Client Verification):** Firebase App Check

## 3. Implemented Features & Configuration (v1.0)

This section documents the foundational setup and security implementations.

### 3.1. Firebase Project Setup

*   **Project Initialization:** A new Firebase project (`craveme-3b458`) was created and linked to the Flutter application.
*   **Android App ID:** The Android `applicationId` was corrected and unified to `com.zeloff.craveme` across all relevant configuration files (`build.gradle.kts`, `AndroidManifest.xml`).
*   **Firebase Configuration File:** The correct `google-services.json` corresponding to the new project was added to the `android/app` directory.
*   **Gradle Dependencies:** The project's Gradle files (`settings.gradle.kts` and `app/build.gradle.kts`) were updated to include the necessary Google Services plugin and Firebase BoM (Bill of Materials) for `auth`, `firestore`, and `analytics`.

### 3.2. Firestore Security Rules

*   **Objective:** To ensure data privacy and prevent unauthorized data access between users.
*   **Implementation:** Deployed `firestore.rules` to enforce that authenticated users can only read and write to their own `favorites` sub-collection, which is nested under their unique user ID (`userId`).
*   **Rule Snippet:**
    ```
    rules_version = '2';
    service cloud.firestore {
      match /databases/{database}/documents {
        // Users can only access their own favorites sub-collection.
        match /users/{userId}/favorites/{document=**} {
          allow read, write: if request.auth != null && request.auth.uid == userId;
        }
      }
    }
    ```

### 3.3. Firebase App Check

*   **Objective:** To protect the backend from abuse and ensure that requests only come from a genuine, unmodified version of the Android application.
*   **Provider:** **Play Integrity** was selected as the attestation provider for Android.
*   **Configuration:**
    1.  The debug SHA-256 fingerprint for the development environment was generated.
    2.  The Android app `com.zeloff.craveme` was registered in the App Check section of the Firebase Console.
    3.  The SHA-256 key was added to the app registration.
    4.  **Enforcement:** App Check enforcement was **ACTIVATED** for both **Cloud Firestore** and **Cloud Storage**, effectively blocking any unverified requests.
*   **Flutter Integration:** The `firebase_app_check` package was added to `pubspec.yaml`, and activation code was added to `lib/main.dart`.

## 4. Current State & Next Steps

*   **Current State:** The application is in a secure, foundational state. The backend is locked down, and the client is correctly configured. The app currently displays a placeholder UI.
*   **Next Steps:**
    1.  Implement the user authentication flow (e.g., Login/Register screen).
    2.  Build the UI for displaying the list of favorites from Firestore.
    3.  Create the functionality for users to add, edit, and delete their favorites.
    4.  Develop a modern and intuitive theme and UI/UX design.

This document will be updated as new features are added and architectural decisions are made.
