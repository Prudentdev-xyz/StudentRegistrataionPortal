# StudentRegistrationPortal

A simple Solidity smart contract for registering, updating, and managing student records on-chain. Built with Hardhat 3, viem, and Hardhat Ignition.

## Features

- Students self-register with name, course, and age
- Students can update their own info
- Admin (deployer) can remove a student
- Lookup by wallet address or student ID
- Custom errors for gas-efficient reverts

## Stack

- Solidity `0.8.28`
- Hardhat 3 (`@nomicfoundation/hardhat-toolbox-viem`)
- viem for contract interaction
- Hardhat Ignition for deployment
- Tests: Solidity (`.t.sol`, Foundry-style) + TypeScript (`node:test`)

## Project structure

```
contracts/
  StudentRegistrationPortal.sol
  StudentRegistrationPortal.t.sol
test/
  StudentRegistrationPortal.ts
ignition/
  modules/
    StudentRegistrationPortal.ts
```

## Setup

```bash
npm install
```

Create a `.env` file in the project root:

```
SEPOLIA_RPC_URL=your_rpc_url
PRIVATE_KEY=0xyour_private_key
ETHERSCAN_API_KEY=your_etherscan_api_key
```

> `.env` is gitignored. Never commit it, and never reuse a key that's been exposed anywhere.

## Build

```bash
npx hardhat compile
```

## Test

```bash
npx hardhat test
```

Run only one suite:

```bash
npx hardhat test solidity   # .t.sol tests
npx hardhat test nodejs     # .ts tests
```

## Deploy & verify (Sepolia)

```bash
npx hardhat ignition deploy ignition/modules/StudentRegistrationPortal.ts --network sepolia --verify
```

This deploys the contract via Ignition and automatically verifies the source on Etherscan.

## Contract overview

| Function | Access | Description |
|---|---|---|
| `registerStudent(name, course, age)` | Anyone (once) | Registers the caller as a student |
| `updateStudent(name, course, age)` | Registered students | Updates caller's own record |
| `removeStudent(address)` | Admin only | Removes a student's record |
| `getStudent(address)` | Public view | Returns a student's full record |
| `getStudentById(id)` | Public view | Returns the address tied to a student ID |
| `isStudentRegistered(address)` | Public view | Checks registration status |

## License

MIT