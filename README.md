# My Earth Meta Sweepstakes Verification

This repository contains everything needed to independently verify that the My Earth Meta sweepstakes was conducted fairly. Every step was recorded on the Polygon blockchain using Chainlink VRF for provably random winner selection.

## Results

| Round | Prize | Winner Verification ID | Total Entries |
|-------|-------|----------------------|---------------|
| 1 | Annapolis | **P-266311** | 24,140 |
| 2 | Belize City | **P-289506** | 24,139 |
| 3 | Rome | **P-217455** | 24,138 |

## How It Works

Each drawing follows the same process:

1. **Entry list committed** — All entries are compiled into a Merkle tree and uploaded to IPFS. The Merkle root is published on-chain. This locks the entry list before anyone knows the random number.
2. **Randomness requested** — The contract requests a random number from [Chainlink VRF](https://chain.link/vrf), a tamper-proof randomness source that no one, including us, can influence.
3. **Winner computed on-chain** — When Chainlink delivers the random number, the contract automatically computes the winner:

```
winner_entry_id = randomness % total_entries
```

4. **Round finalized** — The round is permanently sealed on-chain.

After each round, the specific winning entry is removed from the next round's pool and entries are reindexed from 0. A person with multiple entries can still win in a later round — only the single winning entry is removed, not all of their entries.

## Smart Contract

- **Network:** Polygon
- **Contract:** [0xA3770c96d4FC0f5A3233432aCD48883B3c746383](https://polygonscan.com/address/0xA3770c96d4FC0f5A3233432aCD48883B3c746383)
- **Source code:** [contracts/SweepstakesVRF.sol](contracts/SweepstakesVRF.sol)
- **VRF:** [Chainlink VRF v2.5](https://vrf.chain.link)

---

## Round 1: Annapolis

### On-Chain Transactions

| Step | Transaction | Description |
|------|------------|-------------|
| 1. Create Round | [0x4d0f19fe...2d3f575c](https://polygonscan.com/tx/0x4d0f19fe15b82dad3a5365e7b563894b1fd834c3362abda0c7c25af32d3f575c) | Commits Merkle root and IPFS CID on-chain |
| 2. Request Randomness | [0xb53ec95a...7bcbf41b](https://polygonscan.com/tx/0xb53ec95afe83a23c0844bc2912ce2b1a3ac14380bb4f5e68d79f68097bcbf41b) | Requests VRF randomness from Chainlink |
| 3. VRF Fulfillment | [0x3c2f35d1...7aa154cc](https://polygonscan.com/tx/0x3c2f35d1730e6dc10a87b23919de3f8cc02f03f373ddb727adc740c27aa154cc) | Chainlink delivers randomness (automated, not from us) |
| 4. Finalize | [0x839687ea...35601f9e](https://polygonscan.com/tx/0x839687ead80cd71e69c8063d960b5c2eb310e7a5b3f35cd90aaff16d35601f9e) | Permanently seals the round |

### Data

- **Entry List (IPFS):** [bafybeiagemflduyuwastya7c3bpi67wlh7rr23s7iahbpqzseglz7f36c4](https://gateway.pinata.cloud/ipfs/bafybeiagemflduyuwastya7c3bpi67wlh7rr23s7iahbpqzseglz7f36c4)
- **Total Entries:** 24,140
- **Merkle Root:** `0x8cdd15a1eb215f7f7bac09f19967aff3a3838a30cf4c953298730f653f7aad00`

### Winner Verification

```
randomness:    77910969391983188316058106295961238543518205584490715411241106990180558547843
total_entries: 24140

77910969391983188316058106295961238543518205584490715411241106990180558547843 % 24140 = 22263

Winner Entry ID: 22263
Verification:    PASSED
```

**Winner Verification ID:** P-266311

Full round data: [results/round-1-annapolis.json](results/round-1-annapolis.json)

---

## Round 2: Belize City

### On-Chain Transactions

| Step | Transaction | Description |
|------|------------|-------------|
| 1. Create Round | [0x66099bf6...dedcecff](https://polygonscan.com/tx/0x66099bf6c10a81ae3ffc454f40386c767ae72ac4f30f2d0fdf6d6081dedcecff) | Commits Merkle root and IPFS CID on-chain |
| 2. Request Randomness | [0x56180772...0b5c94b7](https://polygonscan.com/tx/0x56180772f56a5a729f3553b8c6ac91fa96ad2d98e089f2143eceb4f40b5c94b7) | Requests VRF randomness from Chainlink |
| 3. VRF Fulfillment | [0x20941168...07f7adac](https://polygonscan.com/tx/0x209411683311d518dc7a022a9c3cc1009ef8eaf69e17c75bef9d888c07f7adac) | Chainlink delivers randomness (automated, not from us) |
| 4. Finalize | [0xad735473...e2df3ea7](https://polygonscan.com/tx/0xad735473eec9d2868e14d81439c0d73711237ef8c4eee309fc1e070ae2df3ea7) | Permanently seals the round |

### Data

- **Entry List (IPFS):** [bafybeid7uzxeh37lc3hlckipt5dceilmzs7w6ezmonrdl7cs32jczwml5e](https://gateway.pinata.cloud/ipfs/bafybeid7uzxeh37lc3hlckipt5dceilmzs7w6ezmonrdl7cs32jczwml5e)
- **Total Entries:** 24,139
- **Merkle Root:** `0xc9655e4b3617bc916cbf219efdec715c8d6cfedf9f71939e717f9b93f7fdc517`

### Winner Verification

```
randomness:    53708228562922357004698702670372099282920539681985959924513495529887188019385
total_entries: 24139

53708228562922357004698702670372099282920539681985959924513495529887188019385 % 24139 = 4019

Winner Entry ID: 4019
Verification:    PASSED
```

**Winner Verification ID:** P-289506

Full round data: [results/round-2-belize-city.json](results/round-2-belize-city.json)

---

## Round 3: Rome

### On-Chain Transactions

| Step | Transaction | Description |
|------|------------|-------------|
| 1. Create Round | [0xfec74515...1597ebfb](https://polygonscan.com/tx/0xfec74515be9f6b0f475c24d75f1619d76a546d178e0d78c4f3742f751597ebfb) | Commits Merkle root and IPFS CID on-chain |
| 2. Request Randomness | [0xd63bef1a...2c735e46](https://polygonscan.com/tx/0xd63bef1adfb943a0953c16673ac1038f6abda9da60598e26f50545a02c735e46) | Requests VRF randomness from Chainlink |
| 3. VRF Fulfillment | [0x97f28488...96f84a92](https://polygonscan.com/tx/0x97f28488f1a4eda79e3b0068cf4c2a9aca76b5cb21b1067cd755561896f84a92) | Chainlink delivers randomness (automated, not from us) |
| 4. Finalize | [0x605ed514...d02ac777](https://polygonscan.com/tx/0x605ed51406e1d8553f52966a0cf59e8763f13ca9bdcaccc2ae251bded02ac777) | Permanently seals the round |

### Data

- **Entry List (IPFS):** [bafybeiayg4xsgxerjbmxkzumpqxbsfb2jxkhdazf34jjrq2tp5dqgvludy](https://gateway.pinata.cloud/ipfs/bafybeiayg4xsgxerjbmxkzumpqxbsfb2jxkhdazf34jjrq2tp5dqgvludy)
- **Total Entries:** 24,138
- **Merkle Root:** `0x3f32d4343f00df4987f7c162fd4239b9e8c96217689dcc64652fb281b0cd26f9`

### Winner Verification

```
randomness:    73428123301150672329652050030317287723616884492153955926048986092200698056601
total_entries: 24138

73428123301150672329652050030317287723616884492153955926048986092200698056601 % 24138 = 3039

Winner Entry ID: 3039
Verification:    PASSED
```

**Winner Verification ID:** P-217455

Full round data: [results/round-3-rome.json](results/round-3-rome.json)

---

## How to Find Your Entries

Before the drawing, every participant was emailed a **Verification ID** (format: `P-XXXXXX`). To find your entries:

1. Open the IPFS entry list link for any round (see "Entry List (IPFS)" above)
2. Search the JSON for your Verification ID (e.g., `P-847293`)
3. You will see all your entries with their `entry_id`, `email_hash`, and `wallet_hash`

Your actual email and wallet addresses are never published. Only salted SHA-256 hashes are stored.

## How to Verify

### Option 1: Click the Links

Every transaction link above goes to Polygonscan where you can see the decoded on-chain data. In particular:

- **Create Round** transaction shows the Merkle root and IPFS CID that were committed
- **VRF Fulfillment** transaction shows the randomness value and computed winner (this transaction is FROM Chainlink, not from us)
- **Finalize** transaction shows the sealed winner index

### Option 2: Run the Verification Scripts

```bash
cd scripts
npm install

# Verify winner computation for all rounds
npx ts-node verify-winner.ts

# Verify Merkle tree integrity (downloads from IPFS, recomputes root)
npx ts-node verify-integrity.ts
```

These scripts read data directly from the blockchain and IPFS. They do not depend on any My Earth Meta systems.

## Algorithm Details

### Winner Selection

```
winner_entry_id = vrf_randomness % total_entries
```

This formula is computed on-chain by the smart contract in the `fulfillRandomWords` function (line 213 of SweepstakesVRF.sol). The same formula is used off-chain for display purposes. Anyone can verify they match.

### Merkle Tree

Each entry becomes a leaf in the Merkle tree:

```
leaf_string = "entry_id|email_hash|wallet_hash|timestamp|source"
leaf_hash   = SHA-256(leaf_string)
```

The tree uses SHA-256 with sorted pairs. The root is committed on-chain before randomness is requested.

### Entry Exclusion Between Rounds

Each person can have multiple entries in the pool. After each round, only the **single winning entry** is removed from the next round's entry list, and all remaining entries are reindexed from 0. This means:

- The same person **can** win multiple prizes — only the one winning entry is removed, not all of their entries
- Each round has a fresh Merkle tree with a different root
- Entry IDs in later rounds will not match entry IDs in earlier rounds for the same person (because of reindexing)

To see this in action, open [`participants.json`](participants.json). It shows every participant's entry count per round. If someone won a round, you'll see their count drop by 1 in the next round.
