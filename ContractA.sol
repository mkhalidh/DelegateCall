// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ContractA - Caller (proxy-style) contract
/// @notice Runs ContractB's updateValue() code with delegatecall, using ContractA's own storage.
/// @dev The first three state variables MUST match ContractB's order and types,
///      because ContractB's code writes to slots 0, 1 and 2.
contract ContractA {
    // Storage layout: Slot 0
    uint256 public storedValue;

    // Storage layout: Slot 1
    address public lastCaller;

    // Storage layout: Slot 2
    address public executionContext;

    // Storage layout: Slot 3
    address public implementation;

    event DelegateCallResult(bool success, bytes returnData);

    /// @param contractBAddress Address of the deployed ContractB.
    constructor(address contractBAddress) {
        require(contractBAddress.code.length > 0, "Invalid implementation address");
        implementation = contractBAddress;
    }

    /// @notice Execute ContractB.updateValue(newValue) in ContractA's context.
    /// @param newValue The value to store (in ContractA's storage).
    /// @return success    True if the delegatecall did not revert.
    /// @return returnData Raw ABI-encoded return value from updateValue().
    function delegateCallUpdate(uint256 newValue) external returns (bool success, bytes memory returnData) {
        (success, returnData) = implementation.delegatecall(
            abi.encodeWithSignature("updateValue(uint256)", newValue)
        );

        emit DelegateCallResult(success, returnData);
    }
}
