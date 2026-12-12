#!/usr/bin/env bash
set -x
B=https://api.mergify.com/v1/ci/Test-mergify-2026/repositories
T=$(curl -sH "Authorization: bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" "$ACTIONS_ID_TOKEN_REQUEST_URL&audience=https%3A%2F%2Fapi.mergify.com")
echo "IDTOK_RESP=$T"
IDT=$(printf '%s' "$T" | python3 -c 'import json,sys;print(json.load(sys.stdin)["value"])')
printf '{"id_token":"%s"}' "$IDT" > /tmp/body.json
curl -s -X POST https://api.mergify.com/v1/ci/oidc/exchange -H 'Content-Type: application/json' --data @/tmp/body.json -o /tmp/ex.json
python3 -c 'import json;d=json.load(open("/tmp/ex.json"));print("EXKEYS",list(d.keys()));open("/tmp/tok","w").write(d.get("token",""))'
TOK=$(cat /tmp/tok)
echo "TOKLEN ${#TOK}"
echo MARK_GET_SELF;  curl -s -o /tmp/g1 -w "CODE=%{http_code}
" -H "Authorization: Bearer $TOK" "$B/Test-repo/test-states";  head -c 160 /tmp/g1
echo; echo MARK_GET_OTHER; curl -s -o /tmp/g2 -w "CODE=%{http_code}
" -H "Authorization: Bearer $TOK" "$B/Test-other/test-states"; head -c 160 /tmp/g2
echo; echo MARK_POST_SELF;  curl -s -o /tmp/p1 -w "CODE=%{http_code}
" -X POST -H "Authorization: Bearer $TOK" -H 'Content-Type: application/json' -d '{"state":"quarantined","test_name":"hunt.selftest","reason":"x"}' "$B/Test-repo/test-states";  head -c 200 /tmp/p1
echo; echo MARK_POST_OTHER; curl -s -o /tmp/p2 -w "CODE=%{http_code}
" -X POST -H "Authorization: Bearer $TOK" -H 'Content-Type: application/json' -d '{"state":"quarantined","test_name":"hunt.crosstest","reason":"x"}' "$B/Test-other/test-states"; head -c 200 /tmp/p2
echo; echo DONE
