#!/usr/bin/env bash
set -euo pipefail

: "${CHAIN_ID:?set CHAIN_ID}"
: "${REMOTE:?set REMOTE}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKG_P="$(sed -n 's#^module = "\(.*\)"$#\1#p' "$ROOT/p/dilemma/gnomod.toml")"
PKG_R="$(sed -n 's#^module = "\(.*\)"$#\1#p' "$ROOT/r/dilemmatavern/gnomod.toml")"
INTERVAL="${INTERVAL:-30}"

status_of() {
  local out
  out="$(gnokey query vm/qpkgmeta_json -data "$1" -remote "$REMOTE" 2>&1 || true)"
  local s
  s="$(echo "$out" | sed -n 's/.*"status":"\([a-z_]*\)".*/\1/p' | head -1)"
  if [ -z "$s" ]; then
    echo "unreachable"
  else
    echo "$s"
  fi
}

check() {
  local sp sr
  sp="$(status_of "$PKG_P")"
  sr="$(status_of "$PKG_R")"
  echo "$(date +%H:%M:%S)  engine: $sp   realm: $sr"
  [ "$sp" = "live" ] && [ "$sr" = "live" ]
}

if [ -z "${WATCH:-}" ]; then
  check || true
  exit 0
fi

until check; do
  sleep "$INTERVAL"
done
echo "both packages are live: $PKG_R"
