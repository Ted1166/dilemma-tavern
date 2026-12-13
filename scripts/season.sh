#!/usr/bin/env bash
set -euo pipefail

KEY="${KEY:-test1}"
CHAIN_ID="${CHAIN_ID:-dev}"
REMOTE="${REMOTE:-127.0.0.1:26657}"
EPOCHS="${1:-36}"
PAUSE="${PAUSE:-0}"

if [ "$CHAIN_ID" != "dev" ]; then
  echo "season.sh burns many cheap blocks and is meant for a local gnodev chain, not $CHAIN_ID"
  exit 1
fi

if [ -z "${PASSWORD:-}" ]; then
  read -rs -p "password for key $KEY: " PASSWORD
  echo
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/common.sh"

export KEY CHAIN_ID REMOTE
export GNOKEY_FLAGS="-insecure-password-stdin"
export GAS_WANTED="${GAS_WANTED:-40000000}"

PKG_R="$(sed -n 's#^module = "\(.*\)"$#\1#p' "$ROOT/r/dilemmatavern/gnomod.toml")"

ADDR="${ADDR:-$(gnokey list | sed -n "s/.*\. $KEY (local) - addr: \(g1[a-z0-9]*\).*/\1/p" | head -1)}"
if [ -z "$ADDR" ]; then
  echo "could not find an address for key $KEY, set ADDR"
  exit 1
fi

page() {
  gnokey query vm/qrender -data "$PKG_R:" -remote "$REMOTE" | sed 's/\\n/\n/g'
}

burn() {
  local fee
  fee="$(GAS_FEE= GAS_WANTED=2000000 gas_fee)"
  echo "$PASSWORD" | gnokey maketx send \
    -send 1ugnot \
    -to "$ADDR" \
    -gas-fee "$fee" \
    -gas-wanted 2000000 \
    -chainid "$CHAIN_ID" \
    -remote "$REMOTE" \
    -insecure-password-stdin \
    "$KEY" > /dev/null 2>&1
}

epoch_of() {
  echo "$1" | sed -n 's/^Epoch \([0-9]*\), round.*/\1/p' | head -1
}

season_of() {
  echo "$1" | sed -n 's/^## Season \([0-9]*\): \(.*\)$/\1 \2/p' | head -1
}

top_of() {
  echo "$1" | grep -E '^\| [0-9]+ \|' | head -3 | awk -F'|' '{n=$3; gsub(/^ *\[/,"",n); sub(/\].*/,"",n); s=$4; gsub(/ /,"",s); printf "%s %s   ", n, s}'
}

living_of() {
  echo "$1" | grep -cE '^\| [0-9]+ \|' || true
}

start="$(epoch_of "$(page)")"
target=$((start + EPOCHS))
shown="$(season_of "$(page)")"
echo "Season $shown"

while true; do
  now="$(page)"
  epoch="$(epoch_of "$now")"
  if [ "$epoch" -ge "$target" ]; then
    break
  fi
  waited=0
  while ! echo "$now" | grep -q "next round is ready"; do
    burn
    waited=$((waited + 1))
    now="$(page)"
  done
  if ! result="$(echo "$PASSWORD" | "$ROOT/scripts/play.sh" advance 2>&1)"; then
    echo "$result"
    exit 1
  fi
  now="$(page)"
  season="$(season_of "$now")"
  if [ "$season" != "$shown" ]; then
    if [ -n "$shown" ]; then
      echo "  crowned: $(echo "$now" | grep -E '^- Season [0-9]+ \(' | head -1 | sed 's/^- //')"
    fi
    echo
    echo "Season $season"
    shown="$season"
  fi
  printf "epoch %2s  living %2s  %s\n" "$(epoch_of "$now")" "$(living_of "$now")" "$(top_of "$now")"
  sleep "$PAUSE"
done

echo
echo "reached epoch $(epoch_of "$(page)")"
