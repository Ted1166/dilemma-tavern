#!/usr/bin/env bash
set -euo pipefail

: "${KEY:?set KEY to your gnokey key name}"
: "${CHAIN_ID:?set CHAIN_ID}"
: "${REMOTE:?set REMOTE}"

GAS_WANTED="${GAS_WANTED:-40000000}"
MAX_DEPOSIT="${MAX_DEPOSIT:-100000000ugnot}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/common.sh"
PKG_R="$(sed -n 's#^module = "\(.*\)"$#\1#p' "$ROOT/r/dilemmatavern/gnomod.toml")"

call() {
  local fn="$1"
  shift
  local args=()
  for a in "$@"; do
    args+=(-args "$a")
  done
  local fee
  fee="$(gas_fee)"
  gnokey maketx call \
    -pkgpath "$PKG_R" \
    -func "$fn" \
    ${args[@]+"${args[@]}"} \
    -gas-fee "$fee" \
    -gas-wanted "$GAS_WANTED" \
    -max-deposit "$MAX_DEPOSIT" \
    -chainid "$CHAIN_ID" \
    -remote "$REMOTE" \
    $(simulate_flag) \
    ${GNOKEY_FLAGS:-} \
    "$KEY"
}

usage() {
  echo "usage: $0 advance"
  echo "       $0 fork <parentID> <name> <state> <action|-> <nextOnC> <nextOnD>"
  echo "       $0 register <name> <code>"
  echo "       $0 render [path]"
  exit 1
}

[ "$#" -ge 1 ] || usage
cmd="$1"
shift

case "$cmd" in
  advance)
    call Advance
    ;;
  fork)
    [ "$#" -eq 6 ] || usage
    action="$4"
    [ "$action" = "-" ] && action=""
    call Fork "$1" "$2" "$3" "$action" "$5" "$6"
    ;;
  register)
    [ "$#" -eq 2 ] || usage
    call Register "$1" "$2"
    ;;
  render)
    gnokey query vm/qrender -data "$PKG_R:${1:-}" -remote "$REMOTE"
    ;;
  *)
    usage
    ;;
esac
