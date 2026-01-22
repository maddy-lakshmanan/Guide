# Build Configuration Guide

## Android Release Build

### 1. Generate Release Keystore

Create a new keystore for signing release builds:

```bash
keytool -genkey -v -keystore android/app/keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias guided
```

You'll be prompted for:
- Keystore password (remember this!)
- Key password (can be same as keystore password)
- Your name and organizational information

**IMPORTANT:** Store the keystore file and passwords securely. You cannot update your app without them!

### 2. Create key.properties File

Copy the template:

```bash
cp android/key.properties.template android/key.properties
```

Edit `android/key.properties` with your actual values:

```properties
storeFile=keystore.jks
storePassword=YOUR_KEYSTORE_PASSWORD
keyAlias=guided
keyPassword=YOUR_KEY_PASSWORD
```

### 3. Add to .gitignore

Ensure these files are in `.gitignore`:

```
# Android signing
android/key.properties
android/app/keystore.jks
android/app/*.keystore
android/app/*.jks
```

### 4. Build Release APK

Build APK with obfuscation:

```bash
flutter build apk --release \
  --obfuscate \
  --split-debug-info=./build/app/outputs/symbols
```

Build split APKs (recommended for smaller downloads):

```bash
flutter build apk --release \
  --split-per-abi \
  --obfuscate \
  --split-debug-info=./build/app/outputs/symbols
```

This creates separate APKs for:
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk` (64-bit ARM)
- `app-x86_64-release.apk` (64-bit Intel)

### 5. Build App Bundle (Recommended for Play Store)

```bash
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=./build/app/outputs/symbols
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### 6. Upload Debug Symbols to Crashlytics

```bash
# Upload symbols for crash reporting
firebase crashlytics:symbols:upload \
  --app=YOUR_FIREBASE_APP_ID \
  build/app/outputs/symbols
```

---

## iOS Release Build

### 1. Setup Code Signing in Xcode

Open `ios/Runner.xcworkspace` in Xcode:

1. Select Runner target
2. Go to "Signing & Capabilities"
3. Select your Team
4. Choose "Automatically manage signing" OR manually select:
   - Provisioning Profile: "Guided App Store Profile"
   - Signing Certificate: "Apple Distribution"

### 2. Update ExportOptions.plist

Edit `ios/ExportOptions.plist`:

```xml
<key>teamID</key>
<string>YOUR_TEAM_ID</string>

<dict>
    <key>com.guided.app</key>
    <string>Your Provisioning Profile Name or UUID</string>
</dict>
```

Find your Team ID:
- Xcode > Preferences > Accounts > [Your Account] > View Details
- Or Apple Developer Portal > Membership

### 3. Build iOS Archive

```bash
flutter build ios --release \
  --obfuscate \
  --split-debug-info=./build/ios/symbols
```

### 4. Create IPA with Xcode

Option A: Using Xcode
1. Open `ios/Runner.xcworkspace`
2. Product > Archive
3. Window > Organizer > Archives
4. Select archive > Distribute App
5. Choose "App Store Connect"
6. Upload

Option B: Using Command Line
```bash
cd ios
xcodebuild -workspace Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -archivePath build/Runner.xcarchive \
  archive

xcodebuild -exportArchive \
  -archivePath build/Runner.xcarchive \
  -exportPath build/ \
  -exportOptionsPlist ExportOptions.plist
```

### 5. Upload to App Store Connect

Using Transporter app or:

```bash
xcrun altool --upload-app \
  --type ios \
  --file build/Runner.ipa \
  --apiKey YOUR_API_KEY \
  --apiIssuer YOUR_ISSUER_ID
```

### 6. Upload dSYM Files to Crashlytics

```bash
# Find dSYM files
find . -name "*.dSYM" | xargs -I \{\} \
  /path/to/pods/FirebaseCrashlytics/upload-symbols \
  -gsp ios/Runner/GoogleService-Info.plist \
  -p ios \{\}
```

---

## Web Release Build

### 1. Build for Production

```bash
flutter build web --release \
  --web-renderer canvaskit \
  --base-href /
```

Output: `build/web/`

### 2. Deploy to Firebase Hosting

```bash
# Login to Firebase
firebase login

# Initialize hosting (first time only)
firebase init hosting

# Deploy
firebase deploy --only hosting
```

### 3. Deploy to Other Hosting

**Netlify:**
```bash
netlify deploy --prod --dir=build/web
```

**Vercel:**
```bash
vercel --prod build/web
```

**AWS S3:**
```bash
aws s3 sync build/web/ s3://your-bucket-name/ --acl public-read
```

---

## Environment-Specific Builds

### Development Build

```bash
flutter build apk \
  --dart-define=FLAVOR=development \
  --dart-define=GOOGLE_MAPS_API_KEY=your_dev_key \
  --dart-define=OPENAI_API_KEY=your_dev_key
```

### Staging Build

```bash
flutter build apk \
  --dart-define=FLAVOR=staging \
  --dart-define=GOOGLE_MAPS_API_KEY=your_staging_key \
  --dart-define=OPENAI_API_KEY=your_staging_key
```

### Production Build

```bash
flutter build appbundle --release \
  --dart-define=FLAVOR=production \
  --dart-define=GOOGLE_MAPS_API_KEY=your_prod_key \
  --dart-define=OPENAI_API_KEY=your_prod_key \
  --obfuscate \
  --split-debug-info=./build/symbols
```

---

## Build Verification

### Check APK Size

```bash
flutter build apk --release --analyze-size
```

### Test Release Build on Device

Android:
```bash
flutter run --release
```

iOS:
```bash
flutter run --release
```

### Verify Obfuscation

Decompile APK and check that class/method names are obfuscated:

