# Learn Solidity: From Real Projects

[![Solidity](https://img.shields.io/badge/Solidity-%5E0.8.24-627EEA?style=flat-square&labelColor=110D16)](https://soliditylang.org)
[![Python](https://img.shields.io/badge/Python-3.12-3776AB?style=flat-square&labelColor=110D16)](https://www.python.org)
[![Foundry](https://img.shields.io/badge/Foundry-forge-EA7A28?style=flat-square&labelColor=110D16)](https://book.getfoundry.sh)
[![Lessons](https://img.shields.io/badge/Lessons-10-3ECF8E?style=flat-square&labelColor=110D16)](#the-lessons)
[![Chapters](https://img.shields.io/badge/Chapters-50-3ECF8E?style=flat-square&labelColor=110D16)](#the-lessons)
[![Protocols](https://img.shields.io/badge/Protocols-46-9CDCFE?style=flat-square&labelColor=110D16)](PROJECT-MAP.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-3ECF8E?style=flat-square&labelColor=110D16)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-3ECF8E?style=flat-square&labelColor=110D16)](#contributing)

Learn Solidity by rebuilding the mechanisms of protocols that hold real
money: Safe multisigs, Uniswap pools, Aave lending, Chainlink oracles,
LayerZero messaging, ERC-4337 account abstraction, and more.

Instead of a toy example contract, every concept is anchored in a real
protocol. You read why the mechanism exists, see a small generic example
of the syntax, then write the logic yourself in a simplified model of the
real thing, one small task at a time.

## Screenshots

![Course map: four tracks, progress, search, filters, and the 46 protocol index](docs/screenshots/course-map.png)

*The course map. Four tracks, live progress, search and filters, and an
index of all 46 protocols.*

![Chapter workspace: lesson panel, example snippet, tasks, code editor, and test console](docs/screenshots/chapter.png)

*The chapter workspace. Concept, real project context, a generic example
snippet, numbered tasks, the editor, and the behavioural test console.*

## Who this is for

- Developers who know some programming and want Solidity that transfers
  to real codebases, not just tutorial contracts.
- Smart contract developers and security researchers who want to rebuild
  core protocol mechanisms from scratch to understand them deeply.
- Anyone who finished a beginner tutorial and asked "but how do real
  protocols actually do this?"

No wallet, no tokens, no deployment. Everything runs locally.

## The lessons

| # | Lesson | Anchored in |
|---|--------|-------------|
| 1 | State, structs, mappings, events and access control | UACatsDivision, Coinbase, Safe |
| 2 | ERC-20 the real way | USDC, USDT, OpenZeppelin |
| 3 | Multisig wallet | Safe |
| 4 | AMM: reserves, swaps and LP shares | Uniswap, Curve, Balancer |
| 5 | Lending: collateral, interest and liquidation | Aave, Compound, Liquity |
| 6 | Oracles: reading prices safely | Chainlink, Pyth, API3, RedStone |
| 7 | Bridges and cross-chain messaging | LayerZero, Wormhole, Axelar, Across, Agglayer, Whitechain |
| 8 | Proxies and upgrades | OpenZeppelin, Cronos, Coinbase, Agglayer |
| 9 | Account abstraction and session keys | EntryPoint, Kernel, Biconomy, Coinbase Smart Wallet |
| 10 | Governance, staking and security capstone | Compound, OpenZeppelin Governor, The Graph, 1inch |

See [CURRICULUM.md](CURRICULUM.md) for the full progression and
[PROJECT-MAP.md](PROJECT-MAP.md) for all 46 protocols, the concepts each
one teaches, and a deep-dive exercise for every project.

## How a chapter works

1. **The concept**: the idea, plus the Solidity constructs the tasks use
   (`require`, modifiers, mappings, `delegatecall`, and so on) explained
   plainly.
2. **In the real project**: where this mechanism appears in a production
   protocol and why it is built that way.
3. **Example**: a short, generic snippet showing the syntax pattern in a
   different context. Same shape, different problem. It teaches the
   pattern without being the answer.
4. **Your tasks**: numbered steps to complete in the starter contract.
5. **Hints**: revealed one at a time, only when you ask.
6. **Security note**: what breaks if this mechanism is written wrong.
7. **Show correct result** (optional): if you are stuck after the hints,
   reveal the reference solution to study it. Viewing it does not mark
   the chapter complete. Your own code still has to pass the tests.

## Checking is behavioural, not answer-matching

Your code is not compared to a stored answer. Checking compiles your
contract and runs the chapter's Foundry tests against it, so any
implementation with the right behaviour passes, exactly like real
development.

## Run it

You need [Foundry](https://book.getfoundry.sh/getting-started/installation)
(`forge`) and Python 3. No other dependencies, no build step.

```bash
git clone https://github.com/ozayyyy/LearnSolidity.git
cd LearnSolidity
python3 checker/server.py
# open http://127.0.0.1:8765
```

That serves the course app and the checker together. Progress, your code,
and revealed hints are saved in your browser.

Prefer the terminal?

```bash
python3 checker/check.py list                      # all 50 chapters
python3 checker/check.py show L01C01               # one chapter as JSON
python3 checker/check.py check L01C01 MyFile.sol   # compile + run its tests
python3 checker/check.py verify-all                # every answer passes,
                                                   # every starter compiles
```

The checker API (`/health`, `/manifest`, `/chapters/<id>`,
`/chapters/<id>/answer`, `POST /check`)
runs on localhost only and compiles submitted Solidity, so treat it as a
local development tool. Do not expose it to a network.

## Repository layout

```
lessons/en/<lesson>/<chapter>.md   lesson text, tasks, hints, example
code/lesson-<n>/chapter-<m>/
    starting/Contract.sol          starter code with TODOs
    answer/Contract.sol            reference solution, study after trying
    test/Contract.t.sol            behavioural Foundry tests
checker/                           CLI checker and local app/API server
frontend/                          course app (vanilla JS, no build step)
docs/screenshots/                  README screenshots
tools/build_manifest.py            regenerates manifest.json from lessons
manifest.json                      course data consumed by the frontend
CURRICULUM.md                      lesson map and progression
PROJECT-MAP.md                     46 protocols, concepts and deep dives
```

## A note on the contracts

All lesson text and code in this repository is original. The contracts
are simplified teaching models of public protocol mechanics, written to
isolate one idea per chapter. They are **not production code** and must
not be deployed with real funds. Real protocols have years of audits,
edge cases, and operational safeguards that a teaching model deliberately
leaves out. The security note in each chapter points at what to look for
when you read the real thing.

## Contributing

Corrections, clearer explanations, better examples, and new deep-dive
exercises are welcome. If you add or edit a chapter, keep the structure
(concept, real project, example, tasks, hints, security note), make sure
the starter compiles and the answer passes its tests
(`python3 checker/check.py verify-all`), and regenerate the manifest
(`python3 tools/build_manifest.py`).

## License

MIT. See [LICENSE](LICENSE).
