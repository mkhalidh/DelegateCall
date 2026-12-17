// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ContractB - Logic (implementation) contract
/// @notice Holds the code that ContractA runs through delegatecall.
/// @dev When called directly, it updates its OWN storage.
///      When run through ContractA's delegatecall, the same code updates ContractA's storage.
contract ContractB {
    // Storage layout: Slot 0
    uint256 public storedValue;

    // Storage layout: Slot 1
    address public lastCaller;

    // Storage layout: Slot 2
    address public executionContext;

    event ValueUpdated(uint256 newValue, address caller, address contractAddress);

    /// @notice Store a value and record who called and in which contract's context.
    /// @param newValue The value to store.
    /// @return The stored value.
    function updateValue(uint256 newValue) external returns (uint256) {
        storedValue = newValue;
        lastCaller = msg.sender;
        executionContext = address(this);

        emit ValueUpdated(newValue, msg.sender, address(this));

        return storedValue;
    }
}
