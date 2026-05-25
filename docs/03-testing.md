# Testing

## Quick verification

After `docker compose up -d`, all four health checks should return 200:

```bash
curl -o /dev/null -w "PostgREST %{http_code}\n" http://localhost:8000/items
curl -o /dev/null -w "Python    %{http_code}\n" http://localhost:8001/items
curl -o /dev/null -w "PHP       %{http_code}\n" http://localhost:8002/items.php
curl -o /dev/null -w "Next.js   %{http_code}\n" http://localhost:8003/items
```

Expected: all `200`.

## Automated test script

[test.sh](../test.sh) runs an end-to-end check of all PostgREST operations.

```bash
bash test.sh
```

It covers:
1. GET all
2. GET with filter
3. GET with select/order/limit
4. POST insert (returns new row)
5. PATCH update
6. DELETE
7. Error case — invalid table → 404
8. Error case — NOT NULL violation → 400
9. Pagination headers (`Content-Range`)
10. App pages reachable

Exit code is non-zero if any assertion fails.

## Manual test matrix

| Test | Command | Expected |
|------|---------|----------|
| List all | `curl http://localhost:8000/items` | JSON array, 3 rows |
| Filter | `curl 'http://localhost:8000/items?id=eq.1'` | 1 row |
| Sort/limit | `curl 'http://localhost:8000/items?order=price.desc&limit=2'` | 2 rows, descending price |
| Insert | `curl -X POST .../items -d '{...}'` | 201 Created |
| Update | `curl -X PATCH '.../items?id=eq.4' -d '{...}'` | 204 No Content |
| Delete | `curl -X DELETE '.../items?id=eq.4'` | 204 No Content |
| Bad table | `curl .../nonexistent` | 404, error JSON |
| Missing field | `curl -X POST -d '{}'` | 400, NOT NULL error |

## Inter-container reachability

From inside one container, the other services must resolve by name:

```bash
docker exec python_app python -c \
  "import requests; print(requests.get('http://postgrest:3000/items').status_code)"

docker exec php_app curl -s -o /dev/null -w "%{http_code}\n" \
  http://postgrest:3000/items

docker exec nextjs_app wget -qO- http://postgrest:3000/items | head -c 100
```

All should succeed without needing `localhost:8000`.

## Browser testing

| URL | What to check |
|-----|---------------|
| http://localhost:8000/items | Raw JSON, 3 items |
| http://localhost:8001/ | Landing → click *Items* link |
| http://localhost:8001/status | Python version, env, hostname |
| http://localhost:8001/items | Table with 3 rows |
| http://localhost:8002/ | Same — PHP version |
| http://localhost:8002/items.php | Table with 3 rows |
| http://localhost:8003/ | Same — Next.js |
| http://localhost:8003/items | Table with 3 rows |
| http://localhost:8003/status | Node version, memory, env |

All three apps should display **the same items**. If one is different,
PostgREST may not have reloaded after a schema change — restart it:

```bash
docker compose restart postgrest
```

## Common failure modes

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `connection refused` from apps | PostgREST not ready yet | wait 5–10s after `up`, or check `docker compose logs postgrest` |
| `relation "api.x" does not exist` | Init script didn't run | `docker compose down -v && docker compose up -d` |
| `permission denied for table x` | Forgot to `GRANT` to `web_anon` | run the GRANT statement |
| POST returns empty body | Missing `Prefer: return=representation` header | add the header to see the inserted row |
| Schema change not visible | PostgREST cached schema | `NOTIFY pgrst, 'reload schema'` or restart container |
