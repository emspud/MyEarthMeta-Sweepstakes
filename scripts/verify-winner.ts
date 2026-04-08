/**
 * Verify Sweepstakes Winners
 *
 * Reads data directly from the blockchain and recomputes
 * winner_entry_id = randomness % total_entries
 * for each round. No My Earth Meta systems are needed.
 *
 * Usage: npx ts-node verify-winner.ts
 */

import { ethers } from "ethers";

const RPC_URL = "https://polygon-bor-rpc.publicnode.com";
const CONTRACT_ADDRESS = "0xA3770c96d4FC0f5A3233432aCD48883B3c746383";

const ROUNDS = [
  {
    "roundNumber": 1,
    "prizeName": "Annapolis"
  },
  {
    "roundNumber": 2,
    "prizeName": "Belize City"
  },
  {
    "roundNumber": 3,
    "prizeName": "Rome"
  }
];

const ABI = [
  "function getRound(uint256 roundNumber) view returns (bytes32 merkleRoot, string ipfsCid, string prizeName, uint256 totalEntries, uint256 randomness, uint256 winnerIndex, bool isFinalized, uint256 vrfRequestId)",
  "function computeWinnerIndex(uint256 randomness, uint256 totalEntries) pure returns (uint256 winnerIndex)",
];

async function main() {
  const provider = new ethers.JsonRpcProvider(RPC_URL);
  const contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, provider);

  console.log("=".repeat(60));
  console.log("Sweepstakes Winner Verification");
  console.log("=".repeat(60));
  console.log(`Contract: ${CONTRACT_ADDRESS}`);
  console.log(`Network:  ${RPC_URL}`);
  console.log("");

  let allValid = true;

  for (const round of ROUNDS) {
    const data = await contract.getRound(round.roundNumber);
    const [merkleRoot, ipfsCid, prizeName, totalEntries, randomness, winnerIndex, isFinalized] = data;

    console.log(`Round ${round.roundNumber}: ${prizeName}`);
    console.log("-".repeat(60));
    console.log(`Total Entries: ${totalEntries.toString()}`);
    console.log(`Randomness:    ${randomness.toString()}`);
    console.log(`Winner Index:  ${winnerIndex.toString()}`);
    console.log(`Finalized:     ${isFinalized}`);
    console.log(`IPFS CID:      ${ipfsCid}`);

    // Recompute
    const computed = randomness % totalEntries;
    const isValid = computed === winnerIndex;

    console.log("");
    console.log(`Verification: ${randomness.toString()} % ${totalEntries.toString()} = ${computed.toString()}`);
    console.log(`Result:       ${isValid ? "PASSED" : "FAILED"}`);
    console.log("");

    if (!isValid) allValid = false;
  }

  console.log("=".repeat(60));
  console.log(allValid ? "ALL ROUNDS VERIFIED" : "VERIFICATION FAILED");
  console.log("=".repeat(60));

  process.exit(allValid ? 0 : 1);
}

main().catch((err) => {
  console.error("Error:", err.message);
  process.exit(1);
});
