# webhost — Multi-Language Web Stack with Shared PostgREST API

Three web apps (Python / PHP / Next.js) sharing one Postgres database through
a single auto-generated REST API ([PostgREST](https://postgrest.org)).
No DB driver in any app — they all speak HTTP/JSON.

## Stack

| Container | URL | Tech |
|-----------|-----|------|
| `postgres_db` | localhost:5432 | Postgres 16 |
| `postgrest_api` | http://localhost:8000 | PostgREST 12 |
| `python_app` | http://localhost:8001 | Flask |
| `php_app` | http://localhost:8002 | PHP 8.3 + Apache |
| `nextjs_app` | http://localhost:8003 | Next.js 14 |

## Quick start

```bash
docker compose up -d
bash test.sh                 # 15 end-to-end checks
```

Open any of the three apps in your browser, click *Items* — all show the same
data fetched from `http://postgrest:3000/items`.

## Documentation

| Doc | What it covers |
|-----|----------------|
| [docs/01-architecture.md](docs/01-architecture.md) | Diagram, services, data flow, trade-offs |
| [docs/02-configuration.md](docs/02-configuration.md) | docker-compose, env vars, init scripts, prod checklist |
| [docs/03-testing.md](docs/03-testing.md) | Test script, manual matrix, common failures |
| [docs/04-usage.md](docs/04-usage.md) | Query syntax, CRUD examples, calling from each language |

## Project layout

```
webhost/
├── docker-compose.yml
├── test.sh                              # end-to-end test runner
├── README.md
├── docs/
│   ├── 01-architecture.md
│   ├── 02-configuration.md
│   ├── 03-testing.md
│   └── 04-usage.md
├── postgres/init/
│   └── 01_postgrest_setup.sql           # schema + roles + sample data
├── python/                              # Flask app
├── php/                                 # PHP + Apache
└── nextjs/                              # Next.js 14 (standalone build)
```

## Adding a new table

```sql
CREATE TABLE api.posts (id SERIAL PRIMARY KEY, title TEXT NOT NULL);
GRANT SELECT, INSERT, UPDATE, DELETE ON api.posts TO web_anon;
GRANT USAGE, SELECT ON SEQUENCE api.posts_id_seq TO web_anon;
NOTIFY pgrst, 'reload schema';
```

That's it — `http://localhost:8000/posts` works immediately.
No code change in any of the three apps. See [docs/04-usage.md](docs/04-usage.md).
