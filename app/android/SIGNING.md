# Signing Vid4.org (`org.vid4.player`)

Keeping your release/upload keystore **strictly offline on your own computer** is the safest option for production Android and Google Play distribution.

## 1. Use an Existing Keystore
- **Re-sign the downloaded APK directly** (fast, no Flutter rebuild needed):
  ```bash
  ./android/sign_release.sh /path/to/Vid4.org-release.apk /path/to/Vid4.org-signed.apk
  ```
- **Or build and sign from source**:
  1. Copy `android/key.properties.example` → `android/key.properties` (already git-ignored).
  2. Set `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`.
  3. Run:
     ```bash
     flutter build apk --release --target-platform android-arm,android-arm64 --split-debug-info=build/app/outputs/symbols
     ```
  Or run `./android/sign_release.sh --build` to be prompted securely without creating `key.properties`.

## 2. Create a New Release Keystore (if you don't have one yet)
```bash
./android/sign_release.sh --create-keystore ~/vid4-release.jks
```
- Back up `vid4-release.jks` and its password offline in two safe places.
- **Never commit** `*.jks`, `*.keystore`, `*.p12`, `*.pfx`, or `android/key.properties` (all are ignored in `android/.gitignore`).
- For Google Play, enroll in **Play App Signing** so Google manages the final app-signing key while you retain the upload key.
