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
    mapping(uint256 => mapping(uint256 => uint256)) public votes;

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

    /// @notice Add a new question (owner only)
    /// @param _text The question text (example: "What's your favorite color?")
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

    /// @notice Add an option to an existing question (owner only)
    /// @param _qId question id
    /// @param _optionText option text (example: "Blue")
    function addOption(uint256 _qId, string calldata _optionText) external onlyOwner questionExists(_qId) {
        Question storage q = questions[_qId];
        q.optionCount += 1;
        uint256 optId = q.optionCount;
        options[_qId][optId] = _optionText;
        emit OptionAdded(_qId, optId, _optionText);
    }

    /// @notice Answer a question by selecting an option
    /// @param _qId question id
    /// @param _optId option id
    function answer(uint256 _qId, uint256 _optId) external questionExists(_qId) {
        Question storage q = questions[_qId];
        require(!q.closed, "Question closed");
        require(_optId >= 1 && _optId <= q.optionCount, "Invalid option");
        require(!hasVoted[_qId][msg.sender], "Already voted");

        votes[_qId][_optId] += 1;
        hasVoted[_qId][msg.sender] = true;

        emit Answered(_qId, _optId, msg.sender);
    }

    /// @notice Close a question so no more answers are accepted (owner only)
    /// @param _qId question id
    function closeQuestion(uint256 _qId) external onlyOwner questionExists(_qId) {
        Question storage q = questions[_qId];
        q.closed = true;
        emit QuestionClosed(_qId);
    }

    /// @notice Re-open a closed question (owner only)
    /// @param _qId question id
    function openQuestion(uint256 _qId) external onlyOwner questionExists(_qId) {
        Question storage q = questions[_qId];
        q.closed = false;
        emit QuestionOpened(_qId);
    }

    /// @notice Get a question text and number of options
    /// @param _qId question id
    /// @return text question text
    /// @return optCount number of options
    /// @return closed whether the question is closed
    function getQuestion(uint256 _qId) external view questionExists(_qId) returns (
        string memory text,
        uint256 optCount,
        bool closed
    ) {
        Question storage q = questions[_qId];
        return (q.text, q.optionCount, q.closed);
    }

    /// @notice Get a specific option text for a question
    /// @param _qId question id
    /// @param _optId option id
    /// @return optionText the option text
    function getOption(uint256 _qId, uint256 _optId) external view questionExists(_qId) returns (string memory optionText) {
        require(_optId >= 1 && _optId <= questions[_qId].optionCount, "Invalid option");
        return options[_qId][_optId];
    }

    /// @notice Get vote counts for all options of a question
    /// @dev returns a dynamic array of counts; index 0 corresponds to optionId=1
    /// @param _qId question id
    /// @return counts array of vote counts
    function getResults(uint256 _qId) external view questionExists(_qId) returns (uint256[] memory counts) {
        uint256 optCount = questions[_qId].optionCount;
        counts = new uint256[](optCount);
        for (uint256 i = 0; i < optCount; i++) {
            counts[i] = votes[_qId][i + 1]; // optionId is i+1
        }
        return counts;
    }

    /// @notice Check if an address has voted on a question
    /// @param _qId question id
    /// @param _addr address to check
    /// @return voted true if address has voted
    function checkHasVoted(uint256 _qId, address _addr) external view questionExists(_qId) returns (bool voted) {
        return hasVoted[_qId][_addr];
    }

    /// @notice Transfer ownership to a new owner (owner only)
    function transferOwnership(address _newOwner) external onlyOwner {
        require(_newOwner != address(0), "Zero address");
        owner = _newOwner;
    }
}
