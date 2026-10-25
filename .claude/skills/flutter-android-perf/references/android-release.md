# Android release engineering for Flutter

Verify every claim here against the built artifact, not the source files.
Flutter's Gradle plugin and merged plugin manifests change what ships.

## Signing (never commit secrets)

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA \
  -storetype JKS -keysize 2048 -validity 10000 -alias upload
```

`android/key.properties` (gitignored; add `key.properties` and `*.jks` to
`android/.gitignore` before creating it):

```properties
storePassword=…
keyPassword=…
keyAlias=upload
storeFile=/Users/<you>/upload-keystore.jks
```

`android/app/build.gradle.kts`:

```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) load(FileInputStream(f))
}

android {
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
    buildTypes {
        release {
            // Fall back to debug signing when no key.properties exists, so
            // `flutter build apk --release` still works on a fresh clone.
            signingConfig = if (keystoreProperties.isEmpty)
                signingConfigs.getByName("debug")
            else signingConfigs.getByName("release")
        }
    }
}
```

The agent must not create or handle real passwords. Generate the keystore
only when the user asks, let the user type the passwords, and never echo
them into logs, commits or chat.

## Shrinking and obfuscation

- R8 code shrinking is on by default for Flutter release builds
  (`--no-shrink` disables it). Confirm in the build log or by APK size.
- Dart obfuscation: `flutter build apk --release --obfuscate
  --split-debug-info=build/symbols/<version>`. Keep that directory (outside
  git) per release; `flutter symbolize -i <stacktrace> -d <symbols>` needs it.
- If a plugin breaks under R8, add a targeted `-keep` rule in
  `android/app/proguard-rules.pro` for that plugin's classes only.

## Size levers, biggest first (for a typical offline Flutter app)

1. **One ABI per APK** for sideloading (`--split-per-abi` or
   `--target-platform android-arm64`); App Bundle for Play (Play splits by
   ABI/density).
2. **Bundled fonts**: subset. Example with fontTools (`pip install fonttools
   brotli` in a venv, not system Python):
   ```bash
   pyftsubset NotoSans-Regular.ttf \
     --unicodes="U+0000-00FF,U+0100-017F,U+0180-024F,U+0250-02AF,U+02B0-02FF,U+0300-036F,U+1E00-1EFF,U+2000-206F,U+20AC,U+2190-21FF,U+2212,U+25A0-25FF" \
     --layout-features='*' --output-file=NotoSans-Regular.subset.ttf
   ```
   Then add a test that collects every character from every content JSON
   file and every UI string, and asserts each has a glyph in the subset
   (read the font's `cmap` in the test, or check with fontTools in a tool
   script run by CI). Also verify on device that IPA and umlauts render.
3. Only the font weights/styles actually used. Grep the theme for
   `FontWeight`/`FontStyle.italic` before shipping four weights.
4. Data packages with embedded databases (e.g. `timezone`): import the
   smallest data file that covers the need (`package:timezone/data/latest_10y.dart`
   instead of `latest.dart` or `latest_all.dart`, if 10 years of rules suffice).
5. Images: WebP, correct resolution buckets. Vector icons over PNGs.

## Manifest and permissions

- Remove permissions the app must never have in `src/release/AndroidManifest.xml`
  with `tools:node="remove"`.
- Dump the real list from the APK every release (`aapt2 dump permissions`).
  Plugins add things like `VIBRATE`, `POST_NOTIFICATIONS`,
  `RECEIVE_BOOT_COMPLETED`, `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
  (the last is an AndroidX artifact, harmless).
- `android:allowBackup="false"` stops OS cloud backup. Decide deliberately:
  with an in-app export, false is fine; document it.

## Launch experience

- Android 12+ always shows the system splash (app icon on
  `windowSplashScreenBackground`). Create `res/values-v31/styles.xml` and
  `res/values-night-v31/styles.xml` for `LaunchTheme` with
  `android:windowSplashScreenBackground` set to the app's background colour
  and `android:windowSplashScreenAnimatedIcon` set to the foreground icon.
- Pre-12: `launch_background.xml` uses the same colour (not the template's
  `@android:color/white`), with a night variant in `drawable-night/`.
- `NormalTheme`'s `windowBackground` should match the first Flutter frame's
  scaffold colour so there is no flash between the splash and the first frame.

## Platform behaviours to verify on a real device

- **Edge-to-edge** (enforced for targetSdk 35+ on Android 15+): no content
  under the status bar or navigation bar in any screen, sheet or dialog;
  test gesture navigation and 3-button navigation.
- **Predictive back** (Android 14+ gesture preview; on by default for apps
  targeting recent SDKs): confirm `PopScope`-guarded screens (unsaved forms,
  running sessions) still ask before leaving and that the back preview
  animation doesn't reveal a stale screen.
- **Notifications on OEM skins** (HyperOS/MIUI, One UI): the reminder may be
  delayed or dropped under battery optimisation. Document the user-side
  setting ("No restrictions" battery mode, autostart) in the handoff; don't
  add exact-alarm permissions for a gentle reminder.
- **Text-to-speech/speech recognition**: voices and offline packs differ by
  OEM; test with none installed, one voice, several voices.
- **Font scale** 1.3×–2.0× and display size "large": no overflow.

## 16 KB page size

- Play blocks updates of apps that aren't 16 KB compatible from
  2027-02-01. Flutter's own engine is built compatible; third-party plugins
  with native code must be too.
- Check: `zipalign -c -P 16 -v 4 <apk>` → "Verification successful", and in
  Android Studio's APK Analyzer the `lib/*.so` alignment column. Test on a
  16 KB emulator image (Android 15+ "16 KB page size" system image) when
  available.

## Versioning

- `pubspec.yaml` `version: x.y.z+N`: `N` (versionCode) must increase for
  every build that will be installed over the previous one.
- With `--split-per-abi`, Flutter offsets versionCode per ABI automatically.
