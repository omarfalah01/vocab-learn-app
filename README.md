# VocabLearn

CEFR-level English vocabulary app with **Kurdish (Sorani) translations**, spaced-repetition review, video word clips, and interactive puzzles.

Built with **Flutter** (mobile) + **Node.js / Express / Prisma** (API) + **PostgreSQL** (database).

---

## Screenshots

| Home | Lesson | Build-the-word | Match pairs |
|------|--------|----------------|-------------|
| Level path with progress | Video clip + bilingual card | Drag letter tiles | Tap English → Kurdish |

| Review | Profile | Lesson complete |
|--------|---------|-----------------|
| Flashcard flip + SM-2 | Streak, XP, settings | XP, accuracy, new words |

---

## Tech stack

| Layer | Tech |
|---|---|
| Mobile client | Flutter 3, Riverpod, Drift (offline cache), Dio, GoRouter |
| API | Node.js, Express, TypeScript, Prisma ORM |
| Database | PostgreSQL |
| Auth | JWT + bcrypt |
| Validation | Zod |
| Deployment | Railway (API + Postgres) |

---

## Prerequisites

Make sure these are installed before you start:

- [Node.js 18+](https://nodejs.org)
- [PostgreSQL 15+](https://www.postgresql.org/download/windows/) — keep port **5432**, note your password
- [Flutter SDK 3.2+](https://docs.flutter.dev/get-started/install/windows)
- [Android Studio](https://developer.android.com/studio) — for the Android emulator (or a real Android device)

---

## 1 — Database setup

After installing PostgreSQL, open **SQL Shell (psql)** from the Start menu and run:

```sql
CREATE USER vocab WITH PASSWORD 'vocab_dev';
CREATE DATABASE vocab_db OWNER vocab;
\q
```

---

## 2 — Backend setup

```bash
cd backend

# Copy the example env file
cp .env.example .env
```

Open `backend/.env` and fill in your values:

```env
DATABASE_URL="postgresql://vocab:vocab_dev@localhost:5432/vocab_db?schema=public"
JWT_SECRET="any-long-random-string"
JWT_EXPIRES_IN="7d"
PORT=3000
NODE_ENV="development"
```

Then install and run:

```bash
npm install

# Generate the Prisma client
npx prisma generate

# Create all database tables
npx prisma migrate dev --name init

# Seed 20 A1 words (English + Kurdish translations)
npm run db:seed

# Start the API server
npm run dev
```

Visit **http://localhost:3000/health** — you should see `{"status":"ok"}`.

---

## 3 — Flutter setup

### Install dependencies and generate code

```bash
cd flutter_app

flutter pub get

# Generate Drift DB, Riverpod, and Freezed files (required before first run)
dart run build_runner build --delete-conflicting-outputs
```

### Point the app at your local API

Open `flutter_app/lib/services/api_client.dart` and update the `baseUrl`:

```dart
// Android emulator  →  10.0.2.2 routes to your PC's localhost
ApiClient({String baseUrl = 'http://10.0.2.2:3000'})

// Real phone on the same Wi-Fi  →  use your PC's local IP
// Find it with:  ipconfig  (look for IPv4 under Wi-Fi adapter)
ApiClient({String baseUrl = 'http://192.168.1.X:3000'})
```

### Run the app

```bash
# List available devices / emulators
flutter devices

# Run (picks the first available device)
flutter run

# Run on a specific device
flutter run -d emulator-5554
```

---

## API endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | `/auth/register` | — | Create account |
| POST | `/auth/login` | — | Get JWT token |
| GET | `/auth/me` | JWT | Current user |
| GET | `/levels` | JWT | All CEFR levels |
| GET | `/levels/:id/words` | JWT | Words for a level |
| GET | `/review/due` | JWT | SM-2 due cards |
| POST | `/progress` | JWT | Record rating (0/3/5) |
| GET | `/health` | — | Health check |

---

## Project structure

```
vocab-learn-app/
├── backend/
│   ├── prisma/
│   │   ├── schema.prisma        # DB schema (Level, Word, User, UserProgress)
│   │   ├── seed.ts              # 20 A1 words with Kurdish translations
│   │   └── migrations/
│   ├── src/
│   │   ├── controllers/         # Auth, levels, review, progress logic
│   │   ├── middleware/          # JWT auth, error handler
│   │   ├── routes/              # Express routers
│   │   └── index.ts             # App entry point
│   ├── Dockerfile
│   ├── RAILWAY.md               # Deployment guide
│   └── .env.example
│
└── flutter_app/
    └── lib/
        ├── models/              # Word, Level, User, UserProgress (Freezed)
        ├── database/            # Drift offline cache schema
        ├── services/            # Dio API client
        ├── providers/           # Riverpod state (auth, lesson, review)
        ├── repositories/        # Data layer (API + cache fallback)
        ├── screens/
        │   ├── auth/            # Login, Register
        │   ├── home/            # Level path
        │   ├── lesson/          # Word card, Build-word, Match pairs, Complete
        │   ├── review/          # Flashcard + SM-2 rating
        │   └── profile/         # Streak, XP, settings
        ├── widgets/             # KurdishText (RTL), WordCard, FlipCard, …
        ├── theme/               # AppTheme, AppColors, responsive helpers
        └── l10n/                # English + Kurdish (Sorani) ARB files
```

---

## Deploying to Railway

See [`backend/RAILWAY.md`](backend/RAILWAY.md) for the full Railway deployment guide (Postgres plugin, env vars, auto-migration on deploy).

---

## Environment variables (backend)

| Variable | Required | Description |
|---|---|---|
| `DATABASE_URL` | ✅ | PostgreSQL connection string |
| `JWT_SECRET` | ✅ | Secret key for signing tokens |
| `JWT_EXPIRES_IN` | ✅ | Token lifetime e.g. `7d` |
| `PORT` | ✅ | Port the server listens on |
| `NODE_ENV` | ✅ | `development` or `production` |
