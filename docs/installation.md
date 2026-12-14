# Installing and uninstalling Stufe

Stufe is an Android app. It needs no account, no network and no
server: everything it does works offline on the phone.

## What you need

- An Android phone with Android 7.0 (API 24) or newer.
- A 64-bit ARM processor (arm64-v8a). The release APK is built for arm64
  only (`--target-platform android-arm64`), which covers phones from the
  last several years.
- About 30 MB of free space. The v1.1.0 release APK is 27.59 MB
  (`docs/VERSIONS.md`).
- Optional: a German text-to-speech voice for listening exercises, and
  German offline speech recognition for "Say it". Stufe works without
  both; see [After installing](#after-installing).
  "Say it" may still use the recogniser's online service; see **Privacy**
  in the [user guide](user-guide.md).

## Install

### From Google Play

Not available yet. A Play listing is planned for the НОИТ submission
(`docs/WORKPLAN.md` → milestone "NOIT: submission"). When it exists, its
address will be in [`online-addresses.md`](online-addresses.md).

### From the APK file

Each release has a signed APK on the project's GitHub releases page,
named `stufe-vX.Y.Z-arm64.apk`, with a `.sha256` file next to it. The
newest is `stufe-v1.1.0-arm64.apk` (2026-10-04). The repository is
public since 2026-12-07, so the APK can be downloaded from
https://github.com/YYN192/german/releases; the НОИТ archive also
carries it (see [`online-addresses.md`](online-addresses.md)).

1. Copy the APK to the phone, or download it on the phone.
2. Optional: check the file. On a computer,
   `shasum -a 256 stufe-v1.1.0-arm64.apk` must print the value in the
   `.sha256` file.
3. On the phone, open the APK in the file manager.
4. Android asks to allow "Install unknown apps" for the file manager (or
   browser). Allow it for that app only.
5. Tap **Install**, then **Open**.

### With a computer (adb)

With USB debugging turned on (Settings → About phone → tap "Build
number" seven times → Developer options → USB debugging):

```bash
adb install -r stufe-v1.1.0-arm64.apk
```

`-r` updates an installed Stufe in place and keeps its data. Over Wi-Fi
(Android 11+), pair once in Developer options → Wireless debugging:

```bash
adb pair PHONE_IP:PAIRING_PORT    # asks for the 6-digit code
adb connect PHONE_IP:PORT
adb install -r stufe-v1.1.0-arm64.apk
```

## After installing

- **No sign-up.** Stufe opens on the Today page and is ready to use.
- **German voice (optional).** If no German text-to-speech voice is
  installed, Today shows a banner. Install one in Android Settings →
  System → Languages → Text-to-speech → Google Speech Services → Install
  voice data → German. Or switch to the voices built into Stufe: Settings
  → Speech → Voice → Stufe voices.
- **Microphone (optional).** The first "Say it" asks for the microphone.
  Refusing turns the speaking steps off and changes nothing else.
- **Reminder (optional).** Settings → Reminder → Daily reminder asks for
  the notification permission on Android 13 and newer.

## Update

Install the newer APK over the old one (open it, or `adb install -r`).
Progress is kept, as long as the new APK is signed with the same key as
the installed one. Android refuses an update signed with a different
key; your data stays safe, but the update does not install. Never
uninstall to get around that, because uninstalling deletes your progress.
Export a backup first (below).

## Uninstall

**Uninstalling deletes all progress on the phone.** Stufe has no account
and no server copy, so export a backup first if you may want it back:
Settings → Your data → **Export backup** (share the file to Files, Drive
or e-mail) or **Save backup to device**.

Then remove the app in any of these ways:

- Long-press the Stufe icon → **App info** → **Uninstall**.
- Android Settings → Apps → Stufe → **Uninstall**.
- With a computer: `adb uninstall dev.yyn192.stufe`.

What stays on the phone afterwards: only backup files you exported
yourself. Delete them in the file manager if you do not need them.

To come back later: install Stufe again, then Settings → Your data →
**Import backup** and pick the file. Due dates are restored exactly
(tested in `test/features/backup/backup_test.dart`).

Developers who ran the phone benchmarks also have a second app,
`dev.yyn192.stufe.perf` ("Stufe" with a `.perf` id). Remove it with
`adb uninstall dev.yyn192.stufe.perf`. It never shares data with Stufe.

## Build from source

You need Flutter 3.50.3 (stable, Dart 3.14) and the Android SDK.

```bash
git clone https://github.com/YYN192/german.git
cd german
flutter pub get
flutter run                     # debug build on an emulator or phone
```

Release APK, as shipped:

```bash
flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info=build/symbols \
  --extra-gen-snapshot-options=--strip
# → build/app/outputs/flutter-apk/app-release.apk
```

Without the maintainer's signing configuration the release build is
signed with your local debug key, which is fine for installing on your
own phone. `bash tool/ci/check_release_apk.sh APK 28.5` runs the same
checks as CI: no `INTERNET` permission, 16 KB alignment, size, and no
debug symbols in `libapp.so`.

### From the НОИТ archive

The archive keeps the folders the regulation asks for (`src/` is the
app's `lib/`, `tests/` holds `test/`, `integration_test/` and
`test_driver/`). Flutter needs its own layout to build, so the archive
also has `source/stufe-<commit>.zip`: the complete repository at the
submitted commit. Unzip it and follow "Build from source" from
`flutter pub get`.
