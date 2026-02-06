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
| AIEN Token | [`0x9f88a8ad79532ae619e4b70c520f534e78a5ba18`](https://sepolia.etherscan.io/address/0x9f88a8ad79532ae619e4b70c520f534e78a5ba18) |
| UpgradeableGhoToken (proxy) | [`0x2b119c4a2a7612fbb8a1ca9936b15dd2480178f4`](https://sepolia.etherscan.io/address/0x2b119c4a2a7612fbb8a1ca9936b15dd2480178f4) |

### Aave V3 Pool Integration

| Contract | Address |
|----------|---------|
| sepUBC AIEN (aToken proxy) | [`0x6254d6b5317c80295aca3085ad4d9e86fad5ddea`](https://sepolia.etherscan.io/address/0x6254d6b5317c80295aca3085ad4d9e86fad5ddea) |
| sepUBC Variable Debt AIEN (varDebt proxy) | [`0x3e0bf30eac943fa36372463ced9f262ad38d85e3`](https://sepolia.etherscan.io/address/0x3e0bf30eac943fa36372463ced9f262ad38d85e3) |
| GhoATokenV36Wrapper (impl) | [`0x6c08bd68e2ffdd93d13b2e54227cd6468551d0f8`](https://sepolia.etherscan.io/address/0x6c08bd68e2ffdd93d13b2e54227cd6468551d0f8) |
| GhoVarDebtV36Wrapper (impl) | [`0xa24683acfdb7b64ef89b0465c90702f06f0fc428`](https://sepolia.etherscan.io/address/0xa24683acfdb7b64ef89b0465c90702f06f0fc428) |

### Supporting Contracts

| Contract | Address |
|----------|---------|
| GhoOracle | [`0xb5b2dcbb42ac1fa5e40082886a6308978c65e867`](https://sepolia.etherscan.io/address/0xb5b2dcbb42ac1fa5e40082886a6308978c65e867) |
| GhoDiscountRateStrategy | [`0x9c879e18e23fb4690219303488edd5bb9e6613cb`](https://sepolia.etherscan.io/address/0x9c879e18e23fb4690219303488edd5bb9e6613cb) |
| GhoFlashMinter | [`0x599d82163932286b72b1a87d2520caa34a0b2b4f`](https://sepolia.etherscan.io/address/0x599d82163932286b72b1a87d2520caa34a0b2b4f) |
| UiGhoDataProvider | [`0xafc1d9403d01c7e5b37aae2c38357eef972eb1eb`](https://sepolia.etherscan.io/address/0xafc1d9403d01c7e5b37aae2c38357eef972eb1eb) |

### Sepolia Pool Addresses

| Contract | Address |
|----------|---------|
| Pool | [`0xAf29b85C97B28490E00A090bD1b4B552c69C7559`](https://sepolia.etherscan.io/address/0xAf29b85C97B28490E00A090bD1b4B552c69C7559) |
| PoolAddressesProvider | [`0xc183d9509425B9f1e08320AE1612C2Ee7de7EC4D`](https://sepolia.etherscan.io/address/0xc183d9509425B9f1e08320AE1612C2Ee7de7EC4D) |
| PoolConfigurator | [`0x888C7478060755Bb3E796D2F8534821202285aF1`](https://sepolia.etherscan.io/address/0x888C7478060755Bb3E796D2F8534821202285aF1) |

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
