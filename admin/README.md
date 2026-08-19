# Vocab Admin

A React dashboard for adding content to the vocabulary app — sections, levels, words, and the
exercise sequences that make up each lesson. It talks to the Express API in [`../backend`](../backend).

## Setup

```bash
cd admin
npm install
cp .env.example .env   # optional — defaults to http://localhost:3000
npm run dev            # http://localhost:5174
```

The backend must be running (`cd backend && npm run dev`). In development, Vite proxies `/api` to
the API, so the browser never deals with CORS.

## Signing in

Only accounts with `isAdmin = true` can use this dashboard. There is no self-service admin signup —
the account is created once, from the backend, by a script that never stores the plaintext password.

### First-time setup

1. In `backend/.env`, set:

   ```
   ADMIN_EMAIL="you@example.com"
   ADMIN_PASSWORD="something-long-and-unique"   # 12+ chars, upper/lower/digit/symbol
   ```

2. From `backend/`, run:

   ```bash
   npm run admin:create
   ```

   This hashes the password with bcrypt and writes only the hash to the database. The plaintext
   password is never stored anywhere.

3. **Delete `ADMIN_PASSWORD` from `backend/.env`** — the script only needs it once, and leaving it
   there is the one place the plaintext could otherwise sit at rest.

4. Sign in to this dashboard with that email and password.

### Managing admin accounts

```bash
npm run admin:list               # see every account with admin rights
npm run admin:revoke -- <email>  # remove admin rights from an account
```

Revoking takes effect immediately — the backend checks the `isAdmin` flag in the database on every
request, not just at login, so an already-issued token stops working on its very next request.

### Defense in depth

- **Server-side enforcement.** `requireAdmin` middleware (`backend/src/middleware/requireAdmin.ts`)
  guards every `/admin/*` route independently of this UI. A learner account's token is rejected
  with 403 even if it somehow reached these pages directly.
- **No plaintext password at rest.** Only a bcrypt hash (cost 12) lives in the database. The
  `ADMIN_PASSWORD` env var is a one-time input to the creation script, not a stored credential.
- **Login rate limiting.** The API throttles repeated failed logins per IP + email pair
  (`backend/src/middleware/rateLimit.ts`), so the admin password can't be brute-forced.
- **Registration can't grant admin.** `POST /auth/register` (the public learner signup) always
  creates `isAdmin: false`, regardless of what the request body contains.
- **JWT secret is validated at startup.** The server refuses to boot with a missing, default, or
  short `JWT_SECRET` — a weak secret would let anyone forge an admin token.

## What you can do

| Page | What it does |
| --- | --- |
| **Overview** | Content tree with counts of sections, levels, and words. |
| **Sections** | Create a section; slug auto-derives from the title. |
| **Levels** | Create a level inside a section; sort order defaults to the end. |
| **Words** | Add vocabulary with phonetics, examples, and media URLs. Kurdish fields render RTL. |
| **Exercises** | Build lesson steps — add, edit, reorder, and delete. |

## The exercise builder

All 14 exercise types the Flutter app renders are supported. Picking a type reshapes the form to
just that type's fields, and a live JSON preview shows exactly what will be written to the
exercise `data` column. Validation runs as you type, so the save button stays disabled until the
payload is valid.

Types are declared in [`src/lib/exerciseTypes.ts`](src/lib/exerciseTypes.ts). To support a new
exercise type, add one entry to `EXERCISE_TYPES` describing its fields — the builder, the JSON
preview, validation, and the edit-existing flow all derive from that spec, so no other file needs
to change.

Field kinds available:

- `text` / `number` — plain single values
- `list` — an editable list of strings
- `pattern` — like `list`, but empty rows become `null` (the blanks in a sentence)
- `numberList` — list of integers, e.g. missing-letter positions
- `answerIndex` — a dropdown that points at one entry of a sibling list
- `chatSteps` — repeating message + options + correct-reply groups

## Build

```bash
npm run build     # type-checks, then emits to dist/
npm run preview   # serve the production build locally
```

For a deployed build, set `VITE_API_BASE` to the API's public URL — that bypasses the dev proxy
and calls the API directly.
