# HISVO

Business Management & Accounting Platform — Flutter (Android, iOS, Web) with Firebase backend (integration pending).

## Current scope

- Centralized design system (colors, typography, spacing)
- Reusable UI components
- App navigation (mobile bottom bar + web sidebar shell)
- Core screens: Splash, Login, Company selection, Home dashboard, Modules / Reports / Profile placeholders
- Mock data for dashboard UI (no Firebase yet)

## First-time setup (Windows)

Flutter was not detected in this environment. After installing the [Flutter SDK](https://docs.flutter.dev/get-started/install/windows):

```powershell
cd d:\Hisvo
.\setup_flutter.ps1
```

Or manually:

```powershell
flutter create . --project-name hisvo --org com.ourpixel.hisvo
flutter pub get
flutter run -d chrome
```

Use **Explore Dashboard (Demo)** on the welcome screen to open the home UI without signing in.

## Project layout

```
lib/
├── core/           # Theme, shared widgets, utils
├── features/       # Feature modules (presentation only for now)
├── navigation/     # go_router + shell navigation
└── main.dart
```

Design reference: `CURSOR_DESIGNANDTHEME.pdf` and `assets/images/hisvo_dashboard_reference.jpeg`.