# Build RozgarConnect for Android

This Flutter app lives in `flutter_app/`. The Android platform scaffold is generated during the APK workflow so the existing Dart UI and application code remain untouched.

## One-time GitHub configuration

In the repository, open **Settings → Secrets and variables → Actions → New repository secret** and add:

- `SUPABASE_URL`: the Project URL from Supabase → Project Settings → API.
- `SUPABASE_ANON_KEY`: the project's publishable/anon client key (never use the service-role key in a mobile app).

Do not commit these values to source control.

## Build the APK

1. Open the **Actions** tab in this repository.
2. Select **Build RozgarConnect Android APK**.
3. Select **Run workflow** on the `main` branch.
4. Wait for the workflow to finish successfully.
5. Open the completed run and download the `rozgarconnect-release-apk` artifact.
6. Extract the downloaded ZIP; it contains `app-release.apk`.

## Build locally in VS Code

From PowerShell:

```powershell
cd flutter_app
flutter create --platforms=android --org pk.edu.uetpeshawar --project-name rozgarconnect .
flutter pub get
flutter build apk --release --dart-define=SUPABASE_URL="YOUR_SUPABASE_URL" --dart-define=SUPABASE_ANON_KEY="YOUR_SUPABASE_ANON_KEY"
```

The APK is written to `build\app\outputs\flutter-apk\app-release.apk`.

The current Flutter source is preserved as the UI reference. This workflow does not redesign or replace its screens. The build is not considered complete until GitHub Actions reports success and the APK is installed and smoke-tested on an Android phone.
