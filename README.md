# Delegate Call — delegatecall()

## 1. Introduction

In Solidity, `delegatecall()` is a low-level function that allows one smart contract to execute the code of another smart contract while using the calling contract's storage.

Unlike a normal `call()`, `delegatecall()` does not use the target contract's storage.

It uses the storage of the contract that initiated the delegatecall.

It also preserves the original `msg.sender`.

In this project, Contract A executes the logic of Contract B using `delegatecall()`.

We will compare both contracts' stored values and identify which address the delegated code sees as `msg.sender`.

## 2. Project Objective

The objective of this assignment is to understand how `delegatecall()` works between two smart contracts.

We will:

1. Create Contract A and Contract B.
2. Maintain matching storage layouts in both contracts.
3. Deploy Contract B first.
4. Deploy Contract A with Contract B's address.
5. Execute Contract B's function through Contract A using `delegatecall()`.
6. Check the success flag and returned data.
7. Compare both contracts' stored values.
8. Identify the address seen as `msg.sender`.

## 3. Technologies Used

- Solidity
- Remix IDE
- Ethereum Smart Contracts
- Low-Level Delegatecall (`delegatecall()`)

## 3.1 Project Structure

Each contract is in its own file:

| File | Contract | Role |
|---|---|---|
| [`ContractB.sol`](ContractB.sol) | `ContractB` | Logic (implementation) contract with `updateValue()` |
| [`ContractA.sol`](ContractA.sol) | `ContractA` | Caller contract that runs ContractB's code with `delegatecall()` |

`ContractA.sol` does **not** import `ContractB.sol`. ContractA only needs ContractB's **deployed address** (passed to its constructor) and the function signature `"updateValue(uint256)"`. The two contracts are compiled and deployed independently, just like a real proxy and its implementation.

## 4. Smart Contract Explanation

### 4.1 Contract B

Contract B contains the logic that will be executed.

It has three storage variables:

- `storedValue`
- `lastCaller`
- `executionContext`

It also contains the `updateValue()` function.

### 4.2 updateValue()

This function receives a new value and updates the storage variables.

It stores:

- The new value in `storedValue`.
- The caller's address in `lastCaller`.
- The current contract context in `executionContext`.

It also returns the updated value.

### 4.3 Contract A

Contract A executes Contract B's code.

It contains the same first three storage variables in exactly the same order and types as Contract B.

It also stores Contract B's address in the `implementation` variable.

### 4.4 delegateCallUpdate()

This function uses `delegatecall()` to execute Contract B's `updateValue()` function.

It sends the encoded function data and receives two results:

- `success`: Indicates whether the delegatecall succeeded.
- `returnData`: Contains the returned data.

### 4.5 abi.encodeWithSignature()

This function encodes the function signature and argument.

In our project:

`abi.encodeWithSignature("updateValue(uint256)", newValue)`

It creates the encoded data needed to execute Contract B's function.

### 4.6 Storage Layout

Storage layout is very important when using `delegatecall()`.

Both contracts must have matching storage variables in the same order and with the same types.

| Storage Slot | Contract A | Contract B |
|---|---|---|
| Slot 0 | storedValue | storedValue |
| Slot 1 | lastCaller | lastCaller |
| Slot 2 | executionContext | executionContext |
| Slot 3 | implementation | Not used |

Contract B's code uses Contract A's first three storage slots when executed through `delegatecall()`.

## 5. Deployment in Remix IDE

1. Open Remix IDE.
2. Create two files: `ContractB.sol` and `ContractA.sol`.
3. Paste the code from this repo into each file.
4. Open Solidity Compiler and select compiler version `0.8.20` or a compatible version.
5. Open `ContractB.sol` and click **Compile ContractB.sol**.
6. Open `ContractA.sol` and click **Compile ContractA.sol**.
7. Open Deploy & Run Transactions.
8. Select `Remix VM`.
9. Select `ContractB - ContractB.sol` in the contract dropdown and click **Deploy** (Contract B first).
10. Copy Contract B's deployed address.
11. Select `ContractA - ContractA.sol` in the contract dropdown.
12. Paste Contract B's address into the constructor field.
13. Click Deploy.

