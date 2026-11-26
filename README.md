# Blockchain Supply Chain

A Solidity smart contract that tracks each product through Created → Paid → Shipped → Received on Ethereum. The buyer pays the seller in ETH through the contract, and each step checks who is allowed to perform it.

Built by Alia Sakr and team.

## Contents
- `code/SupplyChain.sol` – the contract
- `code/tests/SupplyChain_test.sol` – 10 unit tests
- `code/index.html` – web page that calls the contract with ethers.js
- Documentation, presentation and midterm report

## Run it (Remix IDE)
1. Open [remix.ethereum.org](https://remix.ethereum.org) and add `SupplyChain.sol`, with `SupplyChain_test.sol` in a `tests` folder beside it.
2. Compile `SupplyChain.sol`, then run the tests with the Solidity Unit Testing plugin.
3. Deploy to Remix VM and copy the contract address and ABI.
4. Open `code/index.html`, paste the address and ABI, and click Connect to Contract.
