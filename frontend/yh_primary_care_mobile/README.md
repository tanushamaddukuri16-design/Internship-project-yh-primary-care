# YH Primary Care Flutter App

Flutter frontend for the YH Primary Care emergency triage system. The app supports role-based login, dashboards, patient search, registration, vitals capture, QR scanning, patient details, notes, status changes, profile, and admin staff management.

## Stack

- Flutter
- Riverpod
- GoRouter
- Material 3
- Custom Apple Health inspired clinical UI

## Local Setup

```bash
flutter pub get
flutter run -d chrome
```

The backend base URL is defined in:

```text
lib/core/constants/api_constants.dart
```

## Quality Checks

```bash
flutter analyze
flutter test
```

## Web Build

```bash
flutter build web --release --no-wasm-dry-run
```

The generated web assets are written to:

```text
build/web
```

## Main Structure

```text
lib/app/                 App shell, routing, theme
lib/core/                Shared widgets and constants
lib/features/auth/       Login, session, role entry
lib/features/dashboard/  Dashboard data and UI
lib/features/patients/   Search, details, registration, vitals
lib/features/qr/         QR scanner flow
lib/features/profile/    Current user profile
lib/features/admin/      Staff user management
```

## Notes

- Keep generated Flutter folders out of git.
- Do not commit real secrets or local environment files.
- For production web deploys, use the repository-level Render build script.
