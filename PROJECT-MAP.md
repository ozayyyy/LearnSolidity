# Project Map — 46 real Solidity projects

Each project below maps to the
concepts it best teaches, the lesson/chapter anchors in this course
(where it has one), and a deep-dive exercise for after the course.
Projects without a chapter anchor are mapped to the closest lesson and
kept as deep-dive material — the course teaches mechanisms, not
protocol tours.

| Project | Concepts it teaches | Course anchor | Deep-dive exercise |
|---|---|---|---|
| Coinbase | verified registries, smart wallet, proxies, appchain config | L1 registry, L8, L9 | Model an attestation registry where rotating owners requires re-verification |
| Agglayer | bridge, wrapped tokens, manager/admin roles, upgrades | L7, L8 | Add a per-token admin that must be rotated on every existing token |
| Liquity | troves, collateral ratio, stability pool, governance | L5 | Build a trove that redistributes debt when liquidated with an empty pool |
| USDai | vault shares, yield accounting, role-gated mint | L5/L10 concepts | Implement share-price accounting with a donation-attack guard |
| Cronos Smart Contracts | deployed-contract scope, vaults, referral/fee logic | L8 | Audit-style exercise: enumerate every external function and its caller |
| Cronos zkEVM | L2 contracts, oracles, vault config drift | L6/L8 | Write a config-drift checker comparing expected vs live parameters |
| Whitechain Bridge | lock/mint bridge, mapper contracts | L7 | Add a two-step withdrawal with a challenge window |
| 1inch | limit orders, maker/taker, signature-based fills, hooks | L10, L2 allowance | Build a signed limit order filled partially by a taker |
| UACatsDivision | NFT mint, caps, sale state, withdraw | L1 | Add per-wallet mint caps and a reveal phase |
| Polyester | deposit addresses, account abstraction, frozen balances | L9 | Model deposit-address resolution across two namespaces safely |
| INTMAX V3 | verifier contracts, deposits/claims, ZK interface | L6/L7 concepts | Write a claim contract gated by a mock verifier interface |
| OpenZeppelin | ERC-20/721, Ownable, proxies, Governor, timelock | L2, L8, L10 | Rebuild Governor counting from scratch with checkpoints |
| ERC-4337 EntryPoint | user ops, validation/execution split, deposits, nonce | L9 | Add a bundler simulation that rejects ops failing validation |
| Safe | multisig, threshold, modules/guards, owner rotation | L1, L3 | Add a guard that blocks delegatecall executions |
| Uniswap V2/V3/V4 | AMM math, LP shares, concentrated liquidity, hooks | L4 | Extend the pool with a TWAP oracle from reserve accumulators |
| Chainlink | price feeds, aggregator interface, sequencer checks | L6 | Add an L2 sequencer-uptime check before trusting a price |
| Aave V3 | reserves, aTokens, health factor, liquidation, eMode | L5 | Add isolated collateral with its own debt ceiling |
| USDT | ERC-20 variants, blacklist, pause, fee parameters | L2 | Model transfer fees and where the fee accrues |
| USDC | ERC-20, minters, pauser/blacklister roles, proxy admin | L2, L8 | Separate minter/pauser/blacklister roles with role admins |
| LayerZero | omnichain messaging, endpoint, DVN/executor split | L7 | Model configurable verification: 2-of-3 DVN approvals |
| Wormhole | guardian attestation, VAAs, token bridge | L7 | Verify a VAA-style message with a guardian signature set |
| Axelar | gateway, express execution, gas service | L7 | Add express execution with a relayer bond |
| Across | intents, relayer fills, settlement roots, disputes | L7 | Model an intent filled by a relayer and settled by root |
| OP Stack | rollup contracts, withdrawal proofs, fault proofs | L7/L8 concepts | Model a 7-day withdrawal with a challenge that cancels it |
| Arbitrum Nitro | rollup, outbox, retryable tickets | L7 concepts | Model a retryable ticket with expiry and redemption |
| zkSync Era | zk rollup, diamond proxy, bridgehub | L8 | Build a diamond-style facet router with a loupe |
| Polygon CDK | validium/rollup, DA committee, forced batches | L7 concepts | Model DA committee signatures gating batch acceptance |
| Curve | stableswap invariant, amplification, admin fees | L4 | Implement a simplified two-asset stableswap quote |
| Balancer | weighted pools, vault accounting, flash loans | L4 | Add a flash loan to the pool with a fee and callback check |
| Compound V2/V3 | cTokens, interest rate models, Governor Bravo | L5, L10 | Add a kinked interest-rate model to the lending pool |
| Maker/Sky | vaults, stability fee, liquidation auctions, governance | L5/L10 | Model a debt ceiling per collateral type |
| Pyth | pull oracles, price updates, confidence intervals | L6 | Reject prices whose confidence interval is too wide |
| Chronicle | oracle, poking, toll/access control | L6 | Add a toll: only approved readers may read the feed |
| API3 | dAPIs, beacon sets, update triggers | L6 | Aggregate a beacon set by median |
| RedStone | data packages, signer verification, timestamps | L6 | Verify a signed data package with a signer whitelist |
| 0x | settler, RFQ/limit orders, allowance targets | L2/L10 concepts | Build an RFQ fill where the maker signs a quote |
| Kernel | modular smart accounts, validators, executors, hooks | L9 | Add an executor module gated by a hook |
| Biconomy | smart accounts, session keys, paymasters | L9 | Add session-key policies per target contract |
| The Graph | staking, delegation, disputes, slashing | L10 | Add a dispute window that slashes a staked allocation |
| Peapods | index/vault tokens, wrapping, leverage concepts | L4/L5 concepts | Model a vault token backed by a basket of two assets |
| LiveArt | NFT marketplace, royalties, listings | L1/L2 concepts | Build a listing/escrow sale with royalty split |
| Myth Finance DualStake | dual staking, reward streams | L10 | Stream two reward tokens at different rates |
| The Rig | staking/mining-style rewards accounting | L10 concepts | Model reward-per-share accounting with late joiners |
| HMX | perpetuals, margin, funding, liquidation | L5 concepts | Model a leveraged position with funding payments |
| oStable | stablecoin, collateral, redemption | L5 concepts | Add redemption at oracle price with a fee |
| Zearn Protocol | yield/staking accounting | L10 concepts | Model auto-compounding share accounting |

Count: 46 projects.
