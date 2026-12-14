// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

/// @title StudentRegistry
/// @notice Stores student first/last names on-chain. Anyone can register;
///         only the owner (the teacher) can remove an entry.
contract StudentRegistry is Ownable {
    struct Student {
        uint256 id;
        string firstName;
        string lastName;
        address registeredBy;
        uint256 timestamp;
    }

    uint256 public constant MAX_NAME_BYTES = 40;

    Student[] private students;                 // id = index + 1
    mapping(uint256 => bool) private removed;
    mapping(bytes32 => bool) private taken;     // blocks duplicate names
    uint256 public activeCount;

    event StudentRegistered(
        uint256 indexed id,
        string firstName,
        string lastName,
        address indexed registeredBy,
        uint256 timestamp
    );
    event StudentRemoved(uint256 indexed id);

    error EmptyName();
    error NameTooLong();
    error AlreadyRegistered();
    error UnknownStudent();

    constructor() Ownable(msg.sender) {}

    function registerStudent(string calldata firstName, string calldata lastName) external {
        uint256 a = bytes(firstName).length;
        uint256 b = bytes(lastName).length;
        if (a == 0 || b == 0) revert EmptyName();
        if (a > MAX_NAME_BYTES || b > MAX_NAME_BYTES) revert NameTooLong();

        bytes32 key = keccak256(abi.encode(firstName, lastName));
        if (taken[key]) revert AlreadyRegistered();
        taken[key] = true;

        uint256 id = students.length + 1;
        students.push(Student(id, firstName, lastName, msg.sender, block.timestamp));
        activeCount++;

        emit StudentRegistered(id, firstName, lastName, msg.sender, block.timestamp);
    }

    function removeStudent(uint256 id) external onlyOwner {
        if (id == 0 || id > students.length || removed[id]) revert UnknownStudent();
        removed[id] = true;
        activeCount--;
        Student storage s = students[id - 1];
        taken[keccak256(abi.encode(s.firstName, s.lastName))] = false;
        emit StudentRemoved(id);
    }

    function getStudent(uint256 id) external view returns (Student memory) {
        if (id == 0 || id > students.length || removed[id]) revert UnknownStudent();
        return students[id - 1];
    }

    function getAllStudents() external view returns (Student[] memory) {
        Student[] memory out = new Student[](activeCount);
        uint256 j;
        for (uint256 i = 0; i < students.length; i++) {
            if (!removed[i + 1]) out[j++] = students[i];
        }
        return out;
    }

    function getTotal() external view returns (uint256) {
        return activeCount;
    }
}
