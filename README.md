## Portfolio

Link to my SpeedRunEthereum portfolio:
[https://speedrunethereum.com/builders/0x88b923C3314160e70fD291fDBB5Eb2BFAB65F974](https://speedrunethereum.com/builders/0x88b923C3314160e70fD291fDBB5Eb2BFAB65F974)

This repository contains solutions to **six SpeedRunEthereum challenges**, including:

* **Challenge 1:** Decentralized Staking App (`StakingApp`)
* **Challenge 2:** Token Vendor (`TokenVendor`)
* **Challenge 3:** Dice Game (`DiceGame`)
* **Challenge 4:** Build a DEX (`DecentralizedExchange`)
* **Challenge 5:** Over-Collateralized Lending (`Over-CollateralizedLending`)
* **Challenge 6:** StableCoins (`StableCoins`)

---

## Environment

Before getting started, make sure the following tools are installed:

* **Node.js (>= v20.18.3):** [https://nodejs.org/en/download/](https://nodejs.org/en/download/)
* **Yarn (v1 or v2+):** [https://classic.yarnpkg.com/en/docs/install/#windows-stable](https://classic.yarnpkg.com/en/docs/install/#windows-stable)
* **Git:** [https://git-scm.com/install/](https://git-scm.com/install/)

---

## Running the Application

Open a terminal in the **root directory of the selected challenge**.

1. Start the local blockchain network:

   ```bash
   yarn chain
   ```

2. In a second terminal window, deploy the smart contracts locally:

   ```bash
   yarn deploy
   ```

3. In a third terminal window, start the frontend:

   ```bash
   yarn start
   ```

Open [http://localhost:3000](http://localhost:3000) to view the application.

Re-run `yarn deploy` whenever you deploy updated contracts to the frontend.
If no contract changes were made, you can run:

```bash
yarn deploy --reset
```

to perform a clean deployment.

---

## Challenge 1: Decentralized Staking App

The goal is to deploy a decentralized application that allows users to send Ether to a contract and stake it when specific conditions are met.

In this challenge, you will edit the `Staker.sol` smart contract located in:

```
packages/hardhat/contracts
```

Challenge link:
[https://speedrunethereum.com/challenge/decentralized-staking](https://speedrunethereum.com/challenge/decentralized-staking)

---

## Challenge 2: Token Vendor

This challenge involves deploying an application that allows users to purchase an ERC20 token, transfer it, and sell it back to a vendor contract.

You will implement:

* `YourToken.sol`, an ERC20 token inheriting from OpenZeppelin
* `Vendor.sol`, a contract responsible for selling the token

Challenge link:
[https://speedrunethereum.com/challenge/token-vendor](https://speedrunethereum.com/challenge/token-vendor)

---

## Challenge 3: Dice Game

The Dice Game contract allows users to roll a dice to win a prize. If the roll result is 0 through 5, the user wins the current prize amount. The initial prize is 10% of the contract balance, which starts at 0.05 ETH.

The objective is to attack the Dice Game contract by creating a new contract that predicts the randomness in advance and only rolls when a win is guaranteed.

In this challenge, you will modify the `RiggedRoll.sol` contract.

Challenge link:
[https://speedrunethereum.com/challenge/dice-game](https://speedrunethereum.com/challenge/dice-game)

---

## Challenge 4: Build a DEX

The goal is to deploy a decentralized exchange that enables users to trade ERC20 BALLOONS ($BAL) with ETH. Users can connect their wallets, view balances, and buy or sell tokens using a price formula.

You will edit the `DEX.sol` contract located in:

```
packages/hardhat/contracts
```

Challenge link:
[https://speedrunethereum.com/challenge/dex](https://speedrunethereum.com/challenge/dex)

---

## Challenge 5: Over-Collateralized Lending

This challenge focuses on deploying a lending protocol that allows users to borrow CORN while ensuring all loans are fully backed by ETH collateral.

You will edit the `Lending.sol` contract in:

```
packages/hardhat/contracts
```

To complete the side quests, you must also create two additional contracts:

* `FlashLoanLiquidator.sol`
* `Leverage.sol`

Challenge link:
[https://speedrunethereum.com/challenge/over-collateralized-lending](https://speedrunethereum.com/challenge/over-collateralized-lending)

#### Checkpoint 6: Final Touches and Simulation

Run the simulation:

```bash
yarn simulate
```

This command launches several automated bot accounts that interact with the lending platform. You can observe their behavior through the frontend and interact while the simulation is running.

The simulation logic can be found in:

```
packages/hardhat/scripts/marketSimulator.ts
```

Optional side quests can be explored using the Debug tab, even though the frontend does not provide dedicated UI components for them.

---

## Challenge 6: StableCoins

The goal is to deploy a decentralized stablecoin system (MyUSD) backed by ETH collateral. The system supports depositing collateral, minting and burning tokens, managing positions, and participating in liquidations.

You will edit the `MyUSDEngine.sol` contract in:

```
packages/hardhat/contracts
```

Challenge link:
[https://speedrunethereum.com/challenge/stablecoins](https://speedrunethereum.com/challenge/stablecoins)

#### Checkpoint 8: Market Simulation

The `yarn simulate` script runs automated bots that represent different market participants.

Initially, the focus is on borrowing behavior. Bots receive a slow but unlimited supply of funds, deposit ETH as collateral, mint MyUSD, and swap it for ETH on the DEX. This behavior pushes the MyUSD price downward as participants sell it for ETH.

#### Running the Simulation

1. Ensure the local network is running:

   ```bash
   yarn chain
   ```
2. Deploy contracts with a clean state or reset the borrow rate:

   ```bash
   yarn deploy --reset
   ```
3. Start the simulation:

   ```bash
   yarn simulate
   ```

#### Checkpoint 10: Simulation and Finding Equilibrium

##### `yarn simulate`

* Spawns multiple simulated users.
* Borrowers mint MyUSD if the borrow rate is attractive, potentially selling it for ETH.
* Savers stake MyUSD if the savings rate is appealing.
* Observe activity such as deposits, minting, staking, and DEX swaps.
* Experiment by manually adjusting borrow and savings rates using the frontend controls powered by `RateController.sol`.

##### `yarn interest-rate-controller`

* Automatically adjusts borrow and savings rates to stabilize MyUSD around $1.
* Behavior:

  * If MyUSD < $1: Increase savings rate or borrow rate.
  * If MyUSD > $1: Decrease savings rate or borrow rate.
* Starts in TEMPERED mode, then transitions to GROWTH mode after stabilization.
* Rate changes and historical price movements can be viewed using the Show Rates option on the price graph.
* The system should converge toward an equilibrium near the peg.

---

## Automated Testing

Run the full test suite:

```bash
yarn test
```

---

## Deploying to a Public Testnet

### Deploy Smart Contracts

1. Set `defaultNetwork` in:

   ```
   packages/hardhat/hardhat.config.ts
   ```
2. Generate a deployer account:

   ```bash
   yarn generate
   ```
3. Check account balances:

   ```bash
   yarn account
   ```
4. Fund the deployer address with ETH from a wallet or faucet (e.g. Google Cloud Faucet - Link: https://cloud.google.com/application/web3/faucet/ethereum/sepolia)

5. Deploy contracts:

   ```bash
   yarn deploy
   ```

You may also deploy directly to a specific network:

```bash
yarn deploy --network sepolia
yarn deploy --network optimismSepolia
```

---

### Deploy the Frontend

1. Update the target network in:

   ```
   packages/nextjs/scaffold.config.ts
   ```
2. Verify the frontend locally at:

   ```
   http://localhost:3000
   ```
3. Deploy the frontend:

   ```bash
   yarn vercel
   ```

Log in to Vercel if required:

```bash
yarn vercel:login
```

For production redeployment:

```bash
yarn vercel --prod
```

---

## Production Configuration

Scaffold-ETH 2 provides default API keys for development and SpeedRunEthereum challenges. For production use, it is recommended to configure your own keys.

* **Alchemy API Key**

  * Set `ALCHEMY_API_KEY` in:

    ```
    packages/hardhat/.env
    packages/nextjs/.env.local
    ```
You can create API keys from the https://dashboard.alchemy.com/.

* **Etherscan API Key**

  * Set `ETHERSCAN_API_KEY` in:

    ```
    packages/hardhat/.env
    ```
You can get your key from https://etherscan.io/apidashboard.

For live deployments, store environment variables in Vercel system settings and use `.env.local` for local testing.

---

## Contract Verification

Verify deployed contracts by running:

```bash
yarn verify --network your_network
```

This completes the setup and deployment workflow.
