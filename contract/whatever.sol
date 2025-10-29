// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title Amrita Ki Sarkar - A simple decentralized voting system
/// @author 
/// @notice This is a beginner-level voting contract for learning purposes
/// @dev This contract allows an admin to create candidates and voters to vote once.

contract AmritaKiSarkar {

    // --- STRUCTS ---
    struct Candidate {
        uint id;
        string name;
        uint voteCount;
    }

    // --- STATE VARIABLES ---
    address public admin;                      // The contract deployer (election admin)
    mapping(uint => Candidate) public candidates; // Candidate ID to Candidate mapping
    mapping(address => bool) public hasVoted;     // Track if a voter has already voted
    uint public candidatesCount;               // Total number of candidates
    bool public electionStarted;               // Election state

    // --- EVENTS ---
    event CandidateAdded(uint id, string name);
    event Voted(address voter, uint candidateId);
    event ElectionStarted();
    event ElectionEnded();

    // --- MODIFIERS ---
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }

    modifier electionOngoing() {
        require(electionStarted, "Election has not started");
        _;
    }

    // --- CONSTRUCTOR ---
    constructor() {
        admin = msg.sender;
    }

    // --- FUNCTIONS ---

    /// @notice Add a candidate (only admin)
    /// @param _name The name of the candidate
    function addCandidate(string memory _name) public onlyAdmin {
        require(!electionStarted, "Cannot add candidates after election starts");
        candidatesCount++;
        candidates[candidatesCount] = Candidate(candidatesCount, _name, 0);
        emit CandidateAdded(candidatesCount, _name);
    }

    /// @notice Start the election (only admin)
    function startElection() public onlyAdmin {
        require(!electionStarted, "Election already started");
        electionStarted = true;
        emit ElectionStarted();
    }

    /// @notice End the election (only admin)
    function endElection() public onlyAdmin {
        require(electionStarted, "Election not started yet");
        electionStarted = false;
        emit ElectionEnded();
    }

    /// @notice Vote for a candidate by ID
    /// @param _candidateId The ID of the candidate you want to vote for
    function vote(uint _candidateId) public electionOngoing {
        require(!hasVoted[msg.sender], "You have already voted");
        require(_candidateId > 0 && _candidateId <= candidatesCount, "Invalid candidate ID");

        hasVoted[msg.sender] = true;
        candidates[_candidateId].voteCount++;

        emit Voted(msg.sender, _candidateId);
    }

    /// @notice Get candidate info
    /// @param _id Candidate ID
    /// @return name Candidate name
    /// @return votes Number of votes received
    function getCandidate(uint _id) public view returns (string memory name, uint votes) {
        Candidate memory c = candidates[_id];
        return (c.name, c.voteCount);
    }
}

