#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${AC_REPOSITORY_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$ROOT_DIR"

if ! command -v flutter >/dev/null 2>&1; then
  echo "ERROR: Flutter is not installed or is not available on PATH."
  exit 1
fi

if [ ! -f pubspec.yaml ]; then
  echo "ERROR: pubspec.yaml was not found in $ROOT_DIR."
  exit 1
fi

# The source repository may not contain the generated Gradle wrapper.
# Generate Android platform scaffolding only when the wrapper is absent.
if [ ! -f android/gradlew ] || [ ! -f android/gradle/wrapper/gradle-wrapper.jar ]; then
  echo "Android Gradle wrapper is missing; generating Flutter Android platform files."
  flutter create --platforms=android --org com.clipforge --project-name ai .
fi

echo "Resolving Flutter packages..."
flutter pub get

echo "Running Flutter static analysis..."
flutter analyze

echo "Running Flutter tests..."
flutter test

echo "Project preparation completed."
