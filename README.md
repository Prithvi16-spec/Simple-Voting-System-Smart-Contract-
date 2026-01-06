# Simple Voting System Smart Contract

This project implements a simple Ethereum smart contract that enables a fair and transparent voting process between two candidates. Each wallet address is allowed to vote only once, and an administrator controls when voting is active.

## Contract Overview

The contract is written in Solidity version `^0.8.30` and is named `SimpleVoting`. It provides a secure voting mechanism with ownership-based access control and vote tracking.

## Ownership Logic

The ownership logic ensures that only the deployer of the contract has administrative privileges, such as enabling or disabling the voting process.

### Key Components

#### Owner Assignment
The `owner` state variable stores the address of the contract deployer.

Set in the constructor:
```solidity
owner = msg.sender;
```

#### onlyOwner Modifier
Restricts access to administrative functions.

**Validation:**
```solidity
require(msg.sender == owner, "Only owner can perform this action");
```

Applied to functions that control voting status.

#### Privileged Functions
- `setVotingStatus(VotingStatus _status)`: Allows the owner to turn voting ON or OFF.

#### Public Functions
- `vote(uint256 _candidateId)`: Allows any address to vote (subject to constraints).
- `getVotes()`: Returns the vote count for both candidates.

## Voting Control Logic (Voting Filter)

The contract includes a voting status mechanism to control when voting is allowed.

### Voting Status

Implemented using an enum:
```solidity
enum VotingStatus { Off, On }
```

- Voting is **OFF** by default when the contract is deployed.
- Only the owner can change the voting status.

### Enforcement

The `votingIsOn` modifier ensures that votes can only be cast when voting is enabled. Any attempt to vote while voting is OFF will revert the transaction.

## How It Works

1. **Deployment**: The deployer becomes the owner, and voting is initially OFF.
2. **Voting Activation**: The owner enables voting using `setVotingStatus(VotingStatus.On)`.
3. **Voting**: Each wallet can vote once for either Candidate 1 or Candidate 2.
4. **Vote Tracking**: Votes are counted internally and can be queried publicly.
5. **Voting Deactivation**: The owner can turn voting OFF at any time.

## Function Details

### `vote(uint256 _candidateId)` Function

```solidity
function vote(uint256 _candidateId) public votingIsOn {
    require(!hasVoted[msg.sender], "You have already voted");
    require(_candidateId == 1 || _candidateId == 2, "Invalid candidate ID");

    hasVoted[msg.sender] = true;

    if (_candidateId == 1) {
        candidate1Votes++;
    } else {
        candidate2Votes++;
    }

    emit VoteCast(msg.sender, _candidateId);
}
```

**Purpose**: Allows a user to cast a vote for Candidate 1 or Candidate 2.

**Parameters:**
- `_candidateId`:
  - `1` → Candidate 1
  - `2` → Candidate 2

**Visibility:**
- `public`: Any address can call the function.
- Restricted by the `votingIsOn` modifier.

**Functionality:**
1. **Voting Status Check**: Ensures voting is currently ON.
2. **Double Voting Prevention**: Checks the `hasVoted` mapping to ensure the caller has not voted before.
3. **Input Validation**: Ensures the candidate ID is either 1 or 2.
4. **Vote Recording**:
   - Marks the caller as having voted.
   - Increments the appropriate candidate's vote count.
5. **Event Logging**: Emits a `VoteCast` event for transparency.

**Usage Example:**
- A user calls `vote(1)` to vote for Candidate 1.
- The vote is recorded and cannot be repeated by the same wallet.
- Any second attempt to vote will revert.

**Security Notes:**
- Prevents double voting
- Rejects invalid candidate IDs
- Enforces voting status control

### `getVotes()` Function

```solidity
function getVotes() public view returns (uint256 candidate1, uint256 candidate2) {
    return (candidate1Votes, candidate2Votes);
}
```

**Purpose**: Returns the current vote count for both candidates.

**Visibility:**
- `public view`: Anyone can call this function without modifying state.

**Functionality:**
- Returns:
  - Total votes for Candidate 1
  - Total votes for Candidate 2

**Transparency:**
- Ensures anyone can verify election results on-chain.

### `setVotingStatus(VotingStatus _status)` Function

```solidity
function setVotingStatus(VotingStatus _status) public onlyOwner {
    votingStatus = _status;
    emit VotingStatusChanged(_status);
}
```

**Purpose**: Allows the contract owner to enable or disable voting.

**Visibility:**
- `public`
- Restricted by the `onlyOwner` modifier.

**Functionality:**
1. **Access Control**: Only the owner can call this function.
2. **Status Update**: Sets voting status to On or Off.
3. **Event Logging**: Emits a `VotingStatusChanged` event.

**Usage Example:**
- Owner calls `setVotingStatus(VotingStatus.On)` to start voting.
- Owner calls `setVotingStatus(VotingStatus.Off)` to end voting.

