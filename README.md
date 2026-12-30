# ClipForge AI

ClipForge AI is a Flutter-based Android video editor starter project.

## Current app capabilities

- Import a local video and preview playback.
- Select a proposed clip in/out range in the editor UI.
- Enter or paste caption/subtitle text.
- Create editable starter social descriptions and hashtags.
- Share the original selected video using Android share targets.

## Not yet implemented

This repository is an early app starter, not a finished AI video editor. It does **not** currently render trimmed clips, burn subtitles into video, transcribe speech, detect highlights, call an AI model, or publish directly to social networks. The social-copy button creates a local template rather than an AI-generated result.

## Requirements

- Flutter stable (Dart 3.3 or newer).
- Java 17 for Android builds.
- Android SDK and Android platform tools.
- Git access to this repository.

## Run locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Build an APK with Appcircle

The repository includes `tool/appcircle_prepare.sh` to prepare the Android platform files when the Gradle wrapper is not present, then install dependencies and run static analysis and tests.

1. In Appcircle, create a build profile named **ClipForge AI**.
2. Select **Android** as the target OS and **Flutter** as the target platform.
3. Connect this GitHub repository and select the `main` branch.
4. Create a configuration. In the Config tab, set the Flutter project directory to the repository root (the folder containing `pubspec.yaml`).
5. Select **Release** as the build mode and **APK** as the output type.
6. In Workflows, add a **Custom Script** step before **Flutter Build for Android** and run:

   ```bash
   bash tool/appcircle_prepare.sh
   ```

7. Keep the **Flutter Build for Android** step after the preparation step. It should use the project root, APK output, and release mode.
8. Save the configuration and start a build.

For a test APK, Appcircle can build without a release keystore. For store distribution, configure an Android keystore in Appcircle's Signing settings. Never commit keystores, passwords, or API keys to this repository.

See [Appcircle's Flutter Android build guide](https://docs.appcircle.io/build/platform-build-guides/building-flutter-applications).

## Other CI build options

- **GitHub Actions:** workflow at `.github/workflows/android-apk.yml`. Open the repository's Actions tab and run **Build ClipForge AI APK**.
- **Codemagic:** workflow at `codemagic.yaml`. Select `android-release`.

Both workflows upload or collect `build/app/outputs/flutter-apk/app-release.apk`.

## Secrets and configuration

Copy `.env.example` only as a reference for future integrations. Do not commit real secrets. Add credentials as secret environment variables in Appcircle, GitHub Actions, or Codemagic when backend/API integrations are implemented.

## Android application ID

`com.clipforge.ai`
