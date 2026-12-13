gas_fee() {
  if [ -n "${GAS_FEE:-}" ]; then
    echo "$GAS_FEE"
    return
  fi
  local out gas price
  out="$(gnokey query auth/gasprice -remote "$REMOTE" 2>/dev/null || true)"
  gas="$(echo "$out" | sed -n 's/.*"gas": *"\([0-9]*\)".*/\1/p' | head -1)"
  price="$(echo "$out" | sed -n 's/.*"price": *"\([0-9]*\)ugnot".*/\1/p' | head -1)"
  if [ -z "$gas" ] || [ -z "$price" ]; then
    echo "could not read the gas price from $REMOTE, assuming 1ugnot per 1000 gas" >&2
    gas=1000
    price=1
  fi
  echo "$(( (GAS_WANTED * price * 3 / 2 + gas - 1) / gas ))ugnot"
}

simulate_flag() {
  if [ -n "${SIMULATE:-}" ]; then
    echo "-simulate only"
  fi
}
