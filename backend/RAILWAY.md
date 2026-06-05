# Deployment guide

## Local development (Postgres via Docker)

```bash
# 1. Start a local Postgres container (first time and after reboots)
docker compose up -d

# 2. Copy env and install
cp .env.example .env        # DATABASE_URL already points to the local container
npm install

# 3. Run migrations and seed
npx prisma migrate dev --name init
npm run db:seed

# 4. Start dev server with hot-reload
npm run dev
```

The local `DATABASE_URL` in `.env.example` is:
```
postgresql://vocab:vocab_dev@localhost:5432/vocab_db?schema=public
```
It matches the credentials in `docker-compose.yml` — no edits needed.

To reset the local database completely:
```bash
docker compose down -v   # wipes the pgdata volume
docker compose up -d
npx prisma migrate dev --name init
npm run db:seed
```

---

## Railway deployment (production)

1. **Add PostgreSQL plugin** in your Railway project dashboard (one click).
   Railway injects `DATABASE_URL` automatically into every linked service — you do **not** set it manually.

2. **Create the API service** and point it at the `backend/` folder
   (or push the whole repo and set *Root Directory* to `backend` in Railway settings).

3. **Set these env vars** in the Railway service *Variables* tab:

   | Variable       | Value                                        |
   |----------------|----------------------------------------------|
   | `DATABASE_URL` | *(auto-injected by the Postgres plugin)*     |
   | `JWT_SECRET`   | long random string — `openssl rand -hex 32`  |
   | `JWT_EXPIRES_IN` | `7d`                                       |
   | `NODE_ENV`     | `production`                                 |
   | `PORT`         | *(Railway sets `$PORT` automatically)*       |

4. Railway detects the `Dockerfile` and builds it.
   The `CMD` runs `prisma migrate deploy` before starting the server, so migrations run on every deploy automatically.

5. **Seed production data** once after the first deploy:
   ```bash
   # Install Railway CLI first: npm i -g @railway/cli
   railway login
   railway run npx ts-node prisma/seed.ts
   ```

---

## Switching the Flutter app between local and Railway

Edit one line in [flutter_app/lib/services/api_client.dart](../flutter_app/lib/services/api_client.dart):

```dart
// Local (your machine's IP — not localhost, the phone can't reach that)
ApiClient({String baseUrl = 'http://192.168.1.X:3000'})

// Railway production
ApiClient({String baseUrl = 'https://your-service.up.railway.app'})
```

To find your machine's local IP on Windows: `ipconfig` → look for IPv4 under your Wi-Fi adapter.

---

## API endpoints

| Method | Path                   | Auth | Description              |
|--------|------------------------|------|--------------------------|
| POST   | `/auth/register`       | —    | Create account           |
| POST   | `/auth/login`          | —    | Get JWT token            |
| GET    | `/auth/me`             | JWT  | Current user             |
| GET    | `/levels`              | JWT  | All CEFR levels          |
| GET    | `/levels/:id/words`    | JWT  | Words for a level        |
| GET    | `/review/due`          | JWT  | SM-2 due cards           |
| POST   | `/progress`            | JWT  | Record rating (SM-2)     |
| GET    | `/health`              | —    | Health check             |
