# Usage

## Run the stack

```bash
docker compose up -d           # start
docker compose ps              # check status
docker compose logs -f         # tail logs (all)
docker compose logs -f python  # tail one service
docker compose down            # stop (keep data)
docker compose down -v         # stop + wipe DB
```

## PostgREST query language

Base URL: `http://localhost:8000`

### Filtering

| Operator | Example | Meaning |
|----------|---------|---------|
| `eq` | `?id=eq.5` | equals |
| `neq` | `?id=neq.5` | not equals |
| `gt` `gte` | `?price=gt.10` | greater than (or equal) |
| `lt` `lte` | `?price=lt.100` | less than (or equal) |
| `like` | `?name=like.*phone*` | SQL LIKE (use `*` for `%`) |
| `ilike` | `?name=ilike.*phone*` | case-insensitive LIKE |
| `in` | `?id=in.(1,2,3)` | matches any in list |
| `is` | `?description=is.null` | is null |

Combine with `&`:
```
?price=gte.10&price=lte.100&order=price.desc
```

### Selecting columns

```
?select=id,name,price
```

### Sorting

```
?order=price.desc
?order=price.desc,name.asc
?order=created_at.desc.nullslast
```

### Limit / offset

```
?limit=10&offset=20
```

### Counting

Add header `Prefer: count=exact` — response includes `Content-Range: 0-9/123`.

## CRUD examples

### Read

```bash
curl http://localhost:8000/items
curl 'http://localhost:8000/items?id=eq.1'
curl 'http://localhost:8000/items?select=name,price&order=price.desc&limit=5'
```

### Insert

```bash
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -H "Prefer: return=representation" \
  -d '{"name":"New Item","price":12.99}'
```

Bulk insert:
```bash
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '[{"name":"A","price":1},{"name":"B","price":2}]'
```

### Update

```bash
curl -X PATCH 'http://localhost:8000/items?id=eq.1' \
  -H "Content-Type: application/json" \
  -d '{"price":24.99}'
```

### Delete

```bash
curl -X DELETE 'http://localhost:8000/items?id=eq.1'
```

### Upsert

```bash
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -H "Prefer: resolution=merge-duplicates" \
  -d '{"id":1,"name":"Updated","price":99}'
```

## Calling from each app

### Python (Flask)

```python
import os, requests
API_URL = os.getenv("API_URL", "http://postgrest:3000")

# read
rows = requests.get(f"{API_URL}/items").json()

# insert
requests.post(f"{API_URL}/items", json={"name": "X", "price": 10})

# update
requests.patch(f"{API_URL}/items?id=eq.1", json={"price": 20})

# delete
requests.delete(f"{API_URL}/items?id=eq.1")
```

### PHP

```php
$api = getenv("API_URL") ?: "http://postgrest:3000";

// read
$ch = curl_init("$api/items");
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
$rows = json_decode(curl_exec($ch), true);
curl_close($ch);

// insert
$ch = curl_init("$api/items");
curl_setopt_array($ch, [
    CURLOPT_POST => true,
    CURLOPT_HTTPHEADER => ["Content-Type: application/json"],
    CURLOPT_POSTFIELDS => json_encode(["name" => "X", "price" => 10]),
    CURLOPT_RETURNTRANSFER => true,
]);
curl_exec($ch);
curl_close($ch);
```

### Next.js

```js
const API_URL = process.env.API_URL || "http://postgrest:3000";

// read (in a server component or route handler)
const rows = await fetch(`${API_URL}/items`, { cache: "no-store" })
  .then(r => r.json());

// insert
await fetch(`${API_URL}/items`, {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ name: "X", price: 10 }),
});
```

## Adding a new table

```bash
docker exec -it postgres_db psql -U webhost -d webhost
```

```sql
CREATE TABLE api.posts (
    id         SERIAL PRIMARY KEY,
    title      TEXT NOT NULL,
    body       TEXT,
    created_at TIMESTAMPTZ DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON api.posts TO web_anon;
GRANT USAGE, SELECT ON SEQUENCE api.posts_id_seq TO web_anon;
NOTIFY pgrst, 'reload schema';
```

Now `http://localhost:8000/posts` works — no app code change needed.

## Connecting from DBeaver / DataGrip

- Host: `localhost`
- Port: `5432`
- Database: `webhost`
- User: `webhost`
- Password: `webhost_pass`

## Useful debug commands

```bash
# Open psql in postgres container
docker exec -it postgres_db psql -U webhost -d webhost

# List tables in api schema
docker exec postgres_db psql -U webhost -d webhost -c "\dt api.*"

# Tail PostgREST logs
docker compose logs -f postgrest

# Reload PostgREST schema cache without restart
docker exec postgres_db psql -U webhost -d webhost -c "NOTIFY pgrst, 'reload schema';"

# Restart a single service
docker compose restart postgrest
```
