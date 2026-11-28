# Jobsahi iOS App Store Deployment Roadmap (iPhone + iPad)

Updated for **Jobsahi (`com.jobsahi.app`)** — Flutter project (`pubspec.yaml` `1.0.0+39`).
Target platforms: **iPhone & iPad**.

---

## Current Status Summary

### Already Completed
- [x] **Bundle ID:** `com.jobsahi.app` configured in `ios/Runner.xcodeproj/project.pbxproj`.
- [x] **Versioning:** `version: 1.0.0+39` in `pubspec.yaml`.
- [x] **Production API:** `AppConstants.baseUrl` points to `https://jobsahi.com/api/`.
- [x] **App Icons:** iOS `AppIcon.appiconset` (including `1024x1024`) generated via `flutter_launcher_icons`.
- [x] **iOS Permissions & Deep Links:** `Info.plist` has Location, Camera, Photo Library descriptions, `ITSAppUsesNonExemptEncryption = false`, `UIBackgroundModes` (`remote-notification`), `LSApplicationQueriesSchemes`, and `jobsahi://` URL scheme. `Runner.entitlements` has `applinks:jobsahi.com` & `applinks:www.jobsahi.com`.
- [x] **iOS Deployment Target:** Aligned to `14.0` in both `ios/Podfile` and `ios/Runner.xcodeproj/project.pbxproj`.
- [x] **Account Deletion (Guideline 5.1.1(v)):** `DeleteAccount` flow is implemented in `auth_bloc.dart` / `auth_repository.dart`.

---

## Phase 1: Windows Preparation (Do Now Before Switching to Mac)

### 1. Enroll in Apple Developer Program (Start Immediately)
- Enroll at [developer.apple.com/programs](https://developer.apple.com/programs/) (**$99/year**).
- Verification/approval can take 24–48+ hours (longer for Organization accounts with D-U-N-S), so start this first.
- *(Note: On Mac, you can still run on iOS Simulator or a local iPhone/iPad with a free Apple ID while waiting for approval, except Push Notifications & TestFlight/App Store upload.)*

### 2. Firebase iOS App & `GoogleService-Info.plist`
- Open Firebase Console → project **`jobsahi-app-notifications`** (`943709278646`).
- Add an **iOS app** with Bundle ID `com.jobsahi.app`.
- Download `GoogleService-Info.plist` and place it at `App/ios/Runner/GoogleService-Info.plist`.
- *(Optional but recommended)* Run `flutterfire configure` to generate `lib/firebase_options.dart`.

### 3. Google Sign-In iOS URL Scheme
- From the downloaded `GoogleService-Info.plist`, copy `REVERSED_CLIENT_ID` (e.g. `com.googleusercontent.apps.943709278646-...`).
- Add it to `App/ios/Runner/Info.plist` under `CFBundleURLTypes`:
```xml
<dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
        <string>REVERSED_CLIENT_ID_HERE</string>
    </array>
</dict>
```
- Also add `GIDClientID` in `Info.plist` if required by `google_sign_in`.

### 4. Sign in with Apple (Mandatory — Guideline 4.8)
- Because Jobsahi offers **Google Sign-In** and **LinkedIn OAuth**, Apple requires **Sign in with Apple** as an equivalent login option.
- Add `sign_in_with_apple` package in `pubspec.yaml`, wire it into `AuthBloc` / `AuthRepository` + backend `/auth/` endpoint, and enable the **Sign in with Apple** capability in Xcode (Phase 2).

### 5. Fix App Store Update URL
- Once the app is created in App Store Connect, get its numeric **Apple ID** (e.g., `67xxxxxxxx`) and update `lib/core/services/app_update_service.dart` line 126 from:
  `https://apps.apple.com/app/$packageName`
  to:
  `https://apps.apple.com/app/id<YOUR_NUMERIC_APP_ID>`

### 6. Prepare Store & Review Assets (Windows)
- **Privacy Policy URL** & **Support URL** (live HTTPS pages on `jobsahi.com`).
- **Demo Reviewer Account:** Non-OTP email/password test credentials for Apple Review team.
- **Screenshots (iPhone + iPad):**
  - iPhone 6.9" / 6.7" (e.g., iPhone 16 Pro Max / 15 Pro Max)
  - iPad 13" / 12.9" (mandatory since iPad support is enabled)
- **Push Code:** Commit & push `App/` to your remote Git repository.

---

## Phase 2: Mac Environment & Xcode Setup

### 7. Mac Toolchain
- Install **Xcode** (latest stable from Mac App Store) + Command Line Tools.
- Install **Flutter SDK**, **CocoaPods** (`brew install cocoapods` or `sudo gem install cocoapods`), and run `flutter doctor`.

### 8. Clone & Install Dependencies
```bash
git clone <repo-url>
cd Jobsahi/App
flutter pub get
cd ios
pod install --repo-update
cd ..
```

### 9. Xcode Signing & Capabilities
Open `ios/Runner.xcworkspace` (never `.xcodeproj`):
1. Select **Runner** → **Signing & Capabilities**.
2. Select your **Apple Developer Team** and keep **Automatically manage signing** checked.
3. Verify Bundle Identifier is `com.jobsahi.app`.
4. Add capabilities:
   - **Push Notifications** (adds `aps-environment` to `Runner.entitlements`)
   - **Sign in with Apple**
   - Verify **Associated Domains** (`applinks:jobsahi.com`, `applinks:www.jobsahi.com`).
5. **Firebase APNs Setup:** In Apple Developer Portal → Keys, create an **APNs Key (`.p8`)** and upload it to Firebase Console → Project Settings → Cloud Messaging → Apple app configuration.

---

## Phase 3: Testing (iPhone + iPad), Archive & Upload

### 10. Test on Real Devices & Simulators
- Test on both **iPhone** and **iPad** (portrait & landscape, notched/Dynamic Island layouts, Split View).
- Verify: Login (Email/Phone, Google, LinkedIn, Apple), Delete Account, Push Notifications, Location, Camera/File Upload (Resume), Deep Links.

### 11. App Store Connect & Upload
1. Create app in [App Store Connect](https://appstoreconnect.apple.com/) (`com.jobsahi.app`, iOS).
2. Update `app_update_service.dart` with the new numeric Apple App ID.
3. Run `flutter build ipa --release` (or in Xcode: select **Any iOS Device (arm64)** → **Product > Archive** → **Distribute App > App Store Connect > Upload**).
4. Complete App Privacy questionnaire, Age Rating, Screenshots (iPhone + iPad), Reviewer Notes, and Demo Credentials → **Submit for Review**.
