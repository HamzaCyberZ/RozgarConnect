# RozgarConnect

### Connecting Skills. Creating Opportunities.

RozgarConnect is a Flutter-based mobile application designed to connect households with skilled workers and help workers discover local employment opportunities in Pakistan. The project focuses on making local work discovery and household service requests more accessible through a simple, role-based mobile experience.

**Platform:** Android (Flutter)  
**Development location:** Peshawar, Pakistan  
**Backend:** Supabase

---

## Overview

Finding reliable local workers and discovering suitable work can be challenging when opportunities depend on informal networks. RozgarConnect brings workers and households into one application, with dedicated journeys for both user types.

### User roles

- **Workers** can create an account, select a profession, explore job-related features, and manage their profile.
- **Households** can access household features and use the job-posting flow to describe the work they need.

## Core features

- Role-based onboarding for workers and households.
- Account authentication and password-recovery flows using Supabase.
- Language selection with English, Urdu, and Pashto options.
- Worker onboarding, including voice registration, CNIC, and profession-selection screens.
- Worker dashboard, job details, and job-management screens.
- Household dashboard and job-posting interface.
- Map and location experience.
- Messaging and chat interfaces.
- Profile viewing and editing.
- Reusable Flutter widgets and shared application styling.

> **Implementation note:** The repository contains the Flutter client and its current application flows. The availability of individual backend-powered features depends on the current Supabase configuration, database schema, policies, and implementation status. Verify these before using the app in production.

## Technology stack

| Area | Technology |
|---|---|
| Mobile application | Flutter |
| Programming language | Dart |
| Backend and authentication | Supabase |
| Local preferences | SharedPreferences |
| Maps | Flutter Map, latlong2 |
| Device location and permissions | Geolocator, permission_handler |
| Image selection | image_picker |
| Audio recording | record |
| Icons | Font Awesome Flutter |

## Project structure

```text
lib/
├── main.dart
├── core/          # App colors, routes, text styles, and theme
├── l10n/          # English, Urdu, and Pashto strings
├── screens/       # Application screens
├── state/         # Application state and session handling
└── widgets/       # Reusable UI components

assets/
├── fonts/
├── icon/
└── images/
```

## Team and responsibilities

RozgarConnect is being developed collaboratively by a three-member team. The following areas describe the team's primary responsibilities and module ownership.

| Team member | GitHub | Primary responsibility |
|---|---|---|
| **Hamza Khan** — Team Lead | [@HamzaCyberZ](https://github.com/HamzaCyberZ) | Project coordination, Flutter architecture, core application flow, authentication and Supabase integration, shared state/navigation, code review, and integration. |
| **Muhammad Safdar** | [@safdarkhan122](https://github.com/safdarkhan122) | Household-side experience, job-posting flow, communication screens, and supporting application screens. |
| **Waqas Ahmad** | [@waqaskhan15605](https://github.com/waqaskhan15605) | Worker-side experience, including worker dashboard, profession/job flows, profile screens, and map-related screens. |

### Collaborative workflow

- Each member works on an assigned development branch.
- Feature changes are committed with clear, descriptive commit messages.
- Completed work is pushed to GitHub and reviewed before integration.
- Feature branches are merged into `develop` through pull requests.
- `main` is kept as the stable project branch.

### Current development branches

| Branch | Purpose |
|---|---|
| `main` | Stable project version |
| `develop` | Team integration and active development |
| `feature/worker-dashboard` | Worker module development |
| `feature/supabase-integration` | Assigned team development branch |

## Getting started

### Prerequisites

Install the following tools:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart) (included with Flutter)
- [Android Studio](https://developer.android.com/studio) or [Visual Studio Code](https://code.visualstudio.com/)
- An Android emulator or a physical Android device

Verify your Flutter installation:

```bash
flutter doctor
```

### 1. Clone the repository

```bash
git clone https://github.com/HamzaCyberZ/RozgarConnect.git
cd RozgarConnect
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Supabase

Create or use a Supabase project and configure the project URL and **publishable (anon) key** required by the Flutter application. Check the Supabase initialization in the project source (currently in `lib/main.dart`) and ensure it matches your project configuration.

Use only a client-safe publishable/anon key in the mobile application. **Never put a Supabase service-role key, database password, or other privileged secret in Flutter code or commit it to GitHub.**

Configure the required authentication settings, database tables, and Row Level Security policies in your Supabase project for the features you intend to use.

### 4. Run the application

Connect an Android device or start an emulator, then run:

```bash
flutter run
```

To run on Chrome, where supported:

```bash
flutter run -d chrome
```

## Build an Android APK

To generate a release APK:

```bash
flutter build apk --release
```

The APK is normally generated at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Quality checks

Before submitting changes, run:

```bash
flutter pub get
flutter analyze
flutter test
```

Also verify relevant screens on an emulator or physical device, especially location permissions and Supabase-backed flows.

## Contributing

We welcome suggestions and improvements. If you are a project team member:

1. Pull the latest changes from the branch you are working on.
2. Switch to your assigned branch.
3. Make focused changes and test them locally.
4. Commit with a meaningful message.
5. Push your branch to GitHub.
6. Open a pull request targeting `develop` and describe what changed.

## Repository

[github.com/HamzaCyberZ/RozgarConnect](https://github.com/HamzaCyberZ/RozgarConnect)

## License

No open-source license has been added yet. Until a license is specified, the repository is provided without an explicit open-source license.