Both contracts are now deployed.

Contract A stores Contract B's address in its `implementation` variable.

## 6. Testing the Delegatecall

### Test 1: Check Initial Storage

Expand both contracts and check:

- `storedValue()`
- `lastCaller()`
- `executionContext()`

**Expected Result:**

Both contracts initially have:

- `storedValue = 0`
- `lastCaller = address(0)`
- `executionContext = address(0)`

### Test 2: Directly Call Contract B

Expand Contract B.

Call:

`updateValue(100)`

**Expected Result in Contract B:**

| Variable | Expected Value |
|---|---|
| storedValue | 100 |
| lastCaller | MetaMask wallet address |
| executionContext | Contract B address |

Contract B's own storage is updated because its function was called directly.

Contract A's storage remains unchanged.

### Test 3: Execute Contract B's Code Through Contract A

Expand Contract A.

Call:

`delegateCallUpdate(500)`

**Expected Result:**

- The delegatecall succeeds.
- The success flag is `true`.
- The returned data represents `500`.

Now check Contract A's storage.

| Variable | Expected Value |
|---|---|
| storedValue | 500 |
| lastCaller | MetaMask wallet address |
| executionContext | Contract A address |

The delegated code executed, but Contract A's storage was updated.

### Test 4: Compare Both Contracts' Storage

After the previous tests, check both contracts.

| Variable | Contract A | Contract B |
|---|---|---|
| storedValue | 500 | 100 |
| lastCaller | MetaMask wallet address | Original direct caller |
| executionContext | Contract A address | Contract B address |

This confirms that `delegatecall()` uses the storage of the calling contract.

## 7. Understanding msg.sender and address(this)

This is the most important concept of the assignment.

When a MetaMask wallet calls Contract A, and Contract A uses `delegatecall()` to execute Contract B's code:

**Inside Contract B's delegated code:**

`msg.sender` = Original MetaMask wallet address.

`address(this)` = Contract A address.

This happens because `delegatecall()` preserves the original caller while using the calling contract's execution context.

## 8. Expected Results Summary

| Test | Expected Result |
|---|---|
| Deploy Contract B | Success |
| Deploy Contract A | Success |
| Directly update Contract B with 100 | B stores 100 |
| Delegatecall Contract B with 500 | Success = true |
| Contract A storedValue | 500 |
| Contract B storedValue | 100 |
| Delegated `msg.sender` | Original MetaMask wallet |
| Delegated `address(this)` | Contract A address |

## 9. Important Concepts

| Concept | Explanation |
|---|---|
| Delegatecall | Executes another contract's code using the caller's storage. |
| Implementation Contract | Contract containing the code being executed. |
| Storage Layout | Order and types of state variables in a contract. |
| msg.sender | Original external caller's address during delegatecall. |
| address(this) | Address of the contract whose execution context is being used. |
| Success Flag | Indicates whether the delegatecall succeeded. |
| Return Data | Raw data returned by the executed function. |

## 10. Conclusion

In this assignment, we successfully demonstrated `delegatecall()` using two Solidity contracts.

Contract A executed Contract B's code while using its own storage.

We compared both contracts' stored values and confirmed that Contract A's storage was updated while Contract B's storage remained unchanged during the delegated execution.

We also verified that `msg.sender` remained the original MetaMask wallet address, while `address(this)` referred to Contract A.

**Assignment Result:** Successfully demonstrated delegatecall, matching storage layouts, storage-context behavior, success checking, return-data inspection, and `msg.sender` preservation.

**Note:** This is an educational demonstration. Incorrect storage layouts in real contracts can overwrite important state variables. Production delegatecall systems require careful storage design and security review.