# redcross_connect

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Android app

The app is supported on Android phones and tablets. Android builds require the
Android SDK. iOS and other non-Android platforms are not supported.

Build an installable APK:

```powershell
flutter build apk --release
```

Build an Android App Bundle for Google Play:

```powershell
flutter build appbundle --release
```

## Preview in VS Code Mobile Preview

The app can also be previewed as a development-only web app in the VS Code
Mobile Preview extension. The extension displays a device-sized viewport; it
does not run a native Android emulator. Production builds are Android-only.

1. Open the repository root in VS Code and install the **Mobile Preview**
   extension.
2. Select **Terminal: Run Task** from the Command Palette, then choose
   **Flutter: Start Mobile Preview web server**.
3. In the Mobile Preview panel, open `http://127.0.0.1:7357`.

Leave the task running while previewing. Stop it with `Ctrl+C` in its terminal.
Flutter needs free disk space to compile the web app.
