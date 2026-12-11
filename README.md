# Nexora Token (NXR) — ERC-20 Smart Contract

A professional, production-shaped ERC-20 token built with Solidity and Foundry.
The project contains the smart contract, a full test suite, and a deployment
script for a local network and for the Sepolia testnet.

There is no frontend and no backend. This repository holds only the contract
code, the tests and the deployment tooling.

---

## Table of Contents

1. [What is ERC-20?](#what-is-erc-20)
2. [How this token works](#how-this-token-works)
3. [Token details](#token-details)
4. [Transfer, approval and allowance](#transfer-approval-and-allowance)
5. [Minting and burning](#minting-and-burning)
6. [Project structure](#project-structure)
7. [Installation](#installation)
8. [Build and test](#build-and-test)
9. [Deployment](#deployment)
10. [Interacting with the contract](#interacting-with-the-contract)
11. [Security notes](#security-notes)
12. [License](#license)

---

## What is ERC-20?

ERC-20 is a standard interface for tokens on Ethereum. It defines a fixed set of
functions and events, so wallets, exchanges and other contracts know how to work
with any ERC-20 token without custom code.

The standard has six functions:

| Function | Purpose |
| --- | --- |
| `totalSupply()` | How many tokens exist in total. |
| `balanceOf(address)` | How many tokens an address holds. |
| `transfer(address, uint256)` | Send tokens from your own balance. |
| `approve(address, uint256)` | Allow another address to spend your tokens. |
| `allowance(address, address)` | How many tokens one address may spend for another. |
| `transferFrom(address, address, uint256)` | Move tokens using an allowance. |

And two events:

| Event | Emitted when |
| --- | --- |
| `Transfer(from, to, value)` | Tokens move. Minting uses `from = 0x0`. Burning uses `to = 0x0`. |
| `Approval(owner, spender, value)` | An allowance is set. |

---

## How this token works

`MyToken` inherits three OpenZeppelin contracts:

- `ERC20` gives the standard token logic: balances, transfers, approvals.
- `ERC20Burnable` gives `burn` and `burnFrom`.
- `Ownable` gives owner-restricted access control.

The project does not rewrite standard logic. It reuses audited OpenZeppelin code
and adds only what the assignment requires: owner-only minting, a supply check
in the constructor, and a `TokensMinted` event.

---

## Token details

| Property | Value |
| --- | --- |
| Name | `Nexora Token` |
| Symbol | `NXR` |
| Decimals | `18` |
| Initial supply | Set in the constructor, in whole tokens |
| Initial owner | The address passed to the constructor |
| Standard | ERC-20 (OpenZeppelin 5.x) |

### About decimals

The contract has 18 decimals. This means one whole token is stored as
`1 * 10^18` base units. If you deploy with an initial supply of `1000000`, the
contract mints `1000000 * 10^18` base units. The constructor does this
multiplication for you, so you pass whole tokens, not base units.

`mint` and `burn` take base units directly. To mint one whole token, pass
`1000000000000000000` (or `1e18` in Solidity).

---

## Transfer, approval and allowance

A **transfer** moves tokens from the caller to another address.

```solidity
token.transfer(bob, 100e18); // send 100 NXR from the caller to bob
```

An **approval** lets another address spend your tokens. You set an **allowance**.

```solidity
// The owner lets a contract spend 500 NXR.
token.approve(spender, 500e18);

// The spender moves 200 NXR from the owner to bob.
token.transferFrom(owner, bob, 200e18);

// The remaining allowance is now 300 NXR.
token.allowance(owner, spender);
```

This pattern is how decentralized exchanges and staking contracts move tokens
that a user deposited.

---

## Minting and burning

### Minting

Only the owner can create new tokens.

```solidity
token.mint(alice, 1_000e18); // only works if the caller is the owner
```

Any other caller gets `OwnableUnauthorizedAccount` from OpenZeppelin.

### Burning

Anyone can burn their own tokens. Burning removes tokens from the total supply.

```solidity
token.burn(100e18);              // burn 100 of your own NXR
token.burnFrom(owner, 50e18);    // burn 50 NXR of the owner, using your allowance
```

Both functions reduce `totalSupply()` by the burned amount.

---

## Project structure

```
ERC-20 Token/
├── src/
│   └── MyToken.sol              # The ERC-20 contract
├── test/
│   └── MyTokenTest.t.sol        # Foundry test suite
├── script/
│   └── DeployMyToken.s.sol      # Deployment script
├── lib/                         # Dependencies (installed with forge install)
├── foundry.toml                 # Foundry configuration
├── .env.example                 # Environment variable template
├── .gitignore
├── README.md
└── LICENSE
```

---

## Installation

### 1. Install Foundry

Foundry provides `forge` (build and test), `cast` (chain interaction) and
`anvil` (local chain).

**Windows (Git Bash):**

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

**macOS / Linux:**

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

Check the install:

```bash
forge --version
```

### 2. Get the project and dependencies

```bash
git clone <your-repository-url>
cd "ERC-20 Token"
forge install foundry-rs/forge-std
forge install OpenZeppelin/openzeppelin-contracts
```

`forge install` clones the libraries into `lib/` and records them as git
submodules. The remappings in `foundry.toml` already point to the right paths,
so no extra setup is needed.

### 3. Set up your environment file

```bash
cp .env.example .env
```

Then edit `.env` and set your values. The `.env` file is ignored by git.

---

## Build and test

```bash
# Format the code
forge fmt

# Compile
forge build

# Run the full test suite with traces
forge test -vvv

# Run one test contract with more detail
forge test --match-contract MyTokenTest -vvvv

# Run tests with gas reports
forge test --gas-report

# Run fuzz tests more times (CI profile)
FOUNDRY_PROFILE=ci forge test
```

The test suite covers deployment, metadata, decimals, transfers, approvals,
allowances, `transferFrom`, minting permissions, burning, supply updates, custom
errors, zero-address cases and a small fuzz test.

---

## Deployment

The script reads all secrets from environment variables. No key is hardcoded.

### Load the environment

```bash
source .env
```

### Local Anvil network

Start Anvil in one terminal:

```bash
anvil
```

Deploy in another terminal:

```bash
forge script script/DeployMyToken.s.sol \
  --rpc-url local \
  --broadcast
```

Anvil prints ten funded accounts and their private keys. The first key is
already in `.env.example`, so the local deployment works out of the box.

### Ethereum Sepolia testnet

1. Get test ETH from a Sepolia faucet.
2. Put your funded key and RPC URL in `.env`:

```bash
PRIVATE_KEY=0x...
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_KEY
INITIAL_SUPPLY=1000000
```

3. Deploy:

```bash
forge script script/DeployMyToken.s.sol \
  --rpc-url sepolia \
  --broadcast \
  --verify
```

`--verify` publishes the source to Etherscan. It needs `ETHERSCAN_API_KEY`.
Remove `--verify` if you do not want verification.

### Environment variables

| Variable | Required | Description |
| --- | --- | --- |
| `PRIVATE_KEY` | Yes | Deployer private key. Never commit it. |
| `INITIAL_SUPPLY` | No | Whole tokens to mint. Default `1000000`. |
| `INITIAL_OWNER` | No | Owner address. Defaults to the deployer. |
| `SEPOLIA_RPC_URL` | For Sepolia | RPC endpoint for Sepolia. |
| `ETHERSCAN_API_KEY` | For `--verify` | Explorer API key. |

---

## Interacting with the contract

Set the deployed address once:

```bash
export TOKEN=0xYourContractAddress
```

### Read functions

```bash
cast call $TOKEN "name()(string)"
cast call $TOKEN "symbol()(string)"
cast call $TOKEN "decimals()(uint8)"
cast call $TOKEN "totalSupply()(uint256)"
cast call $TOKEN "balanceOf(address)(uint256)" 0xSomeAddress
cast call $TOKEN "owner()(address)"
```

### Write functions

```bash
# Owner mints 1,000 NXR (18 decimals) to an address.
cast send $TOKEN "mint(address,uint256)" 0xRecipient 1000000000000000000000 \
  --rpc-url local --private-key $PRIVATE_KEY

# Transfer 10 NXR.
cast send $TOKEN "transfer(address,uint256)" 0xRecipient 10000000000000000000 \
  --rpc-url local --private-key $PRIVATE_KEY

# Approve 50 NXR to a spender.
cast send $TOKEN "approve(address,uint256)" 0xSpender 50000000000000000000 \
  --rpc-url local --private-key $PRIVATE_KEY

# Burn 5 NXR of your own balance.
cast send $TOKEN "burn(uint256)" 5000000000000000000 \
  --rpc-url local --private-key $PRIVATE_KEY
```

### In a Solidity contract

```solidity
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Vault {
    IERC20 public immutable token;

    constructor(IERC20 token_) {
        token = token_;
    }

    function deposit(uint256 amount) external {
        // The user must call approve(vault, amount) first.
        require(token.transferFrom(msg.sender, address(this), amount), "transfer failed");
    }
}
```

---

## Security notes

- **Owner-only minting.** `mint` uses OpenZeppelin's `onlyOwner` modifier.
  Unauthorized callers revert with `OwnableUnauthorizedAccount`.
- **Safe arithmetic.** Solidity 0.8+ reverts on overflows and underflows, so the
  total supply cannot wrap around. No `SafeMath` is needed.
- **Checks-effects-interactions.** State is updated before any external call.
  The contract makes no external calls at all, so reentrancy risk is minimal.
- **Allowance spending.** `transferFrom` and `burnFrom` decrease the allowance
  before transferring or burning.
- **Input checks.** The constructor reverts on a zero initial supply. Transfers
  to `0x0` revert. The owner cannot be `0x0`.
- **Custom errors.** `MyToken__InvalidInitialSupply` saves gas and reads clearly.
  OpenZeppelin's errors are used for standard cases.
- **No secrets in code.** Keys and RPC URLs come from environment variables only.

Before you use this token with real value, get an independent security review.
This repository is an assignment reference, not an audited product.

---

## License

MIT. See [LICENSE](LICENSE).
