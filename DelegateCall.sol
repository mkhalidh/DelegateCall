// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Contract B: Contains the logic
contract ContractB {
    // Storage layout: Slot 0
    uint256 public storedValue;

    // Storage layout: Slot 1
    address public lastCaller;

    // Storage layout: Slot 2
    address public executionContext;

    event ValueUpdated(
        uint256 newValue,
        address caller,
        address contractAddress
    );

    function updateValue(uint256 newValue) external returns (uint256) {
        storedValue = newValue;
        lastCaller = msg.sender;
        executionContext = address(this);

        emit ValueUpdated(newValue, msg.sender, address(this));

        return storedValue;
    }
}

// Contract A: Executes Contract B's logic
contract ContractA {
    // These variables MUST match Contract B's order and types.
    // Storage layout: Slot 0
    uint256 public storedValue;

    // Storage layout: Slot 1
    address public lastCaller;

    // Storage layout: Slot 2
    address public executionContext;

    // Storage layout: Slot 3
    address public implementation;

    event DelegateCallResult(
        bool success,
        bytes returnData
    );

    constructor(address contractBAddress) {
        require(
            contractBAddress.code.length > 0,
            "Invalid implementation address"
        );

        implementation = contractBAddress;
    }

    function delegateCallUpdate(
        uint256 newValue
    ) external returns (bool success, bytes memory returnData) {

        (success, returnData) = implementation.delegatecall(
            abi.encodeWithSignature(
                "updateValue(uint256)",
                newValue
            )
        );

        emit DelegateCallResult(success, returnData);
    }
}