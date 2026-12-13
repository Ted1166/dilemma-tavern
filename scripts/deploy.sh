#!/usr/bin/env bash
set -euo pipefail

: "${KEY:?set KEY to your gnokey key name}"
: "${CHAIN_ID:?set CHAIN_ID from https://docs.gno.land/resources/gnoland-networks}"
: "${REMOTE:?set REMOTE to the RPC endpoint from https://docs.gno.land/resources/gnoland-networks}"

GAS_WANTED="${GAS_WANTED:-100000000}"
MAX_DEPOSIT="${MAX_DEPOSIT:-300000000ugnot}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/common.sh"
FEE="$(gas_fee)"
PKG_P="$(sed -n 's#^module = "\(.*\)"$#\1#p' "$ROOT/p/dilemma/gnomod.toml")"
PKG_R="$(sed -n 's#^module = "\(.*\)"$#\1#p' "$ROOT/r/dilemmatavern/gnomod.toml")"

if [[ "$PKG_P" == *g1placeholder* ]]; then
  echo "run scripts/setup.sh <namespace> first"
  exit 1
fi

deploy() {
  gnokey maketx addpkg \
    -pkgpath "$1" \
    -pkgdir "$2" \
    -gas-fee "$FEE" \
    -gas-wanted "$GAS_WANTED" \
    -max-deposit "$MAX_DEPOSIT" \
    -chainid "$CHAIN_ID" \
    -remote "$REMOTE" \
    $(simulate_flag) \
    ${GNOKEY_FLAGS:-} \
    "$KEY"
}

echo "gas fee: $FEE for $GAS_WANTED gas"
echo "deploying $PKG_P"
deploy "$PKG_P" "$ROOT/p/dilemma"

echo "deploying $PKG_R"
deploy "$PKG_R" "$ROOT/r/dilemmatavern"

echo "done: $PKG_R"
