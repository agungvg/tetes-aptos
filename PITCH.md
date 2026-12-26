# Tetes — Pitch

**One line:** Save by the droplet — your agent drips every round-up into a
Move celengan on Aptos, capped on-chain, and your garden grows.

**Play:** https://agungvg.github.io/tetes-aptos/ (guest, 10 seconds, no wallet)
**Code:** https://github.com/agungvg/tetes-aptos (MIT)
**Devnet proof:** devnet module `0xa238b7a9…8922d796::celengan`, publish tx `0xb9cf086d…f9e780`, agent drip + harvest executed, over-cap abort proven (evidence/DEVNET.md)

## The scene

A warung customer in Surabaya pays for kopi susu. The spare change is too
small to think about — so it evaporates, every day, for 270 million
Indonesians who already understand the celengan. Tetes catches the droplet:
round up, agent drips it into savings, streak grows, garden blooms, harvest
when it matters.

## The twist

Agent payments are coming, but nobody hands an agent an open wallet. Tetes
is the consumer-safe shape: the owner pre-funds a pool, names **one** agent,
sets a **hard daily cap in Move**, and keeps a **kill switch**. The agent
literally cannot over-drip, withdraw, or raise its own limit — resource
semantics enforce it. Savings is the friendliest possible first job for a
money agent: worst case, you saved too much.

## Proof today (honest)

- Move module `celengan` compiled + **6/6 unit tests pass** (cap abort,
  stranger abort, pause abort, pool abort, streak/cap-reset, harvest).
- JS engine mirror **8/8 tests pass**; guest game playable on mobile with
  the same rules (try breaking the cap — it rejects like `E_OVER_CAP`).
- **Live Aptos devnet deployment** with real publish/init/deposit/drip/
  harvest transactions (see `evidence/`). Faucet funds, rehearsal network.
- Traction: **zero real users yet.** Guest/demo numbers are labelled as
  such in the product. The grant funds the mainnet launch + first-user
  loop, measured in public.

## Why Aptos

Sub-second finality makes a drip feel instant; Move resources make the
capped-agent guarantee structural; low fees make sub-cent round-ups viable.
Tetes is Aptos-native, not a port: celengan semantics map directly onto
`Coin<AptosCoin>` resources held in the vault.

## The ask

**$20,000 over 3 milestones** (detail in `GRANT-APPLICATION-DRAFT.md`):
mainnet launch + wallet onboarding → agent round-up integrations + streak/
league → public traction report + open-source agent SDK. We respectfully
request a **stablecoin-heavy split (e.g. 70% stablecoin / 30% APT)** so
milestone delivery isn't hostage to token lock-up timing; APT portion
aligns us long-term with the ecosystem.

## Growth loop built in

Daily drip streak → garden stage → share card (PNG) → garden league →
referral drip bonus (Milestone 2). Every loop surface already exists in
guest mode; mainnet turns the same surfaces into on-chain receipts.
