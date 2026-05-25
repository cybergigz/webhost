#!/usr/bin/env bash
# End-to-end test for webhost stack.
# Exits non-zero on first failure.

set -e

API="http://localhost:8000"
PASS=0
FAIL=0

green() { printf "\033[32m%s\033[0m\n" "$1"; }
red()   { printf "\033[31m%s\033[0m\n" "$1"; }
gray()  { printf "\033[90m%s\033[0m\n" "$1"; }

check() {
    local label="$1" actual="$2" expected="$3"
    if [ "$actual" = "$expected" ]; then
        green "  ✓ $label"
        PASS=$((PASS+1))
    else
        red   "  ✗ $label  (expected: $expected, got: $actual)"
        FAIL=$((FAIL+1))
    fi
}

echo
gray "=== 1. PostgREST is up ==="
check "GET /items returns 200" \
    "$(curl -s -o /dev/null -w "%{http_code}" $API/items)" "200"

gray "=== 2. Initial data present (3 rows) ==="
count=$(curl -s $API/items | grep -oE '"id"' | wc -l | tr -d ' ')
check "3 sample items" "$count" "3"

gray "=== 3. Filter ==="
filtered=$(curl -s "$API/items?id=eq.1" | grep -oE '"id":1' | wc -l | tr -d ' ')
check "filter id=eq.1 returns 1" "$filtered" "1"

gray "=== 4. Select + order + limit ==="
first_name=$(curl -s "$API/items?select=name&order=price.desc&limit=1" | grep -oE 'Sample Item [0-9]')
check "highest price is Sample Item 2" "$first_name" "Sample Item 2"

gray "=== 5. POST insert ==="
new_id=$(curl -s -X POST $API/items \
    -H "Content-Type: application/json" \
    -H "Prefer: return=representation" \
    -d '{"name":"Auto-test","price":1.23}' | grep -oE '"id":[0-9]+' | head -1 | grep -oE '[0-9]+')
[ -n "$new_id" ] && green "  ✓ inserted row id=$new_id" && PASS=$((PASS+1)) || { red "  ✗ insert failed"; FAIL=$((FAIL+1)); }

gray "=== 6. PATCH update ==="
patched=$(curl -s -X PATCH "$API/items?id=eq.$new_id" \
    -H "Content-Type: application/json" \
    -H "Prefer: return=representation" \
    -d '{"price":99.99}' | grep -oE '"price":99.99')
check "price updated to 99.99" "$patched" '"price":99.99'

gray "=== 7. DELETE ==="
status=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE "$API/items?id=eq.$new_id")
check "DELETE returns 204" "$status" "204"

gray "=== 8. Deleted row gone ==="
empty=$(curl -s "$API/items?id=eq.$new_id")
check "row no longer exists" "$empty" "[]"

gray "=== 9. Error — invalid table ==="
status=$(curl -s -o /dev/null -w "%{http_code}" "$API/does_not_exist")
check "unknown table returns 404" "$status" "404"

gray "=== 10. Error — NOT NULL violation ==="
status=$(curl -s -o /dev/null -w "%{http_code}" -X POST $API/items \
    -H "Content-Type: application/json" -d '{"price":1}')
check "missing required field returns 400" "$status" "400"

gray "=== 11. Pagination header ==="
range=$(curl -sI "$API/items" -H "Prefer: count=exact" | grep -i "content-range" | tr -d '\r' | awk '{print $2}')
check "Content-Range header present" "$range" "0-2/3"

gray "=== 12. App pages ==="
for entry in "Python|http://localhost:8001/items" "PHP|http://localhost:8002/items.php" "Next.js|http://localhost:8003/items"; do
    name=${entry%|*}; url=${entry#*|}
    code=$(curl -s -o /dev/null -w "%{http_code}" "$url")
    check "$name page returns 200" "$code" "200"
done

gray "=== 13. Inter-container DNS ==="
status=$(docker exec python_app python -c "import requests; print(requests.get('http://postgrest:3000/items?limit=1').status_code)" 2>/dev/null)
check "python container → postgrest" "$status" "200"

echo
if [ "$FAIL" = "0" ]; then
    green "════════════════════════════════════"
    green "  All $PASS tests passed ✓"
    green "════════════════════════════════════"
    exit 0
else
    red   "════════════════════════════════════"
    red   "  $FAIL failed / $((PASS+FAIL)) total"
    red   "════════════════════════════════════"
    exit 1
fi
