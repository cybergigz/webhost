# Architecture

## Overview

Single shared API (PostgREST) sits between three web apps and Postgres.
The apps never talk to the database directly — they all go through HTTP.

```
                                ┌─────────────────────┐
  Browser ──► localhost:8001 ──►│ python_app (Flask)  │─┐
                                └─────────────────────┘ │
                                ┌─────────────────────┐ │
  Browser ──► localhost:8002 ──►│ php_app (Apache)    │─┼─► postgrest_api ──► postgres_db
                                └─────────────────────┘ │   (port 8000)        (port 5432)
                                ┌─────────────────────┐ │
  Browser ──► localhost:8003 ──►│ nextjs_app          │─┘
                                └─────────────────────┘
```

## Services

| Container | Image | Internal | External | Role |
|-----------|-------|----------|----------|------|
| `postgres_db` | postgres:16-alpine | 5432 | 5432 | Data store |
| `postgrest_api` | postgrest/postgrest:v12.2.3 | 3000 | 8000 | REST gateway |
| `python_app` | (built) python:3.12-slim + Flask | 5000 | 8001 | Web app |
| `php_app` | (built) php:8.3-apache | 80 | 8002 | Web app |
| `nextjs_app` | (built) node:20-alpine + Next.js 14 | 3000 | 8003 | Web app |

All services share Docker network `webnet`. They resolve each other by container name.

## Data flow

1. Browser hits an app (e.g. `http://localhost:8001/items`)
2. App makes a server-side HTTP call to `http://postgrest:3000/items`
3. PostgREST translates it to SQL against schema `api` in `webhost` DB
4. Result returned as JSON, app renders HTML

## Why this design

- **One source of truth**: SQL schema is the API contract
- **No driver lock-in**: Apps only need HTTP — no `psycopg`, `pdo_pgsql`, `pg`
- **Add a table → instant API**: No code change in any of the 3 apps
- **Switch languages freely**: Any new app just needs HTTP

## Trade-offs

- Extra hop adds ~1–2ms latency per query
- All apps depend on PostgREST being up
- Complex business logic must live in Postgres (functions/triggers) or be added as a separate service later
