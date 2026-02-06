# GHO Deployment Scripts for Sepolia

This directory contains scripts to deploy GHO token and configure it in an Aave V3 pool on Sepolia.

## Prerequisites

1. Create a `.env` file in the project root (copy from `.env.example`):
   ```bash
   cp .env.example .env
   ```

2. Fill in your `.env` file:
   ```
   PRIVATE_KEY=your_private_key_here
   SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_PROJECT_ID
   ETHERSCAN_API_KEY=your_etherscan_api_key  # Optional, for verification
   ```

3. Ensure your wallet has:
   - Sepolia ETH for gas fees
   - Pool Admin role on the Aave V3 pool (or be the pool owner)
   - Asset Listing Admin role (for setAssetSources on oracle)

## Sepolia Aave V3 Addresses (Pre-configured)

| Contract | Address |
|----------|---------|
| Pool Addresses Provider | 0xc183d9509425B9f1e08320AE1612C2Ee7de7EC4D |
| Lending Pool | 0xAf29b85C97B28490E00A090bD1b4B552c69C7559 |
| WETH Gateway | 0x730Bf3DA68B0Fd3b580Db20823b0bbE5CC58891D |
| Wallet Balance Provider | 0x8202E2Ca522c5C28684E6cE23019C48Bc839fa4D |
| UI Pool Data Provider | 0xA5728cB73986B769c8141C19D4bD3A9BF6C31A12 |
| UI Incentive Data Provider | 0x0932948A40a71f9217aD514f846CFfEa8900bF5B |
| Collector (Treasury) | 0xBF47C98efB6a1F2eb52454b4D0404D486Db841D4 |
| Faucet | 0x7CC720646eeaEA8a90cfEBeB311e2352266C94F1 |
| Pool Configurator | 0x888C7478060755Bb3E796D2F8534821202285aF1 |
| ACL Manager | 0xf5ef7CaF1444a1396e909e07325f3a5Ff99dA69A |
| Protocol Data Provider | 0xa6F3b1CEef9BB90bB366859935d1db03449aFB82 |
| Aave Oracle | 0xdA55C5b54655819118EeF2c32b8ff3b022a7Cb8c |

## Scripts

### DeployAndListGho.s.sol (Recommended)

Full deployment script that:
1. Deploys GHO Token
2. Deploys GHO-specific contracts (Oracle, AToken impl, VariableDebtToken impl, etc.)
3. Deploys GHO Flash Minter
4. Configures GHO price feed in Aave Oracle
5. Initializes GHO reserve in the pool
6. Enables GHO borrowing
7. Sets reserve factor (10%)
8. Adds GhoAToken as a facilitator (100M bucket capacity)
9. Adds FlashMinter as a facilitator (10M bucket capacity)

### DeployGhoSepolia.s.sol

Deploys only the GHO contracts without configuring the pool. Use this if you need to configure the pool separately.

### ListGhoInPool.s.sol

Configures an already-deployed GHO token in the pool. Use this if you've already deployed GHO with `DeployGhoSepolia.s.sol`.

## Deployment Commands

### Dry Run (Simulation)

```bash
source .env
forge script scripts/DeployAndListGho.s.sol:DeployAndListGho \
  --rpc-url $SEPOLIA_RPC_URL \
  -vvv
```

### Actual Deployment (Broadcast)

```bash
source .env
forge script scripts/DeployAndListGho.s.sol:DeployAndListGho \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  -vvv
```

### With Etherscan Verification

```bash
source .env
forge script scripts/DeployAndListGho.s.sol:DeployAndListGho \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvv
```

## Deployed Contracts

After running the deployment, the following contracts will be deployed:

| Contract | Description |
|----------|-------------|
| GhoToken | The GHO stablecoin token |
| UpgradeableGhoToken | Upgradeable version of GHO |
| GhoOracle | Returns fixed $1 price for GHO |
| GhoAToken (impl) | Implementation for GHO's aToken |
| GhoVariableDebtToken (impl) | Implementation for GHO's variable debt token |
| GhoDiscountRateStrategy | Discount rate strategy for GHO |
| UiGhoDataProvider | UI helper for GHO data |
| GhoFlashMinter | Flash loan facilitator for GHO |

## Post-Deployment

After successful deployment:

1. Save the deployed contract addresses
2. Verify contracts on Etherscan if not done automatically
3. Test borrowing GHO from the pool
4. Consider adding additional facilitators as needed

## Troubleshooting

### "Caller is not pool admin"
Your deployer address needs the POOL_ADMIN_ROLE on the ACLManager. Contact the pool owner to grant this role.

### "Caller is not asset listing admin"
Your deployer address needs the ASSET_LISTING_ADMIN_ROLE on the ACLManager to set oracle price feeds.

### RPC Errors
Use a reliable RPC provider like Alchemy or Infura. Public RPCs often have rate limits and reliability issues.
