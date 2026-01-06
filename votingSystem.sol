// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract SimpleVoting {
    // Owner of the contract
    address public owner;

    // Voting status enum
    enum VotingStatus { Off, On }
    VotingStatus public votingStatus;

    // Vote counts for two candidates
    uint256 private candidate1Votes;
    uint256 private candidate2Votes;

    // Track whether an address has already voted
    mapping(address => bool) public hasVoted;

    // Events
    event VoteCast(address indexed voter, uint256 candidateId);
    event VotingStatusChanged(VotingStatus newStatus);

    // Constructor sets the deployer as owner and voting OFF by default
    constructor() {
        owner = msg.sender;
        votingStatus = VotingStatus.Off;
    }

    // Modifier to restrict admin-only functions
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    // Modifier to allow voting only when voting is ON
    modifier votingIsOn() {
        require(votingStatus == VotingStatus.On, "Voting is currently OFF");
        _;
    }

    
    //Cast a vote for Candidate 1 or Candidate 2
    //_candidateId Must be 1 or 2
    
    function vote(uint256 _candidateId) public votingIsOn {
        require(!hasVoted[msg.sender], "You have already voted");
        require(_candidateId == 1 || _candidateId == 2, "Invalid candidate ID");

        hasVoted[msg.sender] = true;

        if (_candidateId == 1) {
            candidate1Votes++;
        } 
        else {
            candidate2Votes++;
        }

        emit VoteCast(msg.sender, _candidateId);
    }

    
    //Returns vote counts for both candidates
    
    function getVotes() public view returns (uint256 candidate1, uint256 candidate2) {
        return (candidate1Votes, candidate2Votes);
    }

    
    //Toggle voting ON or OFF (admin only)
    
    function setVotingStatus(VotingStatus _status) public onlyOwner {
        votingStatus = _status;
        emit VotingStatusChanged(_status);
    }
}