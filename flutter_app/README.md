# RozgarConnect Flutter Android App

This directory contains the native Android application. The mobile client is written in **Flutter/Dart** and connects to Supabase. The separate web prototype elsewhere in this repository is not used as the Android runtime.

## Requirements

- Flutter stable (Dart SDK constraint: >=3.4.0 <4.0.0)
- Android Studio / Android SDK
- Java 17

## Configure Supabase

Create a local file named `.env` is not used by this Flutter app. Supply the Supabase project URL and the public anon/publishable key at build time:

```powershell
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
```

Never put a Supabase `service_role` key in a mobile application or GitHub Actions build secret.

## Build an APK locally

From this directory:

```powershell
flutter build apk --release `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
```

Output: `build/app/outputs/flutter-apk/app-release.apk`.

## GitHub Actions build

The workflow at `.github/workflows/flutter-android.yml` runs Dart analysis and Flutter tests for changes to `flutter_app/`. To produce a connected release APK, add these repository Actions secrets:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

Then run **Actions → Flutter Android APK → Run workflow** (or push a change under `flutter_app/`). Download the `rozgarconnect-release-apk` artifact after a successful run.

## Notes

- The Android app uses the existing Flutter screens and styling; do not replace it with a WebView or port the web prototype over the mobile UI.
- If Supabase build-time values are absent or initialization fails, the app displays a setup message rather than crashing while accessing `Supabase.instance.client`.
- The current Android release build uses the debug signing configuration. Configure a private release keystore before publishing to Google Play; do not commit signing credentials.
