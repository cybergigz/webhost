# Changelog

All notable changes to this project are documented here.
Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
versioning follows [SemVer](https://semver.org/).

## [Unreleased]

_Nothing yet._

---

## [0.2.0] — 2026-05-25

### Highlights
Shared **PostgREST** API gateway — all three web apps now hit one HTTP
endpoint instead of each holding its own database driver. Adding a table
to Postgres instantly exposes it as REST; no app code changes.

### Added
- `postgrest` service (PostgREST 12.2.3) on port 8000, auto-generated REST API over schema `api`
- `postgres/init/01_postgrest_setup.sql` — creates `api` schema, `web_anon` role, sample `items` table with 3 rows
- `/items` page in each app (Python, PHP, Next.js) — renders data fetched from PostgREST
- End-to-end test script `test.sh` — 15 assertions covering CRUD, filters, error cases, inter-container DNS, all app pages
- Documentation in `docs/`:
  - `01-architecture.md` — diagram, services, trade-offs
  - `02-configuration.md` — compose, env vars, schema migration, prod checklist
  - `03-testing.md` — test usage, manual matrix, failure modes
  - `04-usage.md` — PostgREST query syntax, CRUD examples, calling from each language
- `CHANGELOG.md` (this file)

### Changed
- Apps no longer connect directly to Postgres — they read `API_URL=http://postgrest:3000`
- Python: removed `psycopg`, added `requests`
- PHP: reverted Dockerfile to base `php:8.3-apache` (no `pdo_pgsql` needed)
- Next.js: removed `pg` dependency, removed `lib/db.js`
- `README.md` rewritten to point at the new architecture + docs index

### Removed
- Per-app DB-driver code paths (`/db`, `/db.php`) — replaced by `/items` going through PostgREST

### Migration notes
On upgrade, destroy the old volume so the new init script runs:
```bash
docker compose down -v
docker compose up -d --build
```

---

## [0.1.0] — 2026-05-25

### Highlights
Initial release. Three web servers (Python, PHP, Next.js) on a shared Docker
network, plus a Postgres database. Each app exposes a `/status` page with
runtime information.

### Added
- `docker-compose.yml` with bridge network `webnet`
- Python service — Flask 3.0 on `python:3.12-slim`, port **8001**
  - `/` landing, `/status` system info page
- PHP service — Apache + PHP 8.3, port **8002**
  - `index.php`, `status.php`
- Next.js service — Node 20 / Next.js 14.2 multi-stage build, port **8003**
  - `app/page.js`, `app/status/page.js` (dynamic SSR)
- Postgres 16 service, port **5432**, named volume `postgres_data`
- Each app reads `DB_*` env vars (host, port, name, user, password) for direct DB access
- `/db` health-check page in each app — connects to Postgres and shows version/db/user/server time
- `README.md` with quick-start, structure, status URLs
- `.gitignore` (Next.js artifacts, local Claude config)

### Known limitations
- Each app maintains its own DB driver/connection code
- No automated tests
- Schema/tables created manually
