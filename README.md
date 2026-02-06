# Gho Origin

## Description

GHO is a decentralized, protocol-agnostic crypto-asset intended to maintain a stable value. GHO is minted and burned by approved entities named Facilitators.

The first facilitator is the Aave V3 Ethereum Pool, which allows users to mint GHO against their collateral assets, based on the interest rate set by the Aave Governance. In addition, there is a FlashMint module as a second facilitator, which facilitates arbitrage and liquidations, providing instant liquidity.

Furthermore, the Aave Governance has the ability to approve entities as Facilitators and manage the total amount of GHO they can generate (also known as bucket's capacity).

## Documentation

See the link to the technical paper

- [Technical Paper](./techpaper/GHO_Technical_Paper.pdf)
- [Developer Documentation](https://docs.gho.xyz/)
- [Gho Stewards](./docs/gho-stewards.md)

## Security

You can find all audit reports under the [audits](./audits/) folder

- [2022-08-12 - OpenZeppelin](./audits/2022-08-12_Openzeppelin-v1.pdf)
- [2022-11-10 - OpenZeppelin](./audits/2022-11-10_Openzeppelin-v2.pdf)
- [2023-03-01 - ABDK](./audits/2023-03-01_ABDK.pdf)
- [2023-02-28 - Certora Formal Verification](./certora/reports/Aave_Gho_Formal_Verification_Report.pdf)
- [2023-07-06 - Sigma Prime](./audits/2023-07-06_SigmaPrime.pdf)
- [2023-06-13 - Sigma Prime (GhoSteward)](./audits/2023-06-13_GhoSteward_SigmaPrime.pdf)
- [2023-09-20 - Emanuele Ricci @Stermi (GHO Stability Module)](./audits/2023-09-20_GSM_Stermi.pdf)
- [2023-10-23 - Sigma Prime (GHO Stability Module)](./audits/2023-10-23_GSM_SigmaPrime.pdf)
- [2023-12-07 - Certora Formal Verification (GHO Stability Module)](./certora/reports/Formal_Verification_Report_of_GHO_Stability_Module.pdf)
- [2024-03-14 - Certora Formal Verification (GhoStewardV2)](./audits/2024-03-14_GhoStewardV2_Certora.pdf)
- [2024-06-11 - Certora Formal Verification (UpgradeableGHO)](./audits/2024-06-11_UpgradeableGHO_Certora.pdf)
- [2024-06-11 - Certora Formal Verification (Modular Gho Stewards)](./audits/2024-09-15_ModularGhoStewards_Certora.pdf)

## Deployed Contracts (Sepolia Testnet)

### AIEN Token (Compute Commodity)

| Contract | Address |
|----------|---------|
| AIEN Token | [`0x956fB81384efEEDaC8a3598444cc9f602855c461`](https://sepolia.etherscan.io/address/0x956fB81384efEEDaC8a3598444cc9f602855c461) |
| UpgradeableGhoToken (proxy) | [`0xd1cB80baA1E8d706e327Df6102A9eE225Fa0E614`](https://sepolia.etherscan.io/address/0xd1cB80baA1E8d706e327Df6102A9eE225Fa0E614) |

### Aave V3 Pool Integration

| Contract | Address |
|----------|---------|
| sepUBC AIEN (aToken proxy) | [`0x10791Ea21D8B789026DB071fe3F278BbE55a3853`](https://sepolia.etherscan.io/address/0x10791Ea21D8B789026DB071fe3F278BbE55a3853) |
| sepUBC Variable Debt AIEN (varDebt proxy) | [`0x6AC70d3F636eAA45b9821e4770dee039e5CCDBf8`](https://sepolia.etherscan.io/address/0x6AC70d3F636eAA45b9821e4770dee039e5CCDBf8) |
| AToken impl (standard) | [`0x7a4c67d348f771261a59a00F0b9883873F97acfE`](https://sepolia.etherscan.io/address/0x7a4c67d348f771261a59a00F0b9883873F97acfE) |
| VariableDebtToken impl (standard) | [`0xC2Fe08be2d3a8296A1a1D8a540f707B07B2b1d99`](https://sepolia.etherscan.io/address/0xC2Fe08be2d3a8296A1a1D8a540f707B07B2b1d99) |
| Interest Rate Strategy | [`0xa9ed00650C6149E2Def7EEb5e67C3EeEeFe79154`](https://sepolia.etherscan.io/address/0xa9ed00650C6149E2Def7EEb5e67C3EeEeFe79154) |

### Reserve Configuration

- LTV: 80%, Liquidation Threshold: 85%, Liquidation Bonus: 105%
- Reserve Factor: 10%, Supply Cap: 10M, Borrow Cap: 5M
- Borrowing: enabled
- Interest Rates: optimal usage 90%, slope1 4%, slope2 75%

### Facilitators

| Contract | Address | Capacity |
|----------|---------|----------|
| DirectSupplier | [`0xbCe23F05D4CB9536ED61A8d07eCBdd12FddCB7CA`](https://sepolia.etherscan.io/address/0xbCe23F05D4CB9536ED61A8d07eCBdd12FddCB7CA) | 100M AIEN (10M minted) |
| GhoFlashMinter | [`0x69ab14D75581F5dC66b0358f5770D0D7b82EedEE`](https://sepolia.etherscan.io/address/0x69ab14D75581F5dC66b0358f5770D0D7b82EedEE) | — |

### Oracle

| Contract | Address |
|----------|---------|
| GhoOracle (deployed) | [`0x56Cf309E5f38d0a29BCa2FFCeC98e7DB90cb5DA2`](https://sepolia.etherscan.io/address/0x56Cf309E5f38d0a29BCa2FFCeC98e7DB90cb5DA2) |
| Chainlink GHO/USD (used) | [`0xB0C712f98daE15264c8E26132BCC91C40aD4d5F9`](https://sepolia.etherscan.io/address/0xB0C712f98daE15264c8E26132BCC91C40aD4d5F9) |

### Sepolia Pool Addresses

| Contract | Address |
|----------|---------|
| Pool | [`0xAf29b85C97B28490E00A090bD1b4B552c69C7559`](https://sepolia.etherscan.io/address/0xAf29b85C97B28490E00A090bD1b4B552c69C7559) |
| PoolAddressesProvider | [`0xc183d9509425B9f1e08320AE1612C2Ee7de7EC4D`](https://sepolia.etherscan.io/address/0xc183d9509425B9f1e08320AE1612C2Ee7de7EC4D) |
| PoolConfigurator | [`0x888C7478060755Bb3E796D2F8534821202285aF1`](https://sepolia.etherscan.io/address/0x888C7478060755Bb3E796D2F8534821202285aF1) |
| ACL Manager | [`0xf5ef7CaF1444a1396e909e07325f3a5Ff99dA69A`](https://sepolia.etherscan.io/address/0xf5ef7CaF1444a1396e909e07325f3a5Ff99dA69A) |
| Aave Oracle | [`0xdA55C5b54655819118EeF2c32b8ff3b022a7Cb8c`](https://sepolia.etherscan.io/address/0xdA55C5b54655819118EeF2c32b8ff3b022a7Cb8c) |
| Treasury/Collector | [`0x1Bd0091405f812977774CB91c4c3682118D3409a`](https://sepolia.etherscan.io/address/0x1Bd0091405f812977774CB91c4c3682118D3409a) |

## Development

### Setup

```sh
forge install
npm install # required for linting
```

### Tests

- To run the full test suite: `make test`
- To re-generate the coverage report: `make coverage`

## Bug bounty

This repository will be subjected to [this bug bounty](https://immunefi.com/bounty/aave/) once the Aave Governance upgrades the smart contracts in the applicable production instances.
