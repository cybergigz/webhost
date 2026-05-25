# Configuration

## docker-compose.yml — key settings

### Postgres

```yaml
postgres:
  image: postgres:16-alpine
  environment:
    POSTGRES_USER: webhost
    POSTGRES_PASSWORD: webhost_pass    # change for production
    POSTGRES_DB: webhost
  volumes:
    - postgres_data:/var/lib/postgresql/data
    - ./postgres/init:/docker-entrypoint-initdb.d:ro
```

Anything in `postgres/init/*.sql` runs **once** on first start (when the
volume is empty). To re-run init scripts, destroy the volume:

```bash
docker compose down -v
```

### PostgREST

```yaml
postgrest:
  image: postgrest/postgrest:v12.2.3
  environment:
    PGRST_DB_URI: postgres://webhost:webhost_pass@postgres:5432/webhost
    PGRST_DB_SCHEMAS: api          # only this schema is exposed
    PGRST_DB_ANON_ROLE: web_anon   # role used for unauthenticated requests
  ports:
    - "8000:3000"
```

Full reference: https://postgrest.org/en/v12/references/configuration.html

### App env vars

Every app receives `API_URL=http://postgrest:3000` (the in-network address).
This is the only DB-related config the apps need.

## Postgres init script

[postgres/init/01_postgrest_setup.sql](../postgres/init/01_postgrest_setup.sql)
sets up the three required pieces for PostgREST:

```sql
CREATE SCHEMA api;                                 -- expose this schema
CREATE ROLE web_anon NOLOGIN;                      -- role for anon requests
GRANT USAGE ON SCHEMA api TO web_anon;             -- allow seeing it
GRANT SELECT, INSERT, UPDATE, DELETE
  ON api.items TO web_anon;                        -- table permissions
GRANT USAGE, SELECT ON SEQUENCE api.items_id_seq
  TO web_anon;                                     -- needed for INSERT
```

## Changing the schema

There are two ways to add tables:

**Option 1 — Edit init script, then reset:**
```bash
# Edit postgres/init/01_postgrest_setup.sql
docker compose down -v        # wipes the database
docker compose up -d
```

**Option 2 — Live migration (keeps data):**
```bash
docker exec -it postgres_db psql -U webhost -d webhost
```
```sql
CREATE TABLE api.users (id SERIAL PRIMARY KEY, email TEXT);
GRANT SELECT, INSERT, UPDATE, DELETE ON api.users TO web_anon;
GRANT USAGE, SELECT ON SEQUENCE api.users_id_seq TO web_anon;
NOTIFY pgrst, 'reload schema';  -- tell PostgREST to refresh
```

## Ports cheat sheet

| External | Service |
|----------|---------|
| 5432 | Postgres (for DBeaver/DataGrip) |
| 8000 | PostgREST API |
| 8001 | Python Flask |
| 8002 | PHP Apache |
| 8003 | Next.js |

To change an external port, edit the left side of `"8001:5000"` in
`docker-compose.yml`. The right side is the container's internal port —
**do not change it** unless you also change the app code.

## Production checklist

- [ ] Change `POSTGRES_PASSWORD` to a strong secret (use `.env` file)
- [ ] Remove `ports: 5432:5432` (don't expose Postgres publicly)
- [ ] Replace `web_anon` with role-based JWT auth
- [ ] Add `PGRST_JWT_SECRET` to PostgREST
- [ ] Use Postgres RLS (Row Level Security) policies
- [ ] Put a reverse proxy (Caddy/Traefik) in front
