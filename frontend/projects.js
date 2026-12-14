// Generated from PROJECT-MAP.md: all 46 tested projects, concepts, anchors, deep dives.
window.PROJECTS = [
  {
    "name": "Coinbase",
    "concepts": "verified registries, smart wallet, proxies, appchain config",
    "anchor": "L1 registry, L8, L9",
    "deepDive": "Model an attestation registry where rotating owners requires re-verification",
    "matchNames": [
      "Coinbase",
      "Coinbase Smart Wallet"
    ]
  },
  {
    "name": "Agglayer",
    "concepts": "bridge, wrapped tokens, manager/admin roles, upgrades",
    "anchor": "L7, L8",
    "deepDive": "Add a per-token admin that must be rotated on every existing token",
    "matchNames": [
      "Agglayer"
    ]
  },
  {
    "name": "Liquity",
    "concepts": "troves, collateral ratio, stability pool, governance",
    "anchor": "L5",
    "deepDive": "Build a trove that redistributes debt when liquidated with an empty pool",
    "matchNames": [
      "Liquity"
    ]
  },
  {
    "name": "USDai",
    "concepts": "vault shares, yield accounting, role-gated mint",
    "anchor": "L5/L10 concepts",
    "deepDive": "Implement share-price accounting with a donation-attack guard",
    "matchNames": [
      "USDai"
    ]
  },
  {
    "name": "Cronos Smart Contracts",
    "concepts": "deployed-contract scope, vaults, referral/fee logic",
    "anchor": "L8",
    "deepDive": "Audit-style exercise: enumerate every external function and its caller",
    "matchNames": [
      "Cronos"
    ]
  },
  {
    "name": "Cronos zkEVM",
    "concepts": "L2 contracts, oracles, vault config drift",
    "anchor": "L6/L8",
    "deepDive": "Write a config-drift checker comparing expected vs live parameters",
    "matchNames": [
      "Cronos"
    ]
  },
  {
    "name": "Whitechain Bridge",
    "concepts": "lock/mint bridge, mapper contracts",
    "anchor": "L7",
    "deepDive": "Add a two-step withdrawal with a challenge window",
    "matchNames": [
      "Whitechain"
    ]
  },
  {
    "name": "1inch",
    "concepts": "limit orders, maker/taker, signature-based fills, hooks",
    "anchor": "L10, L2 allowance",
    "deepDive": "Build a signed limit order filled partially by a taker",
    "matchNames": [
      "1inch"
    ]
  },
  {
    "name": "UACatsDivision",
    "concepts": "NFT mint, caps, sale state, withdraw",
    "anchor": "L1",
    "deepDive": "Add per-wallet mint caps and a reveal phase",
    "matchNames": [
      "UACatsDivision"
    ]
  },
  {
    "name": "Polyester",
    "concepts": "deposit addresses, account abstraction, frozen balances",
    "anchor": "L9",
    "deepDive": "Model deposit-address resolution across two namespaces safely",
    "matchNames": [
      "Polyester"
    ]
  },
  {
    "name": "INTMAX V3",
    "concepts": "verifier contracts, deposits/claims, ZK interface",
    "anchor": "L6/L7 concepts",
    "deepDive": "Write a claim contract gated by a mock verifier interface",
    "matchNames": [
      "INTMAX V3"
    ]
  },
  {
    "name": "OpenZeppelin",
    "concepts": "ERC-20/721, Ownable, proxies, Governor, timelock",
    "anchor": "L2, L8, L10",
    "deepDive": "Rebuild Governor counting from scratch with checkpoints",
    "matchNames": [
      "OpenZeppelin",
      "OpenZeppelin Governor"
    ]
  },
  {
    "name": "ERC-4337 EntryPoint",
    "concepts": "user ops, validation/execution split, deposits, nonce",
    "anchor": "L9",
    "deepDive": "Add a bundler simulation that rejects ops failing validation",
    "matchNames": [
      "ERC-4337 EntryPoint"
    ]
  },
  {
    "name": "Safe",
    "concepts": "multisig, threshold, modules/guards, owner rotation",
    "anchor": "L1, L3",
    "deepDive": "Add a guard that blocks delegatecall executions",
    "matchNames": [
      "Safe"
    ]
  },
  {
    "name": "Uniswap V2/V3/V4",
    "concepts": "AMM math, LP shares, concentrated liquidity, hooks",
    "anchor": "L4",
    "deepDive": "Extend the pool with a TWAP oracle from reserve accumulators",
    "matchNames": [
      "Uniswap"
    ]
  },
  {
    "name": "Chainlink",
    "concepts": "price feeds, aggregator interface, sequencer checks",
    "anchor": "L6",
    "deepDive": "Add an L2 sequencer-uptime check before trusting a price",
    "matchNames": [
      "Chainlink"
    ]
  },
  {
    "name": "Aave V3",
    "concepts": "reserves, aTokens, health factor, liquidation, eMode",
    "anchor": "L5",
    "deepDive": "Add isolated collateral with its own debt ceiling",
    "matchNames": [
      "Aave"
    ]
  },
  {
    "name": "USDT",
    "concepts": "ERC-20 variants, blacklist, pause, fee parameters",
    "anchor": "L2",
    "deepDive": "Model transfer fees and where the fee accrues",
    "matchNames": [
      "USDT"
    ]
  },
  {
    "name": "USDC",
    "concepts": "ERC-20, minters, pauser/blacklister roles, proxy admin",
    "anchor": "L2, L8",
    "deepDive": "Separate minter/pauser/blacklister roles with role admins",
    "matchNames": [
      "USDC"
    ]
  },
  {
    "name": "LayerZero",
    "concepts": "omnichain messaging, endpoint, DVN/executor split",
    "anchor": "L7",
    "deepDive": "Model configurable verification: 2-of-3 DVN approvals",
    "matchNames": [
      "LayerZero"
    ]
  },
  {
    "name": "Wormhole",
    "concepts": "guardian attestation, VAAs, token bridge",
    "anchor": "L7",
    "deepDive": "Verify a VAA-style message with a guardian signature set",
    "matchNames": [
      "Wormhole"
    ]
  },
  {
    "name": "Axelar",
    "concepts": "gateway, express execution, gas service",
    "anchor": "L7",
    "deepDive": "Add express execution with a relayer bond",
    "matchNames": [
      "Axelar"
    ]
  },
  {
    "name": "Across",
    "concepts": "intents, relayer fills, settlement roots, disputes",
    "anchor": "L7",
    "deepDive": "Model an intent filled by a relayer and settled by root",
    "matchNames": [
      "Across"
    ]
  },
  {
    "name": "OP Stack",
    "concepts": "rollup contracts, withdrawal proofs, fault proofs",
    "anchor": "L7/L8 concepts",
    "deepDive": "Model a 7-day withdrawal with a challenge that cancels it",
    "matchNames": [
      "OP Stack"
    ]
  },
  {
    "name": "Arbitrum Nitro",
    "concepts": "rollup, outbox, retryable tickets",
    "anchor": "L7 concepts",
    "deepDive": "Model a retryable ticket with expiry and redemption",
    "matchNames": [
      "Arbitrum Nitro"
    ]
  },
  {
    "name": "zkSync Era",
    "concepts": "zk rollup, diamond proxy, bridgehub",
    "anchor": "L8",
    "deepDive": "Build a diamond-style facet router with a loupe",
    "matchNames": [
      "zkSync Era"
    ]
  },
  {
    "name": "Polygon CDK",
    "concepts": "validium/rollup, DA committee, forced batches",
    "anchor": "L7 concepts",
    "deepDive": "Model DA committee signatures gating batch acceptance",
    "matchNames": [
      "Polygon CDK"
    ]
  },
  {
    "name": "Curve",
    "concepts": "stableswap invariant, amplification, admin fees",
    "anchor": "L4",
    "deepDive": "Implement a simplified two-asset stableswap quote",
    "matchNames": [
      "Curve"
    ]
  },
  {
    "name": "Balancer",
    "concepts": "weighted pools, vault accounting, flash loans",
    "anchor": "L4",
    "deepDive": "Add a flash loan to the pool with a fee and callback check",
    "matchNames": [
      "Balancer"
    ]
  },
  {
    "name": "Compound V2/V3",
    "concepts": "cTokens, interest rate models, Governor Bravo",
    "anchor": "L5, L10",
    "deepDive": "Add a kinked interest-rate model to the lending pool",
    "matchNames": [
      "Compound"
    ]
  },
  {
    "name": "Maker/Sky",
    "concepts": "vaults, stability fee, liquidation auctions, governance",
    "anchor": "L5/L10",
    "deepDive": "Model a debt ceiling per collateral type",
    "matchNames": [
      "Maker/Sky"
    ]
  },
  {
    "name": "Pyth",
    "concepts": "pull oracles, price updates, confidence intervals",
    "anchor": "L6",
    "deepDive": "Reject prices whose confidence interval is too wide",
    "matchNames": [
      "Pyth"
    ]
  },
  {
    "name": "Chronicle",
    "concepts": "oracle, poking, toll/access control",
    "anchor": "L6",
    "deepDive": "Add a toll: only approved readers may read the feed",
    "matchNames": [
      "Chronicle"
    ]
  },
  {
    "name": "API3",
    "concepts": "dAPIs, beacon sets, update triggers",
    "anchor": "L6",
    "deepDive": "Aggregate a beacon set by median",
    "matchNames": [
      "API3"
    ]
  },
  {
    "name": "RedStone",
    "concepts": "data packages, signer verification, timestamps",
    "anchor": "L6",
    "deepDive": "Verify a signed data package with a signer whitelist",
    "matchNames": [
      "RedStone"
    ]
  },
  {
    "name": "0x",
    "concepts": "settler, RFQ/limit orders, allowance targets",
    "anchor": "L2/L10 concepts",
    "deepDive": "Build an RFQ fill where the maker signs a quote",
    "matchNames": [
      "0x"
    ]
  },
  {
    "name": "Kernel",
    "concepts": "modular smart accounts, validators, executors, hooks",
    "anchor": "L9",
    "deepDive": "Add an executor module gated by a hook",
    "matchNames": [
      "Kernel"
    ]
  },
  {
    "name": "Biconomy",
    "concepts": "smart accounts, session keys, paymasters",
    "anchor": "L9",
    "deepDive": "Add session-key policies per target contract",
    "matchNames": [
      "Biconomy"
    ]
  },
  {
    "name": "The Graph",
    "concepts": "staking, delegation, disputes, slashing",
    "anchor": "L10",
    "deepDive": "Add a dispute window that slashes a staked allocation",
    "matchNames": [
      "The Graph"
    ]
  },
  {
    "name": "Peapods",
    "concepts": "index/vault tokens, wrapping, leverage concepts",
    "anchor": "L4/L5 concepts",
    "deepDive": "Model a vault token backed by a basket of two assets",
    "matchNames": [
      "Peapods"
    ]
  },
  {
    "name": "LiveArt",
    "concepts": "NFT marketplace, royalties, listings",
    "anchor": "L1/L2 concepts",
    "deepDive": "Build a listing/escrow sale with royalty split",
    "matchNames": [
      "LiveArt"
    ]
  },
  {
    "name": "Myth Finance DualStake",
    "concepts": "dual staking, reward streams",
    "anchor": "L10",
    "deepDive": "Stream two reward tokens at different rates",
    "matchNames": [
      "Myth Finance DualStake"
    ]
  },
  {
    "name": "The Rig",
    "concepts": "staking/mining-style rewards accounting",
    "anchor": "L10 concepts",
    "deepDive": "Model reward-per-share accounting with late joiners",
    "matchNames": [
      "The Rig"
    ]
  },
  {
    "name": "HMX",
    "concepts": "perpetuals, margin, funding, liquidation",
    "anchor": "L5 concepts",
    "deepDive": "Model a leveraged position with funding payments",
    "matchNames": [
      "HMX"
    ]
  },
  {
    "name": "oStable",
    "concepts": "stablecoin, collateral, redemption",
    "anchor": "L5 concepts",
    "deepDive": "Add redemption at oracle price with a fee",
    "matchNames": [
      "oStable"
    ]
  },
  {
    "name": "Zearn Protocol",
    "concepts": "yield/staking accounting",
    "anchor": "L10 concepts",
    "deepDive": "Model auto-compounding share accounting",
    "matchNames": [
      "Zearn Protocol"
    ]
  }
];
