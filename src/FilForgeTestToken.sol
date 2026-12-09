// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";

/// @title Fil Forge Test Token (FFTT)
/// @notice A valueless 6-decimal test token for Filecoin Calibration.
/// Anyone can mint up to MAX_MINT_PER_CALL tokens per call.
/// @dev The open mint is intentional. The per-call cap prevents a single call
/// from pushing totalSupply close to type(uint256).max, which would make every
/// later mint revert on overflow.
contract FilForgeTestToken is ERC20, ERC20Permit {
    uint256 public constant MAX_MINT_PER_CALL = 10_000 * 10 ** 6;

    error MintAmountExceedsCap(uint256 requested, uint256 cap);

    constructor() ERC20("Fil Forge Test Token", "FFTT") ERC20Permit("Fil Forge Test Token") {}

    function decimals() public pure override returns (uint8) {
        return 6;
    }

    function mint(address to, uint256 amount) external {
        if (amount > MAX_MINT_PER_CALL) revert MintAmountExceedsCap(amount, MAX_MINT_PER_CALL);
        _mint(to, amount);
    }
}
