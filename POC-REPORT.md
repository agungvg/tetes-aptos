# Tetes — POC Report

Date: 2026-12-26 · Builder: Agung Premana (agungvg) · Lane: Aptos Ecosystem Grants ($5k–$50k, rolling)

## Claim

A consumer can play Tetes as guest in under 10 seconds, and the same
savings rules are enforced by a real Move module live on Aptos devnet —
including rejecting an agent drip that exceeds its daily cap.

## Evidence

1. **Move module** `move/sources/celengan.move` compiles with Aptos CLI
   9.7.0 against AptosFramework `mainnet` rev; package 4,452 bytes.
2. **Move tests 6/6 pass**: drip-within-cap + harvest accounting,
   over-cap abort (code 4), stranger abort (3), paused abort (6),
   streak growth + cap reset next day, pool-too-small abort (5).
3. **JS engine tests 8/8 pass** (`node --test`): round-up math, cap,
   pause, pool, streak/gap reset, harvest, garden stages.
4. **Devnet live flow** (full hashes in `evidence/DEVNET.md`): publish →
   init_vault → deposit 0.5 APT → agent drip 0.015 APT → `vault_state`
   reads back exact octas → over-cap drip aborts `E_OVER_CAP(0x4)` →
   harvest returns savings. All txs `Executed successfully`.
5. **Web guest game**: mobile-first single file; signature droplet-arc +
   splash-ring + coin-burst effect on first tap; cap meter, streak,
   receipts feed, league, share-card PNG, pause kill switch — all running
   the same rules (6th drip in a day rejects like the Move abort).
   Screenshots in `screenshots/` (viewed, PNG).
6. **Anti-slop pass**: themed Indonesian terraced-garden world art, solid
   emerald panels (no purple gradient, no glassmorphism, no feature-card
   monotony), 3-word headline, proof numbers above the fold, gesture-first
   interface, honest demo labelling on the league board.

## Honest gaps

- **Traction = 0 real users.** The program gate prefers live product +
  traction; we have live product + devnet proof + open source, and the
  grant ask funds mainnet launch and the first-user loop with public
  metrics. We do not claim users we don't have.
- **Devnet ≠ mainnet.** Faucet funds, network resets; mainnet publish is
  Milestone 1, after a published self-audit pass.
- **Agent is a named key today**, not yet an autonomous service reading
  real spend signals — that's Milestone 2 (manual/receipt entry first).
- **Wallet onboarding** (Petra/Pontem) not wired yet; guest mode first by
  design, wallet at Milestone 1.
- **Token lock-up risk**: grant may pay partly in APT locked 40 days–12
  months; draft requests 70% stablecoin / 30% APT split explicitly.
- Indonesia eligibility: no exclusion found in scout sources; confirm on
  the application form/call before submitting.

## Reproduce

```bash
npm test                                   # 8 JS tests
cd move && aptos move test                 # 6 Move tests
bash scripts/devnet-evidence.sh            # full devnet flow (own keys)
python3 -m http.server -d web 8080         # guest game
```
