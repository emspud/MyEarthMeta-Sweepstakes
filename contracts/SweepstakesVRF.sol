// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";
import {VRFV2PlusClient} from "@chainlink/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";

/**
 * @title SweepstakesVRF
 * @notice Provably fair sweepstakes winner selection using Chainlink VRF v2.5
 * @dev Merkle root is committed before randomness is requested, ensuring fairness
 * @dev Inherits onlyOwner from VRFConsumerBaseV2Plus (via ConfirmedOwner)
 */
contract SweepstakesVRF is VRFConsumerBaseV2Plus {
    // ============ Structs ============

    struct Round {
        bytes32 merkleRoot;      // Committed before VRF request
        string ipfsCid;          // IPFS CID for full entry list
        string prizeName;        // Prize name (e.g., "Rome Italy")
        uint256 totalEntries;    // Total number of entries
        uint256 randomness;      // VRF randomness (0 until fulfilled)
        uint256 winnerIndex;     // Computed winner entry_id
        bool isFinalized;        // Round marked complete
        uint256 vrfRequestId;    // Pending VRF request (0 if none)
    }

    // ============ State Variables ============

    // VRF configuration
    uint256 public subscriptionId;
    bytes32 public keyHash;
    uint32 public callbackGasLimit = 100000;
    uint16 public requestConfirmations = 3;
    uint32 public numWords = 1;
    bool public useNativePayment = true;

    // Round management
    mapping(uint256 => Round) public rounds;
    mapping(uint256 => uint256) public requestIdToRound;
    uint256 public totalRounds;

    // ============ Events ============

    event RoundCreated(
        uint256 indexed roundNumber,
        bytes32 merkleRoot,
        string ipfsCid,
        string prizeName,
        uint256 totalEntries
    );

    event RandomnessRequested(
        uint256 indexed roundNumber,
        uint256 requestId
    );

    event RandomnessFulfilled(
        uint256 indexed roundNumber,
        uint256 randomness,
        uint256 winnerIndex
    );

    event RoundFinalized(
        uint256 indexed roundNumber,
        uint256 winnerIndex
    );

    // ============ Errors ============

    error RoundAlreadyExists(uint256 roundNumber);
    error RoundNotFound(uint256 roundNumber);
    error RoundAlreadyHasRandomness(uint256 roundNumber);
    error RoundNotReadyForRandomness(uint256 roundNumber);
    error RoundAlreadyFinalized(uint256 roundNumber);
    error InvalidTotalEntries();
    error InvalidMerkleRoot();

    // ============ Constructor ============

    /**
     * @param _vrfCoordinator Chainlink VRF Coordinator address
     * @param _subscriptionId Chainlink VRF subscription ID
     * @param _keyHash Chainlink VRF key hash
     */
    constructor(
        address _vrfCoordinator,
        uint256 _subscriptionId,
        bytes32 _keyHash
    ) VRFConsumerBaseV2Plus(_vrfCoordinator) {
        subscriptionId = _subscriptionId;
        keyHash = _keyHash;
    }

    // ============ Admin Functions ============

    /**
     * @notice Create a new round with committed Merkle root
     * @dev Must be called BEFORE requesting randomness
     * @param roundNumber The round number (1, 2, 3, etc.)
     * @param merkleRoot The Merkle root of all entries
     * @param ipfsCid IPFS CID where full entry list is stored
     * @param totalEntries Total number of entries in the tree
     */
    function createRound(
        uint256 roundNumber,
        bytes32 merkleRoot,
        string calldata ipfsCid,
        string calldata prizeName,
        uint256 totalEntries
    ) external onlyOwner {
        if (rounds[roundNumber].merkleRoot != bytes32(0)) {
            revert RoundAlreadyExists(roundNumber);
        }
        if (merkleRoot == bytes32(0)) {
            revert InvalidMerkleRoot();
        }
        if (totalEntries == 0) {
            revert InvalidTotalEntries();
        }

        rounds[roundNumber] = Round({
            merkleRoot: merkleRoot,
            ipfsCid: ipfsCid,
            prizeName: prizeName,
            totalEntries: totalEntries,
            randomness: 0,
            winnerIndex: 0,
            isFinalized: false,
            vrfRequestId: 0
        });

        if (roundNumber > totalRounds) {
            totalRounds = roundNumber;
        }

        emit RoundCreated(roundNumber, merkleRoot, ipfsCid, prizeName, totalEntries);
    }

    /**
     * @notice Request VRF randomness for a round
     * @dev Round must exist and not already have randomness
     * @param roundNumber The round to request randomness for
     * @return requestId The VRF request ID
     */
    function requestRandomness(uint256 roundNumber) external onlyOwner returns (uint256 requestId) {
        Round storage round = rounds[roundNumber];

        if (round.merkleRoot == bytes32(0)) {
            revert RoundNotFound(roundNumber);
        }
        if (round.randomness != 0) {
            revert RoundAlreadyHasRandomness(roundNumber);
        }

        requestId = s_vrfCoordinator.requestRandomWords(
            VRFV2PlusClient.RandomWordsRequest({
                keyHash: keyHash,
                subId: subscriptionId,
                requestConfirmations: requestConfirmations,
                callbackGasLimit: callbackGasLimit,
                numWords: numWords,
                extraArgs: VRFV2PlusClient._argsToBytes(
                    VRFV2PlusClient.ExtraArgsV1({nativePayment: useNativePayment})
                )
            })
        );

        round.vrfRequestId = requestId;
        requestIdToRound[requestId] = roundNumber;

        emit RandomnessRequested(roundNumber, requestId);
    }

    /**
     * @notice Finalize a round after winner has been selected
     * @param roundNumber The round to finalize
     */
    function finalizeRound(uint256 roundNumber) external onlyOwner {
        Round storage round = rounds[roundNumber];

        if (round.merkleRoot == bytes32(0)) {
            revert RoundNotFound(roundNumber);
        }
        if (round.randomness == 0) {
            revert RoundNotReadyForRandomness(roundNumber);
        }
        if (round.isFinalized) {
            revert RoundAlreadyFinalized(roundNumber);
        }

        round.isFinalized = true;

        emit RoundFinalized(roundNumber, round.winnerIndex);
    }

    // ============ VRF Callback ============

    /**
     * @notice Chainlink VRF callback - computes and stores winner
     * @dev Only callable by VRF Coordinator
     */
    function fulfillRandomWords(
        uint256 requestId,
        uint256[] calldata randomWords
    ) internal override {
        uint256 roundNumber = requestIdToRound[requestId];
        Round storage round = rounds[roundNumber];

        uint256 randomness = randomWords[0];
        round.randomness = randomness;

        // Compute winner: randomness % totalEntries
        uint256 winnerIndex = randomness % round.totalEntries;
        round.winnerIndex = winnerIndex;

        emit RandomnessFulfilled(roundNumber, randomness, winnerIndex);
    }

    // ============ View Functions ============

    /**
     * @notice Get full round data
     * @param roundNumber The round to query
     */
    function getRound(uint256 roundNumber) external view returns (
        bytes32 merkleRoot,
        string memory ipfsCid,
        string memory prizeName,
        uint256 totalEntries,
        uint256 randomness,
        uint256 winnerIndex,
        bool isFinalized,
        uint256 vrfRequestId
    ) {
        Round storage round = rounds[roundNumber];
        return (
            round.merkleRoot,
            round.ipfsCid,
            round.prizeName,
            round.totalEntries,
            round.randomness,
            round.winnerIndex,
            round.isFinalized,
            round.vrfRequestId
        );
    }

    /**
     * @notice Verify winner computation (pure function for external verification)
     * @param randomness The VRF randomness
     * @param totalEntries Total number of entries
     * @return winnerIndex The computed winner
     */
    function computeWinnerIndex(
        uint256 randomness,
        uint256 totalEntries
    ) external pure returns (uint256 winnerIndex) {
        require(totalEntries > 0, "No entries");
        return randomness % totalEntries;
    }

    // ============ Configuration Functions ============

    /**
     * @notice Update VRF configuration
     */
    function setVRFConfig(
        uint256 _subscriptionId,
        bytes32 _keyHash,
        uint32 _callbackGasLimit,
        uint16 _requestConfirmations,
        bool _useNativePayment
    ) external onlyOwner {
        subscriptionId = _subscriptionId;
        keyHash = _keyHash;
        callbackGasLimit = _callbackGasLimit;
        requestConfirmations = _requestConfirmations;
        useNativePayment = _useNativePayment;
    }
}
