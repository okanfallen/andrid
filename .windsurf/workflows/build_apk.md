---
description: Build the Idle RPG Android APK
---

# Build APK

Steps to build a release APK for the Idle RPG Flutter project on Windows.

## 1. Install Android SDK

If Android Studio is not installed, download and install it from:
https://developer.android.com/studio

During the first launch, install the Android SDK components.

## 2. Set ANDROID_HOME

The default SDK location is usually:

```
C:\Users\<username>\AppData\Local\Android\Sdk
```

Add it as a system environment variable named `ANDROID_HOME`.

## 3. Configure Flutter

Open a terminal and tell Flutter where the Android SDK is:

```powershell
flutter config --android-sdk %ANDROID_HOME%
```

Then accept the Android licenses:

```powershell
flutter doctor --android-licenses
```

## 4. Build the APK

Run the release build:

```powershell
flutter build apk
```

## 5. Find the APK

The release APK is produced at:

```
build\app\outputs\flutter-apk\app-release.apk
```
