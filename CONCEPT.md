# Concept — TavernQuest (working title)

**One-liner:** A tavern bounty board for communities: patrons post quests with a
GNOT bounty locked in on-chain escrow; an adventurer claims the quest, submits
proof of work, and the poster releases the bounty — or the bounty auto-refunds
after the deadline if nobody delivers.

## Why this concept (rationale)
- It exercises the things Gno judges can verify: real coin escrow via the realm
  banker, a strict lifecycle state machine, role-based permissions, and a
  Render() surface that makes the whole board readable in a browser.
- The tavern/quest framing fits the "Gnome Tavern" theme without starting the
  project name with "Gno", and the demo story is one sentence long.

## Lifecycle (state machine)
OPEN --claim--> CLAIMED --submitProof--> DELIVERED --approve--> PAID
OPEN --cancel(by poster)--> REFUNDED
CLAIMED --deadline passes, no delivery--> EXPIRED (poster reclaims escrow)
DELIVERED --poster disputes--> stays DELIVERED until deadline, then poster reclaims (v1 rule, documented)

## Scope for v1 (only what tests prove)
- PostQuest(title, description, bounty, deadlineBlocks) — escrows the sent coins.
- ClaimQuest(id) — one active claim per quest; claimer recorded.
- SubmitProof(id, proofURI) — only claimer, only while CLAIMED.
- ApproveAndPay(id) — only poster, only while DELIVERED; pays claimer from escrow.
- CancelQuest(id) — only poster, only while OPEN; refunds escrow.
- ReclaimExpired(id) — anyone may trigger once deadline passed and state is
  OPEN or CLAIMED; refunds poster. (DELIVERED quests are excluded: work was
  delivered, poster must approve or the documented dispute rule applies.)
- Render(path) — markdown board: open quests, claimed, awaiting approval, paid.
- GetQuest(id) view data for tests/front-ends.

## Demo story (60–90 s)
1. Patron posts "Draw the tavern a new sign — 50 GNOT" (coins visibly escrowed).
2. Adventurer claims it; board shows CLAIMED with her address.
3. She submits proof (link); board shows DELIVERED.
4. Patron approves; escrow pays out; board shows PAID + balances before/after.
