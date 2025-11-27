# 📝 SimpleSurvey – Beginner-Friendly Solidity Survey Smart Contract

A lightweight, easy-to-understand **survey smart contract** built using Solidity. Designed specifically for beginners who are learning Web3, blockchain fundamentals, and how smart contracts store and manage data on-chain.

This project demonstrates how to create questions, add multiple options, collect votes, and retrieve results — all with transparent blockchain logic.

---

## 📌 Project Description

**SimpleSurvey** is a decentralized survey form that allows the contract owner to create questions and options, while users can vote only once per question. Every vote is stored permanently on the blockchain, ensuring transparency and preventing tampering.

The contract is intentionally simple, readable, and structured to help new developers understand:

- Structs  
- Mappings  
- Events  
- Modifiers  
- Access control  
- Basic CRUD-like operations in Solidity  

---

## 🎯 What It Does

- Lets the **contract deployer** act as the “survey admin.”
- Admin can:
  - Add new survey questions
  - Add answer options to each question
  - Open or close questions
- Users (any wallet address) can:
  - Vote once per question  
  - Select any available option  
- Anyone can:
  - Read questions  
  - Fetch options  
  - View total votes  
  - Check if an address has voted  

Votes are counted on-chain using mappings, making results **trustless** and **fully verifiable**.

---

## ⭐ Features

✔ **Zero parameters needed during deployment**  
✔ **Owner-only question & option creation**  
✔ **One vote per address per question (prevents double-voting)**  
✔ **Open/close survey questions**  
✔ **Get question details and options on-chain**  
✔ **Fetch full vote results as an array**  
✔ **Readable events for indexing in dApps**  
✔ **Simple architecture — perfect for learning**  

---

## 🔗 Deployed Smart Contract

The contract is deployed on **Flare Coston2 Testnet**:

👉 **https://coston2-explorer.flare.network//tx/0x8b01ac2c7a6cd8dbe06803974e52bf561a0cf909cd8b796e0600abfa9fd6886e**

Use this link to view the deployment transaction on the blockchain explorer.

---

## 📜 Smart Contract Code

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title SimpleSurvey - a tiny survey/survey-form contract for beginners
/// @notice Deploy with no constructor inputs. Owner (deployer) adds questions/options. Users answer each question once.
/// @dev This is intentionally simple for learning. Not production hardened.
contract SimpleSurvey {
    address public owner;
    uint256 public questionCount;

    struct Question {
        string text;
        bool exists;
        bool closed;                // owner can close a question to stop answers
        uint256 optionCount;
    }

    // questionId => Question
    mapping(uint256 => Question) public questions;

    // questionId => optionId => option text
    mapping(uint256 => mapping(uint256 => string)) public options;

    // questionId => optionId => votes
    mapping<uint256 => mapping<uint256 => uint256)) public votes;

    // questionId => voter address => hasVoted
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    // Events
    event QuestionAdded(uint256 indexed questionId, string text);
    event OptionAdded(uint256 indexed questionId, uint256 indexed optionId, string text);
    event Answered(uint256 indexed questionId, uint256 indexed optionId, address indexed voter);
    event QuestionClosed(uint256 indexed questionId);
    event QuestionOpened(uint256 indexed questionId);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier questionExists(uint256 _qId) {
        require(questions[_qId].exists, "Question does not exist");
        _;
    }

    constructor() {
        owner = msg.sender; // no inputs
        questionCount = 0;
    }

    function addQuestion(string calldata _text) external onlyOwner {
        questionCount += 1;
        uint256 qId = questionCount;
        questions[qId] = Question({
            text: _text,
            exists: true,
            closed: false,
            optionCount: 0
        });
        emit QuestionAdded(qId, _text);
    }

    function addOption(uint256 _qId, string calldata _optionText) external onlyOwner questionExists(_qId) {
        Question storage q = questions[_qId];
        q.optionCount += 1;
        uint256 optId = q.optionCount;
        options[_qId][optId] = _optionText;
        emit OptionAdded(_qId, optId, _optionText);
    }

    function answer(uint256 _qId, uint256 _optId) external questionExists(_qId) {
        Question storage q = questions[_qId];
        require(!q.closed, "Question closed");
        require(_optId >= 1 && _optId <= q.optionCount, "Invalid option");
        require(!hasVoted[_qId][msg.sender], "Already voted");

        votes[_qId][_optId] += 1;
        hasVoted[_qId][msg.sender] = true;

        emit Answered(_qId, _optId, msg.sender);
    }

    function closeQuestion(uint256 _qId) external onlyOwner questionExists(_qId) {
        Question storage q = questions[_qId];
        q.closed = true;
        emit QuestionClosed(_qId);
    }

    function openQuestion(uint256 _qId) external onlyOwner questionExists(_qId) {
        Question storage q = questions[_qId];
        q.closed = false;
        emit QuestionOpened(_qId);
    }

    function getQuestion(uint256 _qId) external view questionExists(_qId) returns (
        string memory text,
        uint256 optCount,
        bool closed
    ) {
        Question storage q = questions[_qId];
        return (q.text, q.optionCount, q.closed);
    }

    function getOption(uint256 _qId, uint256 _optId) external view questionExists(_qId) returns (string memory optionText) {
        require(_optId >= 1 && _optId <= questions[_qId].optionCount, "Invalid option");
        return options[_qId][_optId];
    }

    function getResults(uint256 _qId) external view questionExists(_qId) returns (uint256[] memory counts) {
        uint256 optCount = questions[_qId].optionCount;
        counts = new uint256[](optCount);
        for (uint256 i = 0; i < optCount; i++) {
            counts[i] = votes[_qId][i + 1];
        }
        return counts;
    }

    function checkHasVoted(uint256 _qId, address _addr) external view questionExists(_qId) returns (bool voted) {
        return hasVoted[_qId][_addr];
    }

    function transferOwnership(address _newOwner) external onlyOwner {
        require(_newOwner != address(0), "Zero address");
        owner = _newOwner;
    }
}
