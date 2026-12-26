# Aptos Ecosystem Grants — Application Draft (DO NOT SUBMIT without Lyso tap)

Program: https://aptosnetwork.com/grants/ecosystem — $5k–$50k, rolling,
milestone tranches, may include APT with 40-day–12-month lock-up.
Gate: live product + traction evidence; Aptos-native or open source.
**Honest gate status:** live guest product + devnet deployment + open
source today; real-user traction is the thing this grant funds. We apply
as a launch-stage consumer product, not pretending to have users we don't.

## Applicant

- Name: Agung Premana (Lyso), Indonesia
- GitHub: https://github.com/agungvg
- Project: Tetes — Save by the droplet on Aptos
- Live demo (guest, mobile): https://agungvg.github.io/tetes-aptos/
- Repo (MIT): https://github.com/agungvg/tetes-aptos
- Devnet module: devnet module `0xa238b7a9…8922d796::celengan`, publish tx `0xb9cf086d…f9e780`, agent drip + harvest executed, over-cap abort proven (evidence/DEVNET.md)

## What we're building

A consumer savings game where an AI agent drips spend round-ups into a
Move celengan vault on Aptos: owner-funded pool, one named agent, hard
daily cap enforced by the module, instant pause, harvest anytime, public
`Dripped` event receipts, streak + garden growth + league loop. Guest mode
is playable in 10 seconds with zero wallet friction; wallet connects when
the user is ready to save for real.

## Why Aptos / ecosystem value

- New consumer surface for Aptos in Indonesia (270M people, celengan-native
  savings culture, mobile-first).
- A reference pattern for **safe agent payments** on Move: capped,
  pausable, pool-bounded agents — reusable by other Aptos builders
  (Milestone 3 open-sources the agent SDK + integration guide).
- Every drip is an on-chain transaction + event: real, recurring,
  small-value Aptos activity, not wash volume.

## Milestone plan — ask $20,000

| # | Milestone | Deliverables (verifiable) | Timeline | Amount |
|---|---|---|---|---|
| 1 | Mainnet launch | `celengan` published on Aptos mainnet (audited-style review + bug-bounty-style self-audit notes published); wallet onboarding (Petra/Pontem) in the live app; guest→wallet migration; public status page with module address + first real drips | Weeks 1–4 | $7,000 |
| 2 | Agent round-ups + retention | Agent service that drips from real spend signals (manual spend entry + QRIS-style receipt paste first, partner API if available); streak rewards, garden league on-chain reads, referral drip bonus; Bahasa Indonesia + English; target: 500 wallets with ≥1 drip, 100 with 7-day streak — reported publicly either way | Weeks 5–10 | $8,000 |
| 3 | Open agent SDK + traction report | `tetes-agent` SDK (TypeScript) + docs so any Aptos app can add capped-agent savings; public traction + retention report with raw numbers; demo day video; handover/maintenance plan | Weeks 11–14 | $5,000 |

Total: **$20,000**. Each tranche released on milestone evidence (tx hashes,
live URLs, public metrics), per program terms.

## Payment split request (stablecoin-heavy)

Scout notes grants may include APT with 40-day–12-month lock-up. As a solo
builder funding delivery costs (hosting, audits, user incentives) from the
grant itself, we respectfully request a **70% stablecoin / 30% APT split**
(or the most stablecoin-heavy split the program allows). The APT portion
keeps us aligned and will be used for user drip incentives + liquidity for
the savings loop, not dumped. If the program requires a different split,
we'll adapt the milestone budget — please tell us the available options
before agreement so cash-flow planning is honest.

## Traction evidence today (no inflation)

- Live guest product, mobile playable, share-card + league surfaces built.
- Aptos devnet: module published, vault initialized, agent drip + harvest
  executed with real tx hashes (`evidence/` in repo).
- 6/6 Move tests + 8/8 engine tests, CI-runnable.
- Real users: **0 yet** — pre-launch. Milestone 2 targets are stated above
  and will be reported publicly whether hit or missed.

## Risks & mitigations

- **Mainnet safety:** pool-bounded design caps blast radius per user;
  pause + harvest always available; self-audit + test coverage before
  mainnet; small default caps.
- **Regulation (ID):** Tetes is a self-custodial savings tool, not a
  deposit-taking institution; users hold their own keys and can harvest
  anytime. We'll take local legal advice before mainnet marketing claims.
- **Retention:** streak/garden/league loop already in product; honest
  metrics gate Milestone 3 scope.

## Identity / agreement

Ready for identity verification and grant agreement if selected. Indonesia
eligibility: no exclusion found in program materials; please confirm on
the form/call.
