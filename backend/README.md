# YH Primary Care Backend

Next.js App Router API for the YH Primary Care emergency triage system. It handles authentication, patient registration, patient search, vitals capture, triage priority calculation, notes, status updates, dashboard data, and admin staff management.

## Local Setup

```bash
cp .env.example .env.local
npm install
npm run dev
```

The API is served under:

```text
http://localhost:3000/api
```

## Environment Variables

```text
NEXT_PUBLIC_SUPABASE_URL=       Supabase project URL
SUPABASE_SERVICE_ROLE_KEY=      Supabase service role key, backend only
JWT_SECRET=                     Strong secret for signed app JWTs
```

Never commit real environment files or service-role keys.

## Scripts

```bash
npm run dev      # local development
npm run lint     # ESLint
npm run build    # production build check
npm run start    # run a built app
```

## Main API Routes

```text
GET    /api/health
POST   /api/auth/login
GET    /api/auth/me
GET    /api/dashboard
GET    /api/dashboard/critical
GET    /api/patients
POST   /api/patients
GET    /api/patients/search
GET    /api/patients/:id
PATCH  /api/patients/:id/status
GET    /api/patients/:id/vitals
POST   /api/patients/:id/vitals
GET    /api/patients/:id/notes
POST   /api/patients/:id/notes
GET    /api/admin/users
POST   /api/admin/users
PATCH  /api/admin/users/:id
DELETE /api/admin/users/:id
```

## Auth Model

Supabase Auth stores credentials. The `public.users` table stores app profile data such as full name, role, and active status. Staff users must exist in both places with matching IDs.

Roles:

- `admin`: manage staff users
- `doctor`: review patients, change treatment status, add notes
- `nurse`: record patient vitals
- `reception`: register patients
