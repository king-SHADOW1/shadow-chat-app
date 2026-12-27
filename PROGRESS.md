# Shadow Chat — status 2026-12-27
Branch: redesign-whatsapp-telegram @12605d0 pushed to origin.
- v5 redesign complete, flutter analyze 0 errors, tests pass.
- Local debug APK built: build/app/outputs/flutter-apk/app-debug.apk (161MB, debug=all ABIs).
- GitHub Actions workflow (.github/workflows/build.yml): release --split-per-abi --split-debug-info --obfuscate + Gradle minify/shrinkResources (android/app/build.gradle.kts, proguard-rules.pro).
- Run 52078341847 FAILED: GitHub flutter-action pulled Flutter 3.50.4 requiring Gradle >=9.3.1, project has Gradle 8.13/AGP 8.9.1/Kotlin 2.1.0.
- FIX applied: pin flutter-version: '3.38.5' in workflow (matches local /tmp/flutter-sdk, Dart 3.10.4). Pending: commit+push, watch run, report arm64 APK size + artifact links to user (Arabic).
- Repo: king-SHADOW1/shadow-chat-app. Firebase NOT configured (empty options, local mode) — see FIREBASE_SETUP.md.
- flutter_webrtc removed from pubspec (incompatible); calls show "coming soon" snackbar.
