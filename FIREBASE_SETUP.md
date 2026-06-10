# Firebase Setup Guide for Project NEHA

This project requires manual Firebase configuration since it uses **Phone Authentication** and **Firestore**.

## Step 1: Create a Firebase Project
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add Project** and name it `Project NEHA`.
3. Disable Google Analytics if not needed, then click **Create Project**.

## Step 2: Enable Authentication & Firestore
1. In the sidebar, go to **Authentication** > **Get Started**.
2. Go to **Sign-in method**, select **Phone**, and click **Enable**.
3. Go to **Firestore Database** > **Create Database**.
4. Choose **Start in test mode** (for MVP development) or **Production mode** (and configure rules).
5. Select a location near you and click **Done**.

## Step 3: Add Platform Apps
### For Android:
1. Click the Android icon in Project Overview.
2. Register the app with package name `com.example.project_neha`.
3. Download `google-services.json`.
4. Place it in `android/app/`.

### For iOS:
1. Click the iOS icon in Project Overview.
2. Register the app with bundle ID `com.example.projectNeha`.
3. Download `GoogleService-Info.plist`.
4. Place it in `ios/Runner/` (and add it via Xcode if possible).

## Step 4: Add SHA-1 Fingerprint (Crucial for Phone Auth)
1. On your local machine, run:
   ```cmd
   keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
   ```
2. Copy the **SHA-1** fingerprint and add it to your Android App settings in the Firebase Console.

## Step 5: Run the App
1. Ensure your Flutter environment is ready.
2. Run `flutter pub get`.
3. Run `flutter run`.

> [!IMPORTANT]
> Since this project was created manually without the `flutter create` command, you may need to run `flutter create .` in the project directory first to generate the native `android/` and `ios/` folders if they don't exist.