```bash
# Extract APK
unzip build/app/outputs/apk/release/app-release.apk -d extracted/

# Check classes.dex
dex2jar extracted/classes.dex
jd-gui classes-dex2jar.jar
```

You should see obfuscated names like `a.b.c` instead of readable class names.

---

## CI/CD Secrets Setup

### GitHub Actions Secrets

Required secrets for automated builds:

**Android:**
- `KEYSTORE_BASE64`: Base64-encoded keystore file
- `KEYSTORE_PASSWORD`: Keystore password
- `KEY_ALIAS`: Key alias (usually "guided")
- `KEY_PASSWORD`: Key password
- `PLAYSTORE_SERVICE_ACCOUNT`: Play Console service account JSON

**iOS:**
- `BUILD_CERTIFICATE_BASE64`: Base64-encoded P12 certificate
- `P12_PASSWORD`: Certificate password
- `BUILD_PROVISION_PROFILE_BASE64`: Base64-encoded provisioning profile
- `KEYCHAIN_PASSWORD`: Temporary keychain password
- `APP_STORE_CONNECT_API_KEY_ID`: App Store Connect API key ID
- `APP_STORE_CONNECT_API_ISSUER_ID`: Issuer ID
- `APP_STORE_CONNECT_API_KEY`: API key content

**Firebase:**
- `FIREBASE_SERVICE_ACCOUNT`: Firebase service account JSON

**Notifications:**
- `SLACK_WEBHOOK_URL`: Slack webhook for notifications

### Encode Keystore as Base64

```bash
# Android keystore
base64 -i android/app/keystore.jks -o keystore.base64.txt

# iOS certificate
base64 -i certificates/distribution.p12 -o certificate.base64.txt

# iOS provisioning profile
base64 -i profiles/AppStore.mobileprovision -o profile.base64.txt
```

---

## Version Management

### Update Version in pubspec.yaml

```yaml
version: 1.0.0+1
# Format: MAJOR.MINOR.PATCH+BUILD_NUMBER
```

- **MAJOR**: Breaking changes (1.0.0 → 2.0.0)
- **MINOR**: New features (1.0.0 → 1.1.0)
- **PATCH**: Bug fixes (1.0.0 → 1.0.1)
- **BUILD_NUMBER**: Incremental build number (1, 2, 3, ...)

### Automated Version Bumping

In CI/CD, automatically increment build number:

```bash
# Get current version
VERSION=$(grep 'version:' pubspec.yaml | cut -d ' ' -f 2)
BASE_VERSION=$(echo $VERSION | cut -d '+' -f 1)
BUILD_NUMBER=$(echo $VERSION | cut -d '+' -f 2)

# Increment build number
NEW_BUILD=$((BUILD_NUMBER + 1))
NEW_VERSION="${BASE_VERSION}+${NEW_BUILD}"

# Update pubspec.yaml
sed -i '' "s/version: .*/version: $NEW_VERSION/" pubspec.yaml
```

---

## Troubleshooting

### Android Build Fails

**"Execution failed for task ':app:lintVitalRelease'"**
```bash
# Disable lint for release builds
android {
    lintOptions {
        checkReleaseBuilds false
    }
}
```

**"No signing config found"**
- Ensure `key.properties` exists
- Check file paths in `key.properties`
- Verify keystore passwords are correct

### iOS Build Fails

**"Code signing failed"**
- Check certificate is valid (not expired)
- Verify provisioning profile matches bundle ID
- Ensure correct team is selected

**"Could not find or use auto-linked library"**
```bash
cd ios
pod deintegrate
pod install
```

### Build Size Too Large

**Reduce APK/AAB size:**
```bash
# Use split APKs
flutter build apk --split-per-abi

# Enable R8 full mode
android.enableR8.fullMode=true
```

**Reduce IPA size:**
- Use app thinning (automatic in App Store)
- Remove unused assets
- Compress images

---

## Security Checklist

Before releasing:

- [ ] Remove all hardcoded API keys
- [ ] Enable ProGuard/R8 obfuscation
- [ ] Use `--obfuscate` flag
- [ ] Upload debug symbols to Crashlytics
- [ ] Verify HTTPS-only network requests
- [ ] Check permissions are minimal
- [ ] Review third-party dependencies
- [ ] Test with production API endpoints
- [ ] Verify privacy policy is accurate
- [ ] Check COPPA compliance (for kids apps)

---

## Performance Checklist

- [ ] APK/IPA size < target (50MB APK, 100MB IPA)
- [ ] App startup time < 2 seconds
- [ ] Memory usage < 150MB
- [ ] No memory leaks detected
- [ ] All images optimized (WebP for Android)
- [ ] Network requests cached appropriately
- [ ] Database queries optimized
- [ ] Heavy operations moved to background threads

---

## Release Checklist

### Pre-Release
- [ ] Update version number
- [ ] Update release notes
- [ ] Run full test suite
- [ ] Test on multiple devices
- [ ] Check for memory leaks
- [ ] Review crash-free rate (target: >99.5%)
- [ ] Verify all features work with production APIs

### Release
- [ ] Build release artifacts
- [ ] Upload to app stores
- [ ] Submit for review
- [ ] Monitor review status

### Post-Release
- [ ] Monitor crash reports (first 24 hours critical)
- [ ] Track key metrics (DAU, retention, crash-free %)
- [ ] Respond to user reviews
- [ ] Plan hotfix if needed

---

## References

- [Flutter Build Modes](https://docs.flutter.dev/testing/build-modes)
- [Android App Signing](https://developer.android.com/studio/publish/app-signing)
- [iOS Code Signing](https://developer.apple.com/support/code-signing/)
- [Firebase Crashlytics](https://firebase.google.com/docs/crashlytics)
- [ProGuard Configuration](https://www.guardsquare.com/manual/configuration)
