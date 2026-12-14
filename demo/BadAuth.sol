// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// DEMO ONLY: intentionally insecure (uses tx.origin for authorization).
// Copy it into contracts/ to see Slither turn the build RED, then delete it.
contract BadAuth {
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    function setOwner(address newOwner) external {
        require(tx.origin == owner, "not owner"); // insecure
        owner = newOwner;
    }
}
