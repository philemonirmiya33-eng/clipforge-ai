# ClipForge AI

AI-assisted Flutter video clipping app for Android.

## Starter features
- Import a local video and preview playback.
- Select a proposed clip in/out range in the editor UI.
- Enter or paste caption/subtitle text.
- Draft starter social descriptions and hashtags.
- Share the original selected video with Android share targets.
- Codemagic workflow for analysis, tests, and a release APK.

## Not yet implemented
This starter does **not** render trimmed clips, burn subtitles into video, transcribe speech, detect highlights, or call an AI model. Those require a media-processing pipeline and an AI backend. The social-copy button currently creates a local template, not an AI-generated result.

## Run locally
1. Install Flutter stable and Android SDK.
2. Run `flutter pub get`.
3. Run `flutter run` on an Android device or emulator.

## Build with Codemagic
1. Add this GitHub repository to Codemagic.
2. Select the `android-release` workflow from `codemagic.yaml`.
3. Start a build. The release APK is collected from:
   `build/app/outputs/flutter-apk/app-release.apk`

The workflow builds an unsigned release APK. Configure Android release signing in Codemagic before distributing it through stores.

## Android application ID
`com.clipforge.ai`
