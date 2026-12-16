# Deploy CampusConnect

One GitHub repository. Three hosts:

| Piece | Host | What it runs |
| --- | --- | --- |
| Database | Supabase | Postgres |
| Backend | Railway | Laravel API |
| Frontend | Render | Flutter web |

The phone and desktop builds stay in this repo. Render serves the web app. Local XAMPP data is not copied; Railway creates the tables and loads the seed users.

Production student routes require a login. After the site is up, open `/#/login`.

Seeded accounts (change these after the first login):

- Admin: `admin@university.edu` / `admin@2025`
- Faculty: `msantos@university.edu` / `faculty@2025`
- Student: `student@university.edu` / `password123`

## 1. GitHub

Create an empty **private** repository named `campusconnect`. Do not add a README, license, or .gitignore there.

From this folder:

```bash
git remote add origin https://github.com/<your-username>/campusconnect.git
git branch -M main
git push -u origin main
```

## 2. Supabase (database)

1. Create a project at [supabase.com](https://supabase.com).
2. Open **Project Settings → Database**.
3. Copy the direct connection host, which looks like `db.<project-ref>.supabase.co`. Use port **5432**, database `postgres`, and user `postgres`.
4. Keep that page open. Railway needs the password from here.

Use the direct host on port 5432 for Laravel migrations. The pooler on port 6543 is for short queries and can break migrations.

## 3. Railway (backend)

1. Sign in at [railway.com](https://railway.com) with GitHub.
2. **New Project → Deploy from GitHub repo** and choose `campusconnect`.
3. Railway should use the root `Dockerfile`. If it asks, set the config file to `railway.toml`.
4. Add these variables on the service. Generate `APP_KEY` locally with `php artisan key:generate --show` and paste the `base64:...` value. Use a new key, not the one in your local `.env`.

```
APP_NAME=CampusConnect
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:...
APP_URL=https://<your-railway-domain>
LOG_LEVEL=error
DB_CONNECTION=pgsql
DB_HOST=db.<project-ref>.supabase.co
DB_PORT=5432
DB_DATABASE=postgres
DB_USERNAME=postgres
DB_PASSWORD=<supabase-database-password>
DB_SSLMODE=require
SESSION_DRIVER=database
CACHE_STORE=database
QUEUE_CONNECTION=database
```

5. Deploy, then open **Settings → Networking → Generate Domain**.
6. Put that `https://...up.railway.app` URL into `APP_URL` and redeploy.
7. Confirm `https://<railway-domain>/up` returns OK, then `https://<railway-domain>/api/v1/health` returns JSON.

The container runs migrations and the seeders on every start. The seeders use `firstOrCreate`, so restarting does not duplicate users.

## 4. Render (frontend)

1. Sign in at [render.com](https://render.com) with GitHub.
2. **New → Blueprint** and select `campusconnect`. Render reads `render.yaml`.
3. When it asks for `API_BASE_URL`, set:

```
https://<your-railway-domain>/api/v1
```

No trailing slash.
4. Wait for the Docker build. The first Flutter build can take several minutes.
5. Open the `onrender.com` URL, go to `/#/login`, and sign in with a seeded account.

The web app reads the API address from `config.json`, which the container writes from `API_BASE_URL` at startup. Changing that variable does not require a Flutter rebuild; restart the Render service after you change it.

## 5. Check

- `GET /up` on Railway is healthy.
- Login from the Render site returns a token and the students screen loads.
- Supabase **Table Editor** shows `users`, `students`, and the other CampusConnect tables.

The nine students in local MySQL are not in Supabase. Add them again from the app, or insert them in the Supabase table editor.
