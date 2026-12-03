# NOTES — Practice 14: Ship It

## Level 1 — Identity and version

`version: 1.0.1+2` in `pubspec.yaml` has two halves:

| Half | Name on Android | Who reads it | Rule |
|---|---|---|---|
| `1.0.1` | `versionName` | **People** — the store page, the About screen, support | Semantic: MAJOR.MINOR.PATCH, changes when you decide |
| `+2` | `versionCode` | **The store / the system** — an integer that decides "is this newer?" | **Must go up on EVERY upload**, otherwise the store refuses the build |

Gradle reads both from pubspec (`flutter.versionCode`, `flutter.versionName`),
so I change only one file. Experiment: when I hard-coded `versionCode = 1` and set
pubspec to `+3`, About still said `(1)` — that is the "third upload rejected" bug
from the lecture. I put `flutter.versionCode` back.

`applicationId = kz.aknur.users` — the identity of the app. If it changes, the
store and the phone see a completely different app.

## Level 2 — A key you never commit

- Keystore: `upload-keystore.jks`, alias `upload`, RSA 2048, validity 10000 days.
- It lives **outside the project**, in my user folder.
- Backup: a copy in my personal Google Drive (folder `keys/`) and on a USB flash drive.
  The passwords are in my password manager, NOT here.

`keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk` output
(the important part — it is my key, not "Android Debug"):

```
Signer #1:

Certificate #1:
Owner: CN=Aknur, OU=Students, O=Aknur, L=Almaty, ST=Almaty, C=KZ
Issuer: CN=Aknur, OU=Students, O=Aknur, L=Almaty, ST=Almaty, C=KZ
Signature algorithm name: SHA384withRSA
Subject Public Key Algorithm: 2048-bit RSA key
```

**What could a classmate do if I had committed the key + password + applicationId?**
Build an app with the same `applicationId`, sign it with MY key and publish it as an
"update" of my app. Phones would install it over mine, with access to my users'
data — the system trusts the signature. It could also be used to impersonate me
as the developer.

**What Play App Signing changes:** Google keeps the real *app signing key*; my key
becomes only an *upload key*. If the upload key leaks or is lost, I ask Google to
reset it and the app can still be updated. Without Play App Signing a lost key =
the app can never be updated again.

**Two commands that scrub a file from git history:**

```bash
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push origin --force --all
```

(After that — the key is still compromised: generate a new one / reset the upload key.)

## Level 3 — Environments

**Why the developer host switch cannot be done with `fromEnvironment`:**
`String.fromEnvironment` is a *compile-time constant*. The value is baked into the
binary when `flutter build` runs and cannot change while the app is running. A
tester who wants another host at runtime needs a value stored on the device —
`shared_preferences`.

**Why it must never be visible in a release build:** a real user (or an attacker)
could point the app at any server — a fake one that steals data or shows wrong
content, and support would never know which server a user is on. It is gated by
`kDebugMode`, which is `const false` in release, so the compiler removes the tile
and the override code from the release binary entirely.

Broken on purpose: a release built **without** `env/prod.json` shows
`· release · local · jsonplaceholder.typicode.com` in About — one line tells me the
env file was forgotten. With a local host like `10.0.2.2:8080` the list on a real
phone would be empty (10.0.2.2 exists only inside the emulator).

## Level 4 — Icon, splash, name

- Icon: `assets/icon/icon.png` (1024×1024, no alpha) + `icon_foreground.png` for the adaptive icon.
- Splash: `assets/splash/splash.png` and `assets/splash/android12.png` (1152×1152, icon inside a 768 circle).
- Name: `android:label="Users"`, `CFBundleDisplayName = Users`.
- Without `INTERNET` in the main manifest the release build shows the Offline view instantly and forever —
  the debug manifest had added the permission for me.

## Level 5 — The release

APK sizes (my build):

| Build | File | Size     |
|---|---|----------|
| `flutter build apk --debug` | `app-debug.apk` | ≈ 152 MB |
| `--release --split-per-abi --obfuscate` | `app-arm64-v8a-release.apk` | ≈ 16 MB  |

Debug is huge because it contains the JIT engine, debug info and all three CPU architectures.

Archive: `releases/1.0.1+2/app-arm64-v8a-release.apk` + `releases/1.0.1+2/symbols/`
(gitignored — symbols belong to exactly one build).

**A crash log without symbols** looks like meaningless addresses:

```
*** *** *** *** *** *** *** *** *** *** *** *** *** *** *** ***
pid: 12345, tid: 12345, name: io.flutter.ui
#00 abs 0x00000071d2a6c3f8 virt 0x00000000002ac3f8 _kDartIsolateSnapshotInstructions+0x1a43f8
#01 abs 0x00000071d2a6b0e4 virt 0x00000000002ab0e4 _kDartIsolateSnapshotInstructions+0x1a30e4
```

**The command that turns it back into file names and lines:**

```bash
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

`.aab` (`flutter build appbundle`) — the format for Google Play; it cannot be installed
on a phone directly, the store builds the APKs from it.

Phone test: I don't have an Android phone, so I installed the release APK from the file
on the Pixel 8 emulator (arm64). First launch ✓, airplane-mode launch shows the saved list ✓,
Take photo with denied permission shows a message, no crash ✓, rotation ✓,
About: `1.0.1 (2) · release · prod · jsonplaceholder.typicode.com` ✓.
