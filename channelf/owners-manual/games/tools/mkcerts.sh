#!/usr/bin/env bash
# mkcerts.sh DIR NAME... -- a CA of the rig's own and one certificate for every NAME.
#
# Only the rig's private fujinet-pc trusts the CA (shoot.sh appends ca.pem to its per-run
# data/ca.pem); nothing else does. Made once, re-made when the names change.
set -euo pipefail
DIR="$1"; shift
mkdir -p "$DIR"
want="$(printf '%s\n' "$@" | sort -u | tr '\n' ' ')"
[ -f "$DIR/names" ] && [ "$(cat "$DIR/names")" = "$want" ] && [ -f "$DIR/cert.pem" ] && exit 0
cd "$DIR"
openssl req -x509 -newkey rsa:2048 -nodes -keyout ca.key -out ca.pem -days 3650 \
    -subj "/CN=FujiNet manuals rig CA" 2> /dev/null
openssl req -newkey rsa:2048 -nodes -keyout key.pem -out req.pem -subj "/CN=$1" 2> /dev/null
san="subjectAltName=$(printf 'DNS:%s,' "$@" | sed 's/,$//')"
printf '%s\nbasicConstraints=CA:FALSE\nextendedKeyUsage=serverAuth\n' "$san" > ext.cnf
openssl x509 -req -in req.pem -CA ca.pem -CAkey ca.key -CAcreateserial -out cert.pem \
    -days 3650 -extfile ext.cnf 2> /dev/null
echo "$want" > names
