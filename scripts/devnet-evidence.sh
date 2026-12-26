#!/usr/bin/env bash
# Reproduce the Tetes Aptos devnet evidence flow.
# Requires: Aptos CLI (https://aptos.dev/tools/aptos-cli) on PATH as `aptos`.
# Keys live OUTSIDE the repo in $KEYDIR (default: ../.tetes-keys) and are
# never committed. Devnet funds are faucet APT; network resets periodically.
set -euo pipefail
KEYDIR="${KEYDIR:-$HOME/workspace/grants/aptos-ecosystem-grants/.tetes-keys}"
PKG="$(cd "$(dirname "$0")/.." && pwd)/move"
mkdir -p "$KEYDIR"; cd "$KEYDIR"

# 1. Owner + agent accounts on devnet (keyless faucet)
[ -f .aptos/config.yaml ] || aptos init --network devnet --profile owner --assume-yes
grep -q "^  agent:" .aptos/config.yaml || aptos init --network devnet --profile agent --assume-yes
chmod 600 .aptos/config.yaml
OWNER=$(aptos config show-profiles --profile owner | grep -oE '0x[0-9a-f]{64}' | head -1)
AGENT=$(aptos config show-profiles --profile agent | grep -oE '0x[0-9a-f]{64}' | head -1)
echo "owner=$OWNER"; echo "agent=$AGENT"

# 2. Top up from faucet if needed (1 APT each)
aptos account fund-with-faucet --profile owner --amount 100000000 || true
aptos account fund-with-faucet --profile agent --amount 100000000 || true

# 3. Publish the celengan module under the owner address
aptos move publish --package-dir "$PKG" --named-addresses "tetes=$OWNER" \
  --profile owner --assume-yes

# 4. Init vault: agent may drip at most 0.05 APT/day
aptos move run --profile owner --assume-yes \
  --function-id "$OWNER::celengan::init_vault" \
  --args "address:$AGENT" "u64:5000000"

# 5. Owner funds the pool with 0.5 APT (the agent's blast-radius limit)
aptos move run --profile owner --assume-yes \
  --function-id "$OWNER::celengan::deposit" --args "u64:50000000"

# 6. Agent drips one round-up (0.015 APT) into savings
aptos move run --profile agent --assume-yes \
  --function-id "$OWNER::celengan::drip" \
  --args "address:$OWNER" "u64:1500000"

# 7. Read vault state (pool, saved, cap, dripped_today, streak, total, paused)
aptos move view --profile owner \
  --function-id "$OWNER::celengan::vault_state" --args "address:$OWNER"

# 8. Owner harvests savings back
aptos move run --profile owner --assume-yes \
  --function-id "$OWNER::celengan::harvest"
echo "Done. Verify txs at https://explorer.aptoslabs.com/?network=devnet"
