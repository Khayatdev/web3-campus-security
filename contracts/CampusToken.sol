// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title CampusToken (CMP) - a simple ERC-20 token. The full supply goes to the deployer.
contract CampusToken is ERC20 {
    constructor() ERC20("Campus Token", "CMP") {
        _mint(msg.sender, 1_000_000 * 10 ** decimals());
    }
}