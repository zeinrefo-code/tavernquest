# Deployment — exact steps (Onyx testnet, chain id `onyx-1`)

Status as of 2 Dec 2026: **DEPLOYED AND LIVE on Onyx testnet.** addpkg tx
`851EF3333DEDEFB4EA3A68B226DF900855F6BCD3D2B54D82CACBC97FA3C3ECC0` at height
1572815 (gas-wanted had to be raised to 30,000,000; simulation uses
~23,969,843). Demo loop seeded and verified on-chain the same day:
PostQuest #1 (50 GNOT escrow, height 1572828) -> ClaimQuest (1572830) ->
SubmitProof (1572831) -> ApproveAndPay (1572834, escrow paid exactly
50,000,000 ugnot to the adventurer). Board renders quest #1 as "paid".

## Accounts (throwaway, testnet only)

| Role | Key name | Address |
|---|---|---|
| Deployer / patron | `tavern-deployer` | `g1d3ayp0vq3za7t5wuyk0mzyatp84yputqmntl9l` |
| Adventurer (demo) | `tavern-adventurer` | `g1k6w2xsq6warn5fzvvss3ldjs868svhrdmgacfa` |

Keybase + password + seed phrases live ONLY in
`~/workspace/goals/gnome-tavern-hackathon-entry/hidden_files/`
(`gnokey-home/`, `keybase-password.txt`, `key*-creation-output.txt`, mode 600).
Never commit them; they are worthless testnet keys, but treat them as secrets
anyway.

Realm path once deployed:
`gno.land/r/g1d3ayp0vq3za7t5wuyk0mzyatp84yputqmntl9l/tavernquest`
Gnoweb: `https://onyx.testnets.gno.land/r/g1d3ayp0vq3za7t5wuyk0mzyatp84yputqmntl9l/tavernquest`
RPC: `https://rpc.onyx.testnets.gno.land:443` (chain `onyx-1`, live, height
~1,565,495 at check time 2 Dec 2026).

## Steps

1. **Fund the deployer** (and, for the demo, the adventurer) from the Onyx
   faucet — either the API (`POST https://faucet.onyx.testnets.gno.land/`)
   or the hub UI at <https://faucet.gno.land>. Target ≈ 5 GNOT (5,000,000
   ugnot) for the deployer: the addpkg storage deposit is charged per byte
   of code (~7.4 KB of realm code) plus gas.
2. **Deploy:** run `./deploy.sh` from the repo root. It runs
   `gnokey maketx addpkg` with `--gas-wanted 20000000` and
   `--max-deposit 5000000ugnot`; if simulation demands a higher deposit,
   raise the cap in the script.
3. **Verify:** open the gnoweb URL — the board Render should answer with
   "# TavernQuest — bounty board / No quests yet."
4. **Seed the demo state** (also the demo-video flow):
   - Patron posts a quest:
     `gnokey maketx call tavern-deployer --pkgpath <PKGPATH> --func PostQuest --args "Paint the tavern sign" --args "Gold letters, no glitter." --args 48 --send 50000000ugnot ...`
   - Adventurer claims: `--func ClaimQuest --args 1` (from `tavern-adventurer`).
   - Adventurer submits proof: `--func SubmitProof --args 1 --args "https://example.com/sign.jpg"`.
   - Patron approves: `--func ApproveAndPay --args 1` (from `tavern-deployer`).
   - Check balances before/after via `abci_query` `bank/balances/<addr>`.

## Environment notes (this VM, learned 2 Dec 2026)

- Egress goes through a proxy. Go's module downloads work, and `curl` reaches
  the Onyx RPC fine, but the `gno` tool's built-in RPC fetcher fails TLS
  ("first record does not look like a TLS handshake"). That is why the local
  mod cache at `~/.config/gno/pkg/mod/` was pre-populated from the gno source
  checkout (packages + `.markers`) — `gno test` then runs fully offline.
  If `gnokey` hits the same TLS issue against the RPC, fall back to signing
  with `--broadcast=false` and broadcasting the signed tx through `curl`
  to `$RPC/broadcast_tx_commit`.
- Toolchain: Go 1.27.4 + gno/gnokey built from gnolang/gno **v1.8.0** source
  at `~/workspace/tools/` (`GNOROOT=~/workspace/tools/gno-src`).

## How the funding blocker was resolved (2 Dec 2026)

The faucet API is JSON-RPC (`drip`, params as an array) but demands an
hCaptcha token, and hCaptcha verification hangs from this VM's cloud
browser. Muhammad solved the captcha in person on the faucet hub
(faucet.gno.land -> Onyx Faucet); 100 GNOT landed in the deployer
(tx 9B25EDF876D639639B311A460DC4AD69640A7A14194DD710CC1D25D0BA28060E,
height 1572772). `gnokey` was then routed through `tools/rpc-relay.py`
(localhost relay forwarding via curl) because its own RPC client fails
TLS through the egress proxy; deploy + seeding ran through the relay.
