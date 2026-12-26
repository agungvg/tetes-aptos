# Tetes — Save by the droplet on Aptos

![Tetes logo](assets/logo.png)

**Play as guest in 10 seconds:** https://agungvg.github.io/tetes-aptos/

Every spend rounds up. Your agent drips the spare change into a Move
**celengan** (piggy bank) on Aptos — hard daily cap, pool-only blast radius,
one-tap kill switch, harvest anytime. The garden grows as you save; the
streak keeps you coming back.

Tetes is built for the way Indonesia already saves: small amounts, often,
in a celengan. It turns that habit into an Aptos-native consumer loop where
an AI agent does the boring part — and Move resources make the agent's
limits impossible to break, not just promised in a terms page.

## Why it wins attention

- **One verb:** drip. Tap a spend, watch the droplet fly, the plant pop,
  coins burst. No wallet popup to play.
- **Agent with a leash:** one named agent, `cap_per_day` enforced on-chain,
  pause instantly. This is the safe-agent-payments pattern consumers need
  before they trust agents with money.
- **Receipts:** every drip emits a `Dripped` event — public proof, streaks,
  and a leaderboard grounded in chain data at mainnet.
- **Honest traction:** guest numbers are labelled guest/demo until real
  mainnet users exist. No inflated claims.

## What's in here

| Path | What |
|---|---|
| `move/sources/celengan.move` | Move module: vault, capped agent drip, streak, pause, harvest, events, views |
| `move/tests/celengan_tests.move` | 6 Move unit tests (cap, stranger, pause, pool, streak, harvest) |
| `src/engine.js` + `tests/` | Pure JS mirror of the Move rules, 8 node tests |
| `web/` | Mobile-first playable guest game (single file, no build step) |
| `scripts/devnet-evidence.sh` | Reproduce the devnet publish + drip flow |
| `evidence/` | Devnet addresses, tx hashes, test output |
| `PITCH.md` / `GRANT-APPLICATION-DRAFT.md` | Aptos Ecosystem Grants package (milestones + stablecoin-split request) |
| `POC-REPORT.md` / `DEMO-SCRIPT.md` | Proof report and 90-second demo script |

## Run it

```bash
npm test                      # JS engine tests (8)
cd move && aptos move test    # Move tests (6) — needs Aptos CLI
python3 -m http.server -d web 8080   # then open http://localhost:8080
```

## Devnet proof

Module `celengan` published on Aptos devnet under
`0xa238b7a9a17b4f9ea2eac750b9556adf6eedca59cf5a18906c547d9d8922d796` —
publish tx `0xb9cf086d49eec6cd607541cf06c19a6a5dc20dc2ac43dacaf49a4ec984f9e780`,
agent drip `0xcbb9be4165b9fbe2221d72a6d9e25c517b3c751a2f475e460dda4a4d288d01e6`,
harvest `0x61350f49938b34b8c75154372ceafdc1d58422f7020ba881a13e43de1ef37a19`,
over-cap drip aborted `E_OVER_CAP(0x4)`. Full table: `evidence/DEVNET.md`.
Explorer: https://explorer.aptoslabs.com/account/0xa238b7a9a17b4f9ea2eac750b9556adf6eedca59cf5a18906c547d9d8922d796?network=devnet

Devnet funds are faucet APT and the network resets periodically; this is a
rehearsal deployment. Mainnet is Milestone 1 in the grant plan.

## Safety model

- Owner pre-funds a **pool**; the agent can only move pool → saved.
- Agent cannot withdraw, harvest, raise its cap, or replace itself.
- Owner can pause, re-cap, re-agent, and harvest at any time.
- No admin key over user vaults; each vault lives under its owner.

## Author

Agung Premana (Lyso) — GitHub [@agungvg](https://github.com/agungvg), Indonesia.
Open source (MIT).
