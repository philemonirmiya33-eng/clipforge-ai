# Appcircle setup — ClipForge AI

This repository is a Flutter Android project. Appcircle's build profile, configuration, signing identity, workflow, and trigger are created in the Appcircle dashboard; they are not automatically created by committing a repository file.

## 1. Create the build profile

- Open Appcircle > Build > New profile.
- Profile name: `ClipForge AI Android`.
- Target OS: `Android`.
- Target platform: `Flutter`.
- Connect GitHub repository: `philemonirmiya33-eng/clipforge-ai`.
- Select branch: `main`.

## 2. Create the build configuration

Create a configuration named `Android Release APK`.

- Project directory: repository root (the directory containing `pubspec.yaml`).
- Build mode: `Release`.
- Output type: `APK`.
- Flutter version: select Flutter `3.29.3` (the version pinned in `.fvmrc` and used by the other CI workflows).
- Java: use Java 17 if the runner exposes a Java version setting.

The Flutter Android build step requires the Flutter project directory and output type. Release is the default build mode.

## 3. Configure the workflow

Keep the Git Clone step first. Add a Custom Script step before **Flutter Build for Android**:

```bash
bash tool/appcircle_prepare.sh
```

Then configure **Flutter Build for Android** with:

- Flutter project directory: repository root.
- Output type: APK.
- Build mode: Release.

The preparation script checks for the Android Gradle wrapper. If it is missing, it generates Android platform scaffolding with Flutter, then resolves packages, runs `flutter analyze`, and runs `flutter test`.

## 4. Signing

For an installable test APK, begin with the unsigned build if Appcircle allows it for your selected workflow. For distribution through Google Play or a production release, create or upload an Android keystore in Appcircle's Android Keystores / Signing settings and select it in the configuration.

Never commit a keystore, signing password, API key, or service credential to Git.

## 5. Triggers and artifacts

Start with a manual build. After it succeeds, optionally add an On Push trigger for the `main` branch. Download the APK from the successful build's artifacts.

## Important app status

A successful APK build only proves that the current Flutter starter compiles. It does not mean the planned AI features are implemented. Actual video trimming/rendering, speech transcription, highlight detection, subtitle rendering, AI copy generation, and direct social publishing still require implementation and service integrations.
