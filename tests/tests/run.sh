#!/usr/bin/env bash
# Functional tests for the Case Management API (PHP built-in server).
set -u
PHP_BIN="${PHP_BIN:-php}"
PORT=8471
DB=$(mktemp /tmp/caseapi-XXXX.sqlite)
export CASE_API_DB="$DB"
"$PHP_BIN" -S 127.0.0.1:$PORT -t public >/tmp/caseapi-server.log 2>&1 &
SERVER=$!
cleanup() { kill "$SERVER" 2>/dev/null || true; wait "$SERVER" 2>/dev/null || true; rm -f "$DB"; }
trap cleanup EXIT
sleep 1
B="http://127.0.0.1:$PORT"
pass=0; fail=0
check() { # name expected actual
  if [ "$2" = "$3" ]; then pass=$((pass+1)); echo "PASS: $1";
  else fail=$((fail+1)); echo "FAIL: $1 (expected $2, got $3)"; fi
}
code() { curl -s -o /tmp/caseapi-body -w '%{http_code}' "$@"; }

check "unauthenticated request rejected" 401 "$(code $B/cases)"
check "bad login rejected" 401 "$(code -X POST $B/auth/login -H 'Content-Type: application/json' -d '{"username":"admin","password":"wrong"}')"
TOKEN=$(curl -s -X POST $B/auth/login -H 'Content-Type: application/json' -d '{"username":"admin","password":"AdminPass123"}' | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
check "login returns token" 48 "${#TOKEN}"
AUTH="Authorization: Bearer $TOKEN"
check "create case" 201 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '{"title":"RTI request #42 delayed","description":"Citizen follow-up needed","priority":"high"}')"
check "validation rejects bad status" 422 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '{"title":"x","status":"bogus"}')"
check "validation requires title" 422 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '{"description":"no title"}')"
check "list cases" 200 "$(code $B/cases -H "$AUTH")"
check "filter by status" 200 "$(code "$B/cases?status=open" -H "$AUTH")"
check "read one case" 200 "$(code $B/cases/1 -H "$AUTH")"
check "update case" 200 "$(code -X PUT $B/cases/1 -H "$AUTH" -H 'Content-Type: application/json' -d '{"status":"in_progress"}')"
check "missing case 404" 404 "$(code $B/cases/999 -H "$AUTH")"
VTOKEN=$(curl -s -X POST $B/auth/login -H 'Content-Type: application/json' -d '{"username":"viewer","password":"ViewerPass123"}' | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
check "viewer cannot delete (RBAC)" 403 "$(code -X DELETE $B/cases/1 -H "Authorization: Bearer $VTOKEN")"
check "admin can delete" 204 "$(code -X DELETE $B/cases/1 -H "$AUTH")"
check "unknown route 404" 404 "$(code $B/nope -H "$AUTH")"
check "malformed JSON rejected" 400 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '{bad')"
check "JSON array rejected" 400 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '[]')"
check "blank title rejected" 422 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '{"title":"   "}')"
check "array title rejected" 422 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '{"title":[]}')"
check "null status rejected" 422 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '{"title":"x","status":null}')"
check "array description rejected" 422 "$(code -X POST $B/cases -H "$AUTH" -H 'Content-Type: application/json' -d '{"title":"x","description":[]}')"
check "array filter rejected" 422 "$(code "$B/cases?status%5B%5D=open" -H "$AUTH")"
check "invalid filter rejected" 422 "$(code "$B/cases?status=bogus" -H "$AUTH")"
check "non-string login rejected" 422 "$(code -X POST $B/auth/login -H 'Content-Type: application/json' -d '{"username":[],"password":"x"}')"
echo "----"; echo "passed=$pass failed=$fail"
[ $fail -eq 0 ]
