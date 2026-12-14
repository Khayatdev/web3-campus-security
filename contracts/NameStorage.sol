// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract NameStorage {
    string public firstName;
    string public lastName;

    function setName(string memory _firstName, string memory _lastName) public {
        firstName = _firstName;
        lastName = _lastName;
    }
}