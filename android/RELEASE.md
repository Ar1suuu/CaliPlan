# Release signing

Release builds use a private keystore. None of these files belong in git:
`android/key.properties`, `*.jks` and `*.keystore` are already ignored.

## 1. Create the keystore (once)

Run this outside the repository and keep the file somewhere safe:

```bash
keytool -genkeypair \
  -v \
  -keystore ~/keystores/caliplan-release.jks \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias caliplan
```

## 2. Point the build at it

Create `android/key.properties`:

```properties
storeFile=/Users/you/keystores/caliplan-release.jks
storePassword=your-store-password
keyAlias=caliplan
keyPassword=your-key-password
```

`android/app/build.gradle.kts` loads this file when it exists and signs the
release build with it. Without the file the release build falls back to the
debug key so `flutter run --release` still works.

## 3. Build

```bash
flutter build apk --release
# or, for Play Store uploads:
flutter build appbundle --release
```

The output is under `build/app/outputs/`.

## Checklist

- [ ] Keystore backed up outside the repo
- [ ] `key.properties` not staged (`git status` is clean of it)
- [ ] Version bumped in `pubspec.yaml`
- [ ] `flutter analyze` and `flutter test` pass
- [ ] APK installed on a device and the demo flow walked through
