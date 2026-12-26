# Aptos Devnet Evidence — 2026-12-26

Network: Aptos devnet (chain id 230), fullnode `https://fullnode.devnet.aptoslabs.com/v1`.
Funds: keyless faucet APT (1 APT per account). Devnet resets periodically —
hashes below were live at recording time; reproduce anytime with
`scripts/devnet-evidence.sh`.

- Owner / module address: `0xa238b7a9a17b4f9ea2eac750b9556adf6eedca59cf5a18906c547d9d8922d796`
- Agent address: `0x4d4e50a7c5cae61b8a14a209286f9bed77fef02580cfce5650bbc184e395d2fe`
- Explorer: https://explorer.aptoslabs.com/account/0xa238b7a9a17b4f9ea2eac750b9556adf6eedca59cf5a18906c547d9d8922d796?network=devnet

| Step | Tx hash | Result |
|---|---|---|
| Faucet owner | `ddbc5f5fb71df464d291af6021da4a884589307f7281f12ce28b105b3e8d8083` | 1 APT |
| Faucet agent | `962685cc94b8118aa27b0d299d3de8429e6aee110a96feedd87b919d214572fa` | 1 APT |
| Publish `celengan` (4,452 bytes) | `0xb9cf086d49eec6cd607541cf06c19a6a5dc20dc2ac43dacaf49a4ec984f9e780` | success, gas 32,365 |
| `init_vault(agent, cap=0.05 APT/day)` | `0x68a5b4c823f96a69789d0cc0dd81ca5130048288176789371a89ec709ca7a206` | success |
| `deposit(0.5 APT)` pool | `0x67f8135ee8e7da0333077ce983c1d4afa1a5c816a34c910455a3cb4ca9037a66` | success |
| Agent `drip(0.015 APT)` | `0xcbb9be4165b9fbe2221d72a6d9e25c517b3c751a2f475e460dda4a4d288d01e6` | success |
| Agent over-cap `drip(0.04 APT)` | — (simulation) | **aborted `E_OVER_CAP(0x4)`** as designed |
| `harvest()` | `0x61350f49938b34b8c75154372ceafdc1d58422f7020ba881a13e43de1ef37a19` | success |

`vault_state` after drip: pool `48500000`, saved `1500000`, cap `5000000`,
dripped_today `1500000`, streak `1`, total `1500000`, paused `false` (octas).
After harvest: saved `0`, everything else unchanged.

## Tests

- Move: `aptos move test` → **6 passed, 0 failed** (drip+harvest, over-cap
  abort, stranger abort, paused abort, streak+cap-reset, pool abort).
- JS engine: `node --test tests/engine.test.js` → **8 passed, 0 failed**.

Keys: generated locally, stored outside this repo (mode 600), never
committed. Secret-grep of the repo is clean (see POC-REPORT).
