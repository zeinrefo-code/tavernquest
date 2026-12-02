# TavernQuest — a bounty board with on-chain escrow for communities

**TavernQuest** is a Gno.land realm that runs a community bounty board the
way a tavern keeper runs the quest board on the wall: a patron pins a quest
and locks the bounty in escrow, an adventurer claims it and does the work,
and the bounty is paid out on-chain when the patron approves the proof —
or refunded automatically when the deadline passes with no delivery.

Built for the **Gnome Tavern Hackathon** (Gno.land, on DoraHacks).
Project name deliberately does not start with "Gno".

## Live deployment (Onyx testnet)

- Realm: `gno.land/r/g1d3ayp0vq3za7t5wuyk0mzyatp84yputqmntl9l/tavernquest`
- Gnoweb: https://onyx.testnets.gno.land/r/g1d3ayp0vq3za7t5wuyk0mzyatp84yputqmntl9l/tavernquest
- Chain: `onyx-1` · RPC: `https://rpc.onyx.testnets.gno.land:443`
- Status: deployment pending faucet funding of the deployer key — exact
  steps in [docs/DEPLOY.md](docs/DEPLOY.md). All logic is proven by the
  local test suite (see below).

<!-- TODO after deploy: screenshots of the board (empty / claimed / paid) -->
<!-- TODO: demo video link (YouTube, 60–90 s — script below) -->

## How it works

```
OPEN ──ClaimQuest──▶ CLAIMED ──SubmitProof──▶ DELIVERED ──ApproveAndPay──▶ PAID
OPEN ──CancelQuest (poster)──▶ REFUNDED
OPEN|CLAIMED ──deadline passes, ReclaimExpired (anyone)──▶ REFUNDED
```

| Function | Who | What happens |
|---|---|---|
| `PostQuest(title, description, deadlineHours)` + sent ugnot | patron | Creates a quest; the attached coins become the escrowed bounty. Only direct user calls are accepted, so the escrow is always backed by coins that actually arrived. |
| `ClaimQuest(id)` | adventurer | Takes an open quest. One claimer per quest; the poster cannot claim their own quest. |
| `SubmitProof(id, proofURI)` | claimer | Records the proof-of-work link before the deadline; quest becomes DELIVERED. |
| `ApproveAndPay(id)` | poster | Releases the escrow to the claimer. |
| `CancelQuest(id)` | poster | Withdraws an unclaimed quest; escrow returns to the poster. |
| `ReclaimExpired(id)` | anyone | After the deadline, refunds an undelivered quest's escrow to the poster. |
| `Render(path)` | everyone | The board: latest quests at the realm root, full details at `:<id>`. |

Design rules worth noting:

- **Escrow is real.** Bounties are native ugnot held by the realm itself and
  moved only through `BankerTypeRealmSend` sends on the exact transitions
  above — there is no admin key and no way to move funds off-path.
- **Checks before effects.** Every transition validates state, caller, and
  deadline before mutating anything, and marks the quest final before
  paying out.
- **No trusted keeper.** Expiry refunds can be triggered by anyone but can
  only ever pay the poster.

## Architecture

- `realm/tavernquest.gno` — the whole realm (~230 lines): quest struct,
  AVL-tree storage (`gno.land/p/nt/avl/v0`), the six public functions,
  `Render`, and a `ufmt`-based detail view.
- `realm/tavernquest_test.gno` — 6 test functions covering the full
  lifecycle **including real balance assertions** (escrow in, payout out,
  refunds) using the v1.8.0 test stdlib (`testing.SetRealm`,
  `testing.SetOriginSend`, `testing.IssueCoins`) and a readonly banker.
- `deploy.sh` / `docs/DEPLOY.md` — reproducible testnet deployment.

## Run the tests

Toolchain: Go ≥ 1.25 and the `gno` CLI built from
[gnolang/gno](https://github.com/gnolang/gno) **v1.8.0**.

```sh
git clone --depth 1 --branch v1.8.0 https://github.com/gnolang/gno
cd gno && go build -o /usr/local/bin/gno ./gnovm/cmd/gno && cd ..
export GNOROOT=$PWD/gno
cd realm && gno test . -v
```

Expected: **6/6 tests pass** (`TestPostQuest`, `TestLifecyclePay`,
`TestClaimGuards`, `TestCancelQuest`, `TestReclaimExpired`,
`TestRenderBoard`). `gno lint .` is clean.

> Offline note: if `gno test` cannot download the `gno.land/p/nt/*`
> packages, pre-populate `~/.config/gno/pkg/mod/` from the source
> checkout's `examples/gno.land/p/` tree (files + `.markers`), as
> documented in [docs/DEPLOY.md](docs/DEPLOY.md).

## Demo script (60–90 s)

Two throwaway testnet keys: a patron and an adventurer (see DEPLOY.md).

1. **(0:00)** Open the realm on gnoweb — the empty bounty board.
2. **(0:10)** The patron posts *"Paint the tavern sign"* with
   `--send 50000000ugnot`: the bounty is visibly escrowed in the realm,
   the board shows the quest as **open**.
3. **(0:30)** The adventurer calls `ClaimQuest(1)` — the board now shows
   the quest **claimed** by her address.
4. **(0:45)** She calls `SubmitProof(1, <photo link>)` — status
   **delivered**.
5. **(1:00)** The patron calls `ApproveAndPay(1)` — cut to the
   adventurer's balance: **+50 GNOT**, paid straight from escrow; the
   board shows **paid**.
6. **(1:20)** Closing shot: a second quest whose deadline passes is
   refunded to its poster via `ReclaimExpired` — "no keeper, no trust,
   just the board."

## Roadmap (post-hackathon)

- Milestone-based partial payouts for larger quests.
- A dispute window: delivered work auto-pays after N hours unless the
  poster disputes, with a community arbitrator vote.
- GRC20 bounties (any registered token, not just ugnot).
- Patron/adventurer reputation counters rendered on the board.

## License

MIT — do what you want, the tavern is open.
