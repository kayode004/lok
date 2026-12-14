# LOKAEYTE production deployment

This guide prepares the application for PHP hosts and Docker container platforms. No hosting provider or production credentials are assumed; configure those with the project owner before going live.

## Host requirements

- PHP 8.3+ with `bcmath`, `ctype`, `curl`, `fileinfo`, `filter`, `hash`, `mbstring`, `openssl`, `pdo_mysql`, `session`, `tokenizer`, `xml`, and `zip`.
- Composer 2 and MySQL/MariaDB.
- HTTPS, a writable application storage directory, and a web server document root pointed at the application's `public/` directory.
- A production SMTP service for password resets, email verification, and contributor invitations.
- A queue worker if using the database queue for asynchronous jobs.

## Build and package

From the project directory on Windows:

```powershell
npm ci
npm run build
powershell -ExecutionPolicy Bypass -File .\scripts\prepare-deployment.ps1
```

The script creates `dist\lokaeyte-deployment-toolkit.zip`. It includes the compiled `public/build` assets and `.env.example`, but excludes `.env` files (except the example), `vendor`, `node_modules`, local storage data/uploads, database files, generated caches/logs, and previous archives. It also includes Docker, Render, Railway, Fly.io, and Vercel deployment profiles. Review the archive contents before transferring it.

## Production configuration

1. Create a production database and a dedicated least-privilege database user. Do not reuse the local XAMPP credentials.
2. Upload and extract the archive outside the public web root. Configure the domain's document root to the extracted application's `public/` directory.
3. Create a host-only `.env` from `.env.example`. Set at minimum:

   ```dotenv
   APP_ENV=production
   APP_DEBUG=false
   APP_URL=https://your-domain.example
   APP_KEY=<generate-a-unique-key-once-and-keep-it-secret>
   DB_CONNECTION=mysql
   DB_HOST=<database-host>
   DB_PORT=3306
   DB_DATABASE=<production-database>
   DB_USERNAME=<production-database-user>
   DB_PASSWORD=<production-database-password>
   MAIL_MAILER=smtp
   MAIL_HOST=<smtp-host>
   MAIL_PORT=<smtp-port>
   MAIL_USERNAME=<smtp-user>
   MAIL_PASSWORD=<smtp-password>
   MAIL_FROM_ADDRESS=<verified-sender-address>
   MAIL_FROM_NAME=LOKAEYTE
   FILESYSTEM_DISK=public
   SESSION_SECURE_COOKIE=true
   ```

   Also set the SMTP encryption/scheme required by the provider. Keep `.env` outside version control and never publish it through the web server. Ensure the chosen host provides durable storage or configure object storage before accepting file uploads; container-local files can disappear on a redeploy.
4. Install production PHP dependencies and prepare Laravel:

   ```sh
   composer install --no-dev --prefer-dist --optimize-autoloader
   php artisan key:generate
   php artisan migrate --force
   php artisan storage:link
   php artisan filament:assets
   php artisan optimize
   ```

   Generate `APP_KEY` only when first provisioning an installation and only if the host does not already supply it; retain the same key across releases because rotating it invalidates encrypted data and sessions.
5. Ensure `storage/` and `bootstrap/cache/` are writable by the PHP worker. Configure a queue worker for `QUEUE_CONNECTION=database`, or deliberately select a synchronous queue if the host cannot run workers.
6. Visit the HTTPS site, verify registration/email delivery, password reset, public discovery, and `/admin` access with an explicitly promoted verified staff account. Do not create a shared default administrator.

## Release and rollback checklist

- Back up the database and user uploads before each release; test restoration procedures.
- Put the site into maintenance mode during schema-changing releases where appropriate: `php artisan down`.
- Upload the release, install dependencies, apply migrations, link storage, then rebuild optimized caches with `php artisan optimize`.
- Smoke-test the site and mail flows, then return it online with `php artisan up`.
- If a release fails, restore the previous code and compatible database backup; migrations are not automatically reversible in production.
- Keep production `APP_DEBUG=false`, use HTTPS, rotate credentials through the host's secret manager, and never copy the local `.env`, database, or uploads into the archive.

Live deployment requires the project owner's explicit approval and production hosting, domain, database, and SMTP details.

## Container platform profiles

The root `Dockerfile` builds the Vite assets, installs Composer production dependencies, serves Laravel's `public/` directory with Apache on port `80`, and prepares writable temporary Apache paths. Docker is not installed in the current development environment, so this image could not be built here; the Laravel tests, Vite build, and PHP dependency audit were validated separately.

- **Render:** use the root `render.yaml` Blueprint. It configures port `80`; supply a durable external MySQL/MariaDB database and SMTP settings. Check the selected instance/storage pricing before creating resources.
- **Railway:** use `railway.json` and the root Dockerfile. Set the service's `PORT` to `80`, configure an external MySQL/MariaDB database, SMTP, and a public domain. Its runtime filesystem is not a substitute for persistent uploads.
- **Fly.io:** edit the placeholder app name and region in `fly.toml`, then set the required database, mail, app URL, and app key secrets. The template routes to port `80`. Review Fly's current pricing before creating or starting Machines.
- **Vercel:** the root Dockerfile can use Vercel's Container Runtime (Beta). Select the Container framework preset if Vercel does not detect it, and configure the variables in `deploy/vercel.env.example`. Apache uses port `80`; MySQL, sessions/cache, and both permanent and temporary media storage use external services. See [Vercel deployment](deploy/VERCEL.md) for setup and migration steps.
- **Docker/VPS:** use `deploy/docker-compose.yml` for a single-host MariaDB setup. Copy `.env.example` to `.env`, set a unique `APP_KEY`, database password, and an additional `DB_ROOT_PASSWORD`, then run:

  ```sh
  docker compose --env-file .env -f deploy/docker-compose.yml up --build -d
  docker compose --env-file .env -f deploy/docker-compose.yml run --rm app php artisan migrate --force
  ```

  For this profile, set `DB_USERNAME=lokaeyte` (not `root`), set strong values for `DB_PASSWORD` and `DB_ROOT_PASSWORD`, and set `APP_URL=http://localhost:8080` in `.env`. The database and local upload directory are stored in named Docker volumes. Use HTTPS through a reverse proxy before exposing this setup publicly, and arrange backups for both volumes.

For Vercel's step-by-step requirements, environment variables, storage, and migration process, see [Vercel deployment](deploy/VERCEL.md). Netlify and Streamlit are deliberately not given fake configs: Netlify is not a drop-in PHP/Laravel runtime, and Streamlit is for Python applications. See [platform compatibility](deploy/PLATFORM-COMPATIBILITY.md) for official platform references and limitations.
