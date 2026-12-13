#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <namespace>"
  echo "namespace is your g1 address, or a name you have registered on-chain"
  exit 1
fi

NS="$1"
if ! [[ "$NS" =~ ^[a-z0-9_]+$ ]]; then
  echo "namespace may only contain lowercase letters, digits and underscores"
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FROM="$(sed -n 's#^module = "gno.land/p/\([a-z0-9_]*\)/dilemma"$#\1#p' "$ROOT/p/dilemma/gnomod.toml")"

if [ -z "$FROM" ]; then
  echo "could not read the current namespace from p/dilemma/gnomod.toml"
  exit 1
fi

if [ "$FROM" = "$NS" ]; then
  echo "namespace is already $NS"
  exit 0
fi

grep -rl --include='*.gno' --include='*.toml' --include='*.md' "$FROM" "$ROOT" | while read -r f; do
  sed -i.bak "s/$FROM/$NS/g" "$f"
  rm -f "$f.bak"
done

echo "namespace changed from $FROM to $NS"
echo "p/dilemma -> gno.land/p/$NS/dilemma"
echo "r/dilemmatavern -> gno.land/r/$NS/dilemmatavern"
