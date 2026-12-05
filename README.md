# SPZ FS (field_ops_app)

Flutter mobile app for field operations: tickets, approvals, assignment and NCR workflows.

## Run (development)

```
flutter pub get
adb reverse tcp:4000 tcp:4000   # phone's localhost:4000 -> this computer's port 4000
flutter run
```

Debug builds use the local backend at `http://localhost:4000`; release builds use
`https://dashboard.spowerz.io/api` (see `lib/core/network/api_config.dart`).
Plain HTTP is allowed in debug builds only. Re-run `adb reverse` after reconnecting the phone.

## Release build

### One-time: upload key

Google Play needs every release signed with your upload key. Run this once on the
machine that builds releases (Windows PowerShell, from the project folder):

```
powershell -ExecutionPolicy Bypass -File android\create-upload-keystore.ps1 -Build
```

It asks for a password, creates the keystore at `%USERPROFILE%\keys\spowerz-field-upload.jks`
(outside the project), writes `android/key.properties` (gitignored), prints the certificate
fingerprints and builds the `.aab`. **Back up the keystore file and its password** - every
future update must be signed with the same key. Building a release App Bundle without
`android/key.properties` stops with an error, so a debug-signed bundle can't be uploaded by
mistake; `flutter run --release` on a phone still works without it.

### Play App Signing (Play Console, first upload)

1. Create the app in Play Console with package name `com.spz.field_ops_app`.
2. Testing > Internal testing > Create new release. When asked about app signing, keep
   **"Let Google create and manage my app signing key"** (Play App Signing), then upload
   `build/app/outputs/bundle/release/app-release.aab`.
3. Setup > App signing: note the **app signing key** SHA-1/SHA-256 that Google shows - add
   them (and the upload key's) in Firebase Console > Project settings > your Android app.

With Play App Signing, a lost upload key can be reset through Play Console support; the
key that signs what users install stays safely with Google.

### Every release

Bump `version:` in `pubspec.yaml` (eg. `1.0.1+2` - the number after `+` must go up
every upload), then:

Release builds are shrunk and obfuscated by R8 (`android/app/proguard-rules.pro`), and the
Dart code is obfuscated too. Keep the `build/symbols` folder for every build you ship -
it is needed to read Dart stack traces in Crashlytics.

```
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Upload the Dart symbols to Crashlytics (needs the Firebase CLI, `npm i -g firebase-tools`):

```
firebase crashlytics:symbols:upload --app=1:117127291415:android:9b9c382393de42bd917252 build/symbols
```

To try a release build on a connected phone before uploading:

```
flutter run --release
```

## Release test checklist (real devices)

Test on at least one Android 16 phone and one older phone (Android 10-12), using a
release build, with a test account for each role.

- [ ] Fresh install: splash, login, logout, log back in
- [ ] Kill and reopen the app: still signed in
- [ ] Update over the previous build: still signed in (session moves to secure storage)
- [ ] Notification explanation sheet appears once after first login; "Allow" shows the OS prompt
- [ ] Push notification arrives with the app open, in the background and closed
- [ ] Scan a pole QR code; "Pole not found" for an unknown code; torch button works
- [ ] Create a ticket with photos (camera and gallery)
- [ ] Technician: start work, add findings with 3 photos, close ticket
- [ ] Approver / assigner: approve, assign RSM and technician
- [ ] NCR: raise, review, approve, material request, issue (scan a serial number), receive, return, close
- [ ] Deny camera permission: scanner shows the "Camera access is off" message
- [ ] Airplane mode: actions show a connection error instead of crashing
- [ ] Light and dark theme
- [ ] Crashlytics: a test crash from a release build shows up in the Firebase console
