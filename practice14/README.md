# practice14 — Ship It

The users app leaves the laptop: a signed release APK with its own id, version,
icon, splash, a host baked in at build time and an About screen that says which
build you are holding.

**Try it on your phone:** download `app-arm64-v8a-release.apk` from the
[GitHub Release v1.0.1](https://github.com/aknurabdimalik/flutter1/releases/tag/v1.0.1) and open it on an Android phone.

## Structure

```
lib/
  main.dart                     — chooses the repository (Env.useFakes) and starts the app
  app.dart                      — MaterialApp, theme
  core/env.dart                 — the ONLY file with fromEnvironment
  core/api_client.dart          — HTTP, takes host: from outside
  core/dev_settings.dart        — debug-only host override (shared_preferences)
  domain/user.dart              — the User model
  domain/user_repository.dart   — the contract (interface)
  data/http_user_repository.dart — real network + offline cache
  data/fake_user_repository.dart — two hard-coded users
  presentation/users_screen.dart — list, Offline view
  presentation/settings_screen.dart — Profile photo, About, Developer: API host (debug only)
  presentation/about_screen.dart — version, build mode, env, host, licenses
  presentation/photo_screen.dart — Take photo with camera permission
env/local.json, env/prod.json   — build-time configuration
assets/icon, assets/splash      — icon and splash sources
```

## Four ways to run

```bash
# 1. Defaults (ENV=local, host = jsonplaceholder.typicode.com)
flutter run

# 2. No network at all — two fake users
flutter run --dart-define=USE_FAKES=true

# 3. Local environment from a file
flutter run --dart-define-from-file=env/local.json

# 4. Production release
flutter build apk --release --dart-define-from-file=env/prod.json
```

Staging example: `flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid`

## The release command

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

The APK for a phone: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.
It is archived together with its symbols in `releases/1.0.1+2/` (gitignored) and
attached to the GitHub Release.

## Pre-release checklist (14 boxes, Lecture 14)

### Identity and version

- [x] 1. applicationId / bundle id is final, reverse-domain — `kz.aknur.users` in `android/app/build.gradle.kts`
- [x] 2. version: name bumped if users should notice; +N bumped always — `version: 1.0.1+2` in `pubspec.yaml`, Gradle reads `flutter.versionCode`
- [x] 3. app name and icon are yours, not "lab2" and the Flutter logo — `android:label="Users"`, `CFBundleDisplayName`, `dart run flutter_launcher_icons`
- [x] 4. splash configured for Android 12+ — `dart run flutter_native_splash:create` (`android_12:` block in pubspec)

### Code and config

- [x] 5. flutter analyze: 0; dart format: clean; flutter test: green — `flutter analyze`, `dart format .`, `flutter test`
- [x] 6. no print(); logs gated by kDebugMode — `grep -rn "print(" lib/` prints nothing
- [x] 7. no secrets in code or repo; env file gitignored — `.gitignore` (`*.jks`, `android/key.properties`, `env/*.local.json`); `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [x] 8. permissions: only what you use; iOS usage strings written — INTERNET + CAMERA in `AndroidManifest.xml`, `NSCameraUsageDescription` in `Info.plist`
- [x] 9. https only; timeout on every request — `lib/core/api_client.dart` (`https` in release, `.timeout(10 s)`)

### Build and test

- [x] 10. release build with the production --dart-define — `--dart-define-from-file=env/prod.json`
- [x] 11. --obfuscate + --split-debug-info; symbols archived with the build — `releases/1.0.1+2/symbols/`
- [ ] 12. installed from the APK on a real phone, on mobile data — no Android phone: installed from the APK on the Pixel 8 emulator (arm64); GitHub Release v1.0.1 → `screenshot_release_page.png`
- [x] 13. first launch, offline launch, a denied permission, rotate — checked on the emulator (NOTES.md, Level 5)
- [x] 14. About screen shows the right version and host — `screenshot_about_release.png` (`1.0.1 (2) · release · prod · jsonplaceholder.typicode.com`)

Signed with my upload key, not debug: `keytool -printcert` output in NOTES.md.

## Screenshots

| About (emulator, release) | GitHub Release |
|---|---|
| ![about](screenshot_about_release.png) | ![release](screenshot_release_page.png) |

## Checks

```bash
flutter analyze
dart format .
flutter test
grep -rn fromEnvironment lib/                    # only lib/core/env.dart
grep -rn "print(" lib/                            # prints nothing
grep -rn -e "package:http" -e "/data/" lib/presentation/   # layer grep: prints nothing
```
