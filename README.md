# YH Primary Care Emergency Triage

Production-oriented emergency department triage system for patient registration, vitals capture, automatic priority scoring, doctor review, notes, QR lookup, and staff administration.

## Repository Layout

```text
backend/                         Next.js App Router API
frontend/yh_primary_care_mobile/  Flutter app for web and mobile
scripts/                          Render build helpers
render.yaml                       Render static-site config for Flutter web
```

## Live Services

- Flutter web app: https://yh-primary-care-1.onrender.com
- Backend API: https://yh-primary-care.onrender.com/api

## Tech Stack

- Frontend: Flutter, Riverpod, GoRouter, Material 3
- Backend: Next.js App Router, TypeScript
- Database/Auth: Supabase
- Deployment: Render

## Local Development

### Backend

```bash
cd backend
cp .env.example .env.local
npm install
npm run dev
```

The API runs at `http://localhost:3000/api` by default.

### Frontend

```bash
cd frontend/yh_primary_care_mobile
flutter pub get
flutter run -d chrome
```

The current API base URL is configured in `lib/core/constants/api_constants.dart`.

## Verification

Run these before committing meaningful changes:

```bash
cd backend
npm run lint
npm run build
```

```bash
cd frontend/yh_primary_care_mobile
flutter analyze
flutter test
```

For the Render web build:

```bash
bash scripts/render_build_flutter_web.sh
```

## Deployment

The frontend is deployed as a Render static site. Render runs:

```bash
bash scripts/render_build_flutter_web.sh
```

and publishes:

```text
frontend/yh_primary_care_mobile/build/web
```

The backend is deployed separately as a Render web service.

## Git Hygiene

Do not commit local caches, generated builds, dependency folders, or secrets. In particular:

- `.npm-cache/`
- `node_modules/`
- `.next/`
- Flutter `build/` and `.dart_tool/`
- `.env*` files
- `Important.txt`

Commit `.env.example` files for documentation only.
