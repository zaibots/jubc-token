// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import {Script, console} from 'forge-std/Script.sol';
import {IPoolAddressesProvider} from 'aave-v3-origin/contracts/interfaces/IPoolAddressesProvider.sol';
import {IPool} from 'aave-v3-origin/contracts/interfaces/IPool.sol';
import {MarketReport} from 'aave-v3-origin/deployments/interfaces/IMarketReportTypes.sol';
import {GhoOrchestration} from 'src/deployments/projects/aave-v3-gho-facilitator/GhoOrchestration.sol';
import {GhoReportTypes} from 'src/deployments/types/GhoReportTypes.sol';
import {IGhoToken} from 'src/contracts/gho/interfaces/IGhoToken.sol';

import {GhoATokenV36Wrapper} from 'scripts/wrappers/GhoATokenV36Wrapper.sol';
import {GhoVariableDebtTokenV36Wrapper} from 'scripts/wrappers/GhoVariableDebtTokenV36Wrapper.sol';

contract DeployGhoSepolia is Script {
    // Sepolia Aave V3 addresses
    address constant POOL_ADDRESSES_PROVIDER = 0xc183d9509425B9f1e08320AE1612C2Ee7de7EC4D;

    // Chainlink GHO/USD price feed on Sepolia (recommended for ListGhoInPool)
    address constant CHAINLINK_GHO_USD_ORACLE = 0xB0C712f98daE15264c8E26132BCC91C40aD4d5F9;
    address constant LENDING_POOL = 0xAf29b85C97B28490E00A090bD1b4B552c69C7559;
    address constant WETH_GATEWAY = 0x730Bf3DA68B0Fd3b580Db20823b0bbE5CC58891D;
    address constant WALLET_BALANCE_PROVIDER = 0x8202E2Ca522c5C28684E6cE23019C48Bc839fa4D;
    address constant UI_POOL_DATA_PROVIDER = 0xA5728cB73986B769c8141C19D4bD3A9BF6C31A12;
    address constant UI_INCENTIVE_DATA_PROVIDER = 0x0932948A40a71f9217aD514f846CFfEa8900bF5B;
    address constant COLLECTOR = 0xBF47C98efB6a1F2eb52454b4D0404D486Db841D4;
    address constant FAUCET = 0x7CC720646eeaEA8a90cfEBeB311e2352266C94F1;

    // Flash minter fee (0.01% = 1 basis point)
    uint256 constant FLASH_MINTER_FEE = 100;

    function run() external returns (GhoReportTypes.GhoReport memory ghoReport) {
        // Get additional addresses from PoolAddressesProvider
        IPoolAddressesProvider provider = IPoolAddressesProvider(POOL_ADDRESSES_PROVIDER);
        IPool pool = IPool(LENDING_POOL);

        address poolConfigurator = provider.getPoolConfigurator();
        address protocolDataProvider = provider.getPoolDataProvider();
        address aaveOracle = provider.getPriceOracle();
        address aclManager = provider.getACLManager();

        console.log("=== Sepolia Aave V3 Configuration ===");
        console.log("Pool Addresses Provider:", POOL_ADDRESSES_PROVIDER);
        console.log("Lending Pool:", LENDING_POOL);
        console.log("Pool Configurator:", poolConfigurator);
        console.log("Protocol Data Provider:", protocolDataProvider);
        console.log("Aave Oracle:", aaveOracle);
        console.log("ACL Manager:", aclManager);
        console.log("Treasury/Collector:", COLLECTOR);

        // Build MarketReport with required addresses
        MarketReport memory marketReport;
        marketReport.poolAddressesProvider = POOL_ADDRESSES_PROVIDER;
        marketReport.poolProxy = LENDING_POOL;
        marketReport.poolConfiguratorProxy = poolConfigurator;
        marketReport.protocolDataProvider = protocolDataProvider;
        marketReport.aaveOracle = aaveOracle;
        marketReport.aclManager = aclManager;
        marketReport.treasury = COLLECTOR;
        marketReport.wrappedTokenGateway = WETH_GATEWAY;
        marketReport.walletBalanceProvider = WALLET_BALANCE_PROVIDER;
        marketReport.uiPoolDataProvider = UI_POOL_DATA_PROVIDER;
        marketReport.uiIncentiveDataProvider = UI_INCENTIVE_DATA_PROVIDER;

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("\n=== Deploying GHO ===");
        console.log("Deployer:", deployer);

        vm.startBroadcast(deployerPrivateKey);

        // Deploy base GHO contracts using orchestration
        ghoReport = GhoOrchestration.deployGho(deployer, FLASH_MINTER_FEE, marketReport);

        // Deploy v3.6.0-compatible wrapper implementations
        console.log("\n--- Deploying v3.6.0 Wrapper Implementations ---");
        GhoATokenV36Wrapper aTokenWrapper = new GhoATokenV36Wrapper(
            pool,
            COLLECTOR,      // treasury
            address(0)      // incentivesController (not used)
        );
        console.log("GhoATokenV36Wrapper:           ", address(aTokenWrapper));

        GhoVariableDebtTokenV36Wrapper varDebtWrapper = new GhoVariableDebtTokenV36Wrapper(pool);
        console.log("GhoVariableDebtTokenV36Wrapper:", address(varDebtWrapper));

        vm.stopBroadcast();

        // Log deployed addresses
        console.log("\n========================================");
        console.log("=== DEPLOYED CONTRACTS ===");
        console.log("========================================");

        console.log("\n--- GHO Token Contracts ---");
        console.log("GhoToken:                    ", ghoReport.ghoTokenReport.ghoToken);
        console.log("UpgradeableGhoToken (proxy): ", ghoReport.ghoTokenReport.upgradeableGhoToken);

        console.log("\n--- Aave Integration Contracts ---");
        console.log("GhoOracle:                   ", ghoReport.ghoAaveListingReport.ghoOracle);
        console.log("GhoAToken v3.3 (impl):       ", ghoReport.ghoAaveListingReport.ghoATokenImpl);
        console.log("GhoVarDebt v3.3 (impl):      ", ghoReport.ghoAaveListingReport.ghoVariableDebtTokenImpl);
        console.log("GhoATokenV36Wrapper (impl):  ", address(aTokenWrapper));
        console.log("GhoVarDebtV36Wrapper (impl): ", address(varDebtWrapper));
        console.log("GhoDiscountRateStrategy:     ", ghoReport.ghoAaveListingReport.ghoDiscountRateStrategy);
        console.log("UiGhoDataProvider:           ", ghoReport.ghoAaveListingReport.uiGhoDataProvider);

        console.log("\n--- Flash Minter ---");
        console.log("GhoFlashMinter:              ", ghoReport.ghoFlashMinterReport.ghoFlashMinter);

        console.log("\n========================================");

        console.log("\n=== NEXT STEPS ===");
        console.log("To list GHO in the v3.6.0 pool, run ListGhoInPool.s.sol with these v3.6.0 wrapper addresses:");
        console.log("  GhoToken:              ", ghoReport.ghoTokenReport.ghoToken);
        console.log("  GhoOracle (Chainlink): ", CHAINLINK_GHO_USD_ORACLE);
        console.log("  ATokenImpl (v3.6.0):   ", address(aTokenWrapper));
        console.log("  VarDebtImpl (v3.6.0):  ", address(varDebtWrapper));
        console.log("\nNote: Use the V36Wrapper addresses, NOT the base v3.3 impl addresses.");

        return ghoReport;
    }
}
