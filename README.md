# Lab02: Conquer the challenges of Speedrun Ethereum 

## Overview

| ID    | Folder Name                               | Core Objective                                      | Key Technical Concepts                                            |
| :---- | :---------------------------------------- | :-------------------------------------------------- | :---------------------------------------------------------------- |
| **0** | **challenge-tokenization**                | Basics of creating and managing custom tokens.      | ERC20 standard, Minting, Scaffold-ETH 2 basics.                   |
| **1** | **challenge-decentralized-staking**       | Build a staking dApp to earn interest over time.    | `block.timestamp`, Reward logic, State management.                |
| **2** | **challenge-token-vendor**                | Create a vending machine for buying/selling tokens. | `approve()`, `transferFrom()`, Contract-to-Contract interaction.  |
| **3** | **challenge-dice-game**                   | Understand the risks of on-chain randomness.        | Weak randomness, `blockhash` manipulation, Security audits.       |
| **4** | **challenge-dex**                         | Build a decentralized exchange (AMM).               | **Constant Product Formula ($x \cdot y = k$)**, Liquidity, Swaps. |
| **5** | **challenge-over-collateralized-lending** | Collateralized borrowing and liquidation system.    | **Collateral Ratio**, **Flash Loans**, **Liquidations**.          |
| **6** | **challenge-stablecoins**                 | Develop a stablecoin pegged to a specific value.    | Pegging mechanisms, Decentralized debt positions, Burn/Mint.      |

## Getting Started

1. **Clone the Repository**: 
    ```bash
    git clone https://github.com/ThanhDuy190304/Conquer-the-challenges-of-Speedrun-Ethereum.git
    cd Conquer-the-challenges-of-Speedrun-Ethereum
    ```
2. Setup & Execution Flow

    Follow these steps to run any challenge. Note that you only need to install dependencies once at the **root directory**.

- Install Dependencies
    ```bash
    yarn install
- Start Local Blockchain
    This spins up a local Hardhat network. Keep this terminal open.

    ```bash
    yarn chain
- Deploy Smart Contracts
    In a new terminal, deploy your contracts to the local network.
    ```bash
    yarn deploy
- Launch Frontend
    In another terminal, start the Next.js frontend.
    ```bash
    yarn start

* Note: if you want deploy to Sepolia testnet, please update the `scaffold.config.ts` file as below:
    ```typescript
    const scaffoldConfig = {
      // The networks on which your DApp is live
      targetNetworks: [chains.sepolia],
      ...
    }
    ```

## Some problems
#### 1. API Key Configuration (Rate Limiting)
- **Problem:** Using default API keys often leads to `Rate Limit Exceeded` errors during deployment, causing transactions to hang or fail. I encountered this issue while deploying contracts to the Sepolia testnet at 3:30 AM.
- **Solution:** 
  1. Create your own keys from [Alchemy](https://dashboard.alchemy.com/) and [Etherscan](https://etherscan.io/myapikey).
  2. For **Hardhat**: Update `ALCHEMY_API_KEY` and `ETHERSCAN_API_KEY` in `packages/hardhat/.env`.
  3. For **NextJS**: Update `NEXT_PUBLIC_ALCHEMY_API_KEY` in `packages/nextjs/.env.local`. 
     *(Note: The `NEXT_PUBLIC_` prefix is required for the client-side to access the key).*
  4. For **Production (Vercel)**: Add these keys in Vercel Project Settings as Environment Variables.

#### 2. Initial Liquidity Funding (Challenge 4 - DEX)
- **Problem:** The original script initializes the DEX with `5 ETH`, which is an impossible amount for most testnet wallets (like Sepolia). This causes the `dex.init` transaction to fail due to `Insufficient Funds`.
- **Solution:** Manually adjust the liquidity amount in the deployment script to a smaller value (e.g., `0.001 ETH`) to match your testnet balance.
- **Code Change:**
  ```typescript
  await dex.init(hre.ethers.parseEther("0.001"), {
    value: hre.ethers.parseEther("0.001"),
    gasLimit: 200000,
  });
  ```
#### 3. Pending Deployment & Gas Management
- **Problem:** Transactions often get stuck in a "Pending" state on Sepolia due to low gas fees or network congestion. This prevents subsequent contracts from being deployed.
- **Solution:** 1. If the Terminal displays options like `increase gas`, `skip`, or `continue waiting`, choose **increase gas** and provide a higher value (e.g., 5-10 Gwei).
  2. Monitor your wallet address on [Sepolia Etherscan](https://sepolia.etherscan.io/) to check the status and Nonce of pending transactions.
- **Optimization:** To prevent this, manually set higher gas limits in your deploy script (`packages/hardhat/deploy/00_deploy_your_contract.ts`):
  ```typescript
  await deploy("YourContract", {
    from: deployer,
    log: true,
    maxFeePerGas: hre.ethers.parseUnits("3.5", "gwei"),
    maxPriorityFeePerGas: hre.ethers.parseUnits("2.0", "gwei"),
  });
  ```