/**
 * Verify Merkle Tree Integrity
 *
 * Downloads entry data from IPFS, recomputes the Merkle root,
 * and compares it to the on-chain value. This proves the entry
 * list was not tampered with after being committed.
 *
 * Usage: npx ts-node verify-integrity.ts
 */

import { ethers } from "ethers";
import { MerkleTree } from "merkletreejs";
import * as crypto from "crypto";

const RPC_URL = "https://polygon-bor-rpc.publicnode.com";
const CONTRACT_ADDRESS = "0xA3770c96d4FC0f5A3233432aCD48883B3c746383";
const IPFS_GATEWAY = "https://gateway.pinata.cloud/ipfs";

const ROUNDS = [
  {
    "roundNumber": 1,
    "prizeName": "Annapolis",
    "ipfsCid": "bafybeiagemflduyuwastya7c3bpi67wlh7rr23s7iahbpqzseglz7f36c4"
  },
  {
    "roundNumber": 2,
    "prizeName": "Belize City",
    "ipfsCid": "bafybeid7uzxeh37lc3hlckipt5dceilmzs7w6ezmonrdl7cs32jczwml5e"
  },
  {
    "roundNumber": 3,
    "prizeName": "Rome",
    "ipfsCid": "bafybeiayg4xsgxerjbmxkzumpqxbsfb2jxkhdazf34jjrq2tp5dqgvludy"
  }
];

const ABI = [
  "function getRound(uint256 roundNumber) view returns (bytes32 merkleRoot, string ipfsCid, string prizeName, uint256 totalEntries, uint256 randomness, uint256 winnerIndex, bool isFinalized, uint256 vrfRequestId)",
];

interface IpfsEntry {
  entry_id: number;
  participant_id: string;
  email_hash: string;
  wallet_hash: string;
  timestamp: string;
  source: string;
  leaf: string;
}

async function main() {
  const provider = new ethers.JsonRpcProvider(RPC_URL);
  const contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, provider);

  console.log("=".repeat(60));
  console.log("Merkle Tree Integrity Verification");
  console.log("=".repeat(60));
  console.log(`Contract: ${CONTRACT_ADDRESS}`);
  console.log("");

  let allValid = true;

  for (const round of ROUNDS) {
    if (!round.ipfsCid) {
      console.log(`Round ${round.roundNumber}: No IPFS CID, skipping`);
      continue;
    }

    console.log(`Round ${round.roundNumber}: ${round.prizeName}`);
    console.log("-".repeat(60));

    // 1. Get on-chain Merkle root
    const data = await contract.getRound(round.roundNumber);
    const onChainRoot = data[0] as string;
    console.log(`On-chain root: ${onChainRoot}`);

    // 2. Download entry list from IPFS
    console.log(`Downloading from IPFS: ${round.ipfsCid}...`);
    const response = await fetch(`${IPFS_GATEWAY}/${round.ipfsCid}`);
    if (!response.ok) {
      console.log(`  FAILED: Could not download (HTTP ${response.status})`);
      allValid = false;
      continue;
    }
    const ipfsData = await response.json();
    const entries: IpfsEntry[] = Array.isArray(ipfsData) ? ipfsData : ipfsData.entries;
    console.log(`  Downloaded ${entries.length} entries`);

    // 3. Recompute Merkle root from entries
    const leaves = entries.map((e) => Buffer.from(e.leaf.slice(2), "hex"));
    const tree = new MerkleTree(
      leaves,
      (data: Buffer) => crypto.createHash("sha256").update(data).digest(),
      { sortPairs: true },
    );
    const computedRoot = "0x" + tree.getRoot().toString("hex");
    console.log(`Computed root: ${computedRoot}`);

    // 4. Compare
    const isValid = computedRoot.toLowerCase() === onChainRoot.toLowerCase();
    console.log(`Result:        ${isValid ? "PASSED" : "FAILED"}`);
    console.log("");

    if (!isValid) allValid = false;
  }

  console.log("=".repeat(60));
  console.log(allValid ? "ALL ROOTS VERIFIED" : "INTEGRITY CHECK FAILED");
  console.log("=".repeat(60));

  process.exit(allValid ? 0 : 1);
}

main().catch((err) => {
  console.error("Error:", err.message);
  process.exit(1);
});
