#!/usr/bin/env bash
# Run only against your own test copy of n8n.
A=${N8N_URL:-http://127.0.0.1:5678}/webhook/enquiry; B=${N8N_URL:-http://127.0.0.1:5678}/webhook/enquiry-safe; K='X-Form-Key: YOUR-TEST-KEY'; J='Content-Type: application/json'
p(){ echo "--- $1"; shift; curl -s -w ' [HTTP %{http_code}]\n' -X POST -H "$J" "$@"; }
GOOD='{"name":"Dana Reed","email":"dana@example.com","message":"Need a quote for 40 laptops","budget":12000}'
EVIL='{"name":"=HYPERLINK(\"http://evil.example\",\"Open invoice\")","email":"x@example.com","message":"hi","budget":9000}'
BAD='{"name":"","email":"not-an-email","message":"","budget":"lots"}'
p "A good, no key" $A -d "$GOOD"; p "A formula" $A -d "$EVIL"; p "A junk" $A -d "$BAD"; p "A empty" $A -d '{}'
echo "--- A flood 200"; s=$(date +%s.%N); seq 200 | xargs -P 10 -I{} curl -s -o /dev/null -w '%{http_code}\n' -X POST -H "$J" -d "$GOOD" $A | sort | uniq -c; e=$(date +%s.%N); echo "secs $(echo "$e-$s"|bc)"
p "B good, no key" $B -d "$GOOD"; p "B wrong key" $B -H 'X-Form-Key: nope' -d "$GOOD"; p "B good + key" $B -H "$K" -d "$GOOD"; p "B formula" $B -H "$K" -d "$EVIL"; p "B junk" $B -H "$K" -d "$BAD"; p "B empty" $B -H "$K" -d '{}'
echo "--- B flood 200 with key"; seq 200 | xargs -P 10 -I{} curl -s -o /dev/null -w '%{http_code}\n' -X POST -H "$J" -H "$K" -d "$GOOD" $B | sort | uniq -c
