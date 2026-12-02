#!/usr/bin/env bash
# TavernQuest — deploy the realm to the Gno.land Onyx testnet (onyx-1).
#
# Prerequisites:
#   1. gno + gnokey built from gnolang/gno v1.8.0 (see README "Run the tests").
#   2. The deployer key "tavern-deployer" in the keybase at $GNOKEY_HOME,
#      funded with testnet GNOT from the faucet (step 0 below).
#   3. The keybase password file at $PW_FILE (never commit either).
#
# The deployer address determines the realm path:
#   gno.land/r/<deployer>/tavernquest
set -euo pipefail

export GNOROOT="${GNOROOT:-$HOME/workspace/tools/gno-src}"
export PATH="$HOME/workspace/tools/bin:$PATH"

HID="${HID:-$HOME/workspace/goals/gnome-tavern-hackathon-entry/hidden_files}"
export GNOKEY_HOME="${GNOKEY_HOME:-$HID/gnokey-home}"
PW_FILE="${PW_FILE:-$HID/keybase-password.txt}"

RPC="https://rpc.onyx.testnets.gno.land:443"
# gnokey cannot use this VM's egress proxy (TLS fails); it talks to a local
# relay on 127.0.0.1:26657 instead (start: python3 tools/rpc-relay.py).
# curl checks below keep using the public RPC directly.
GNOKEY_REMOTE="http://127.0.0.1:26657"
CHAIN_ID="onyx-1"
DEPLOYER="g1d3ayp0vq3za7t5wuyk0mzyatp84yputqmntl9l"
PKGPATH="gno.land/r/$DEPLOYER/tavernquest"
PKGDIR="$(cd "$(dirname "$0")/realm" && pwd)"

pw() { cat "$PW_FILE"; cat "$PW_FILE"; }

echo "== Step 0: check deployer balance (fund via faucet if 0) =="
echo "Faucet options: POST https://faucet.onyx.testnets.gno.land/ or the hub at https://faucet.gno.land"
curl -s "$RPC/abci_query?path=%22bank/balances/$DEPLOYER%22" | head -c 300; echo

echo "== Step 1: addpkg $PKGPATH =="
# Storage deposit is charged per byte of code; --max-deposit caps it.
# If simulation reports a higher deposit, raise the cap (testnet funds only).
pw | gnokey maketx addpkg tavern-deployer \
  --home "$GNOKEY_HOME" \
  --insecure-password-stdin \
  --remote "$GNOKEY_REMOTE" \
  --chainid "$CHAIN_ID" \
  --pkgpath "$PKGPATH" \
  --pkgdir "$PKGDIR" \
  --gas-wanted 30000000 \
  --gas-fee 3000000ugnot \
  --max-deposit 5000000ugnot

echo "== Step 2: verify — Render the board =="
echo "Browser: https://onyx.testnets.gno.land/r/$DEPLOYER/tavernquest"
curl -s "$RPC/abci_query?path=%22vm/qrender%22&data=%22$PKGPATH:%22" | head -c 500; echo

echo "Deployed: $PKGPATH"
