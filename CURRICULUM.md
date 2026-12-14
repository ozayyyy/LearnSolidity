# Curriculum — Solidity from Real Projects

Ten lessons, five chapters each, 50 chapters total. Every concept is
anchored in a real protocol, rebuilt as a small
original teaching model. Difficulty rises lesson by lesson; the same
project returns at deeper levels (e.g. OpenZeppelin in Lessons 2, 8, 10;
Coinbase in Lessons 1, 8, 9).

| # | Lesson | Concepts | Anchor projects |
|---|--------|----------|-----------------|
| 1 | State, structs, mappings, events, access control | state vars, constructor, struct/array, mapping, events/indexed, modifiers | UACatsDivision, Coinbase, Safe |
| 2 | ERC-20 the real way | balances, transfer, nested allowance mapping, transferFrom, mint/burn, pause/blacklist controls | USDC, USDT, OpenZeppelin |
| 3 | Multisig wallet | owners/threshold, proposals, confirmations, execution, owner rotation | Safe |
| 4 | AMM | reserves, constant product, swap fee, LP shares, slippage/deadline | Uniswap, Curve, Balancer |
| 5 | Lending | collateral, LTV borrow, interest accrual, health factor, liquidation | Aave V3, Compound, Liquity |
| 6 | Oracles | feed interface, decimal normalization, staleness, fallback, deviation guard | Chainlink, Pyth, API3, RedStone |
| 7 | Bridges & messaging | lock/mint, message nonce, replay protection, attestation, rate limits | LayerZero, Wormhole, Axelar, Across, Agglayer, Whitechain |
| 8 | Proxies & upgrades | delegatecall, EIP-1967 slot, initializer, admin separation, storage layout | OpenZeppelin, Cronos, Coinbase, Agglayer |
| 9 | Account abstraction | execute, op nonce/replay, session keys, batching, paymaster checks | EntryPoint, Kernel, Biconomy, Coinbase Smart Wallet |
| 10 | Governance, staking & security capstone | delegation, snapshots, timelock, staking rewards, reentrancy/CEI, invariants | Compound, OpenZeppelin Governor, The Graph, 1inch |

## Progression logic

- Lessons 1–2: language fundamentals, but always inside a real shape
  (a mint, a registry, a token) instead of toy examples.
- Lessons 3–5: whole-system models — wallet, exchange, lending market.
  Each chapter adds one mechanism to a contract that keeps growing.
- Lessons 6–7: trusting outside data — prices first, then cross-chain
  messages. Both are "someone else tells you something; verify it."
- Lessons 8–9: who controls the contract — upgrade authority, then
  account-level authority and delegated session keys.
- Lesson 10: collective control (governance/timelock), staking
  accounting, and a defensive security capstone.

## How a chapter works

1. Read the concept — including the Solidity constructs the tasks use —
   and where it appears in the real project.
2. Study the short generic example: same syntax pattern, different
   problem, so you know the shape before you write your own logic.
3. Open the starter contract; complete the numbered TODO tasks.
4. Run the checker. It compiles your contract and runs behavioural
   Foundry tests — equivalent implementations pass.
5. Read the security note: what breaks if the mechanism is wrong.
   Hints are progressive; the reference answer is for study after a
   genuine attempt.
