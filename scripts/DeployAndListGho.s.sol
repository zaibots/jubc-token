// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import {Script, console} from 'forge-std/Script.sol';
import {IPoolAddressesProvider} from 'aave-v3-origin/contracts/interfaces/IPoolAddressesProvider.sol';
import {IPoolConfigurator} from 'aave-v3-origin/contracts/interfaces/IPoolConfigurator.sol';
import {IAaveOracle} from 'aave-v3-origin/contracts/interfaces/IAaveOracle.sol';
import {IPool} from 'aave-v3-origin/contracts/interfaces/IPool.sol';
import {IACLManager} from 'aave-v3-origin/contracts/interfaces/IACLManager.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';
import {MarketReport} from 'aave-v3-origin/deployments/interfaces/IMarketReportTypes.sol';
import {GhoOrchestration} from 'src/deployments/projects/aave-v3-gho-facilitator/GhoOrchestration.sol';
import {GhoReportTypes} from 'src/deployments/types/GhoReportTypes.sol';
import {IGhoToken} from 'src/contracts/gho/interfaces/IGhoToken.sol';

import {IV36PoolConfigurator} from 'scripts/interfaces/IV36PoolConfigurator.sol';
import {GhoATokenV36Wrapper} from 'scripts/wrappers/GhoATokenV36Wrapper.sol';
import {GhoVariableDebtTokenV36Wrapper} from 'scripts/wrappers/GhoVariableDebtTokenV36Wrapper.sol';

contract DeployAndListGho is Script {
    // Sepolia Aave V3 addresses
    address constant POOL_ADDRESSES_PROVIDER = 0xc183d9509425B9f1e08320AE1612C2Ee7de7EC4D;
    address constant LENDING_POOL = 0xAf29b85C97B28490E00A090bD1b4B552c69C7559;
    address constant WETH_GATEWAY = 0x730Bf3DA68B0Fd3b580Db20823b0bbE5CC58891D;
    address constant WALLET_BALANCE_PROVIDER = 0x8202E2Ca522c5C28684E6cE23019C48Bc839fa4D;
    address constant UI_POOL_DATA_PROVIDER = 0xA5728cB73986B769c8141C19D4bD3A9BF6C31A12;
    address constant UI_INCENTIVE_DATA_PROVIDER = 0x0932948A40a71f9217aD514f846CFfEa8900bF5B;
    address constant COLLECTOR = 0x1Bd0091405f812977774CB91c4c3682118D3409a;

    // Chainlink GHO/USD price feed on Sepolia
    address constant CHAINLINK_GHO_USD_ORACLE = 0xB0C712f98daE15264c8E26132BCC91C40aD4d5F9;

    // Flash minter fee (0.01% = 1 basis point)
    uint256 constant FLASH_MINTER_FEE = 2000;

    // GHO bucket capacity (100M GHO)
    uint128 constant GHO_BUCKET_CAPACITY = 100_000_000 ether;

    // State variables to reduce stack depth
    address poolConfigurator;
    address aaveOracle;
    address defaultInterestRateStrategy;
    address ghoToken;
    address ghoOracleAddr;
    address ghoATokenImpl;
    address ghoVariableDebtTokenImpl;
    address ghoFlashMinter;

    function run() external returns (GhoReportTypes.GhoReport memory ghoReport) {
        IPoolAddressesProvider provider = IPoolAddressesProvider(POOL_ADDRESSES_PROVIDER);
        IPool pool = IPool(LENDING_POOL);

        poolConfigurator = provider.getPoolConfigurator();
        address protocolDataProvider = provider.getPoolDataProvider();
        aaveOracle = provider.getPriceOracle();
        address aclManager = provider.getACLManager();
        defaultInterestRateStrategy = provider.getAddress(keccak256('DEFAULT_INTEREST_RATE_STRATEGY'));

        // If no default strategy, try to get one from an existing reserve
        if (defaultInterestRateStrategy == address(0)) {
            address[] memory existingReserves = pool.getReservesList();
            require(existingReserves.length > 0, "No existing reserves to get interest rate strategy from");
            DataTypes.ReserveDataLegacy memory reserveData = pool.getReserveData(existingReserves[0]);
            defaultInterestRateStrategy = reserveData.interestRateStrategyAddress;
            console.log("Using interest rate strategy from existing reserve:", defaultInterestRateStrategy);
        }

        require(defaultInterestRateStrategy != address(0), "No valid interest rate strategy found");

        _logConfig(protocolDataProvider, aclManager);

        MarketReport memory marketReport = _buildMarketReport(protocolDataProvider, aclManager);

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("\n=== Deploying GHO ===");
        console.log("Deployer:", deployer);
        console.log("isPoolAdmin:", IACLManager(aclManager).isPoolAdmin(deployer));

        vm.startBroadcast(deployerPrivateKey);

        // Step 1: Deploy GHO contracts (token, oracle, discount strategy, flash minter, etc.)
        console.log("\nStep 1: Deploying base GHO contracts...");
        ghoReport = GhoOrchestration.deployGho(deployer, FLASH_MINTER_FEE, marketReport);

        ghoToken = ghoReport.ghoTokenReport.ghoToken;
        ghoOracleAddr = ghoReport.ghoAaveListingReport.ghoOracle;
        ghoFlashMinter = ghoReport.ghoFlashMinterReport.ghoFlashMinter;

        // Step 2: Deploy v3.6.0-compatible wrapper implementations
        // These inherit from the base GHO contracts but adapt the initialize/mint/burn
        // signatures to match what the v3.6.0 PoolConfigurator and Pool expect.
        console.log("\nStep 2: Deploying v3.6.0 wrapper implementations...");
        GhoATokenV36Wrapper aTokenWrapper = new GhoATokenV36Wrapper(
            pool,
            COLLECTOR,      // treasury
            address(0)      // incentivesController (not used)
        );
        ghoATokenImpl = address(aTokenWrapper);
        console.log("  GhoATokenV36Wrapper:           ", ghoATokenImpl);

        GhoVariableDebtTokenV36Wrapper varDebtWrapper = new GhoVariableDebtTokenV36Wrapper(pool);
        ghoVariableDebtTokenImpl = address(varDebtWrapper);
        console.log("  GhoVariableDebtTokenV36Wrapper:", ghoVariableDebtTokenImpl);

        _logDeployment(ghoReport);

        // Step 3: Set oracle source for GHO token
        console.log("\nStep 3: Setting oracle source...");
        address[] memory assets = new address[](1);
        address[] memory sources = new address[](1);
        assets[0] = ghoToken;
        sources[0] = CHAINLINK_GHO_USD_ORACLE;
        IAaveOracle(aaveOracle).setAssetSources(assets, sources);
        console.log("  Oracle source set to:", CHAINLINK_GHO_USD_ORACLE);

        // Step 4: Prepare interest rate data
        bytes memory rateData = abi.encode(
            IDefaultInterestRateStrategyV2.InterestRateData({
                optimalUsageRatio: 90_00,
                baseVariableBorrowRate: 0,
                variableRateSlope1: 4_00,
                variableRateSlope2: 75_00
            })
        );

        // Step 5: Initialize GHO reserve using v3.6.0 struct (9 fields)
        console.log("\nStep 4: Initializing reserve (v3.6.0 struct)...");
        IV36PoolConfigurator.InitReserveInput[] memory input = new IV36PoolConfigurator.InitReserveInput[](1);
        input[0] = IV36PoolConfigurator.InitReserveInput({
            aTokenImpl: ghoATokenImpl,
            variableDebtTokenImpl: ghoVariableDebtTokenImpl,
            underlyingAsset: ghoToken,
            aTokenName: 'sepUBC AIEN',
            aTokenSymbol: 'sepUBC-AIEN',
            variableDebtTokenName: 'sepUBC Variable Debt AIEN',
            variableDebtTokenSymbol: 'sepUBC-varDebt-AIEN',
            params: bytes(''),
            interestRateData: rateData
        });

        IV36PoolConfigurator(poolConfigurator).initReserves(input);
        console.log("  Reserve initialized");

        // Step 6: Configure GHO as collateral
        console.log("\nStep 5: Configuring as collateral...");
        IPoolConfigurator(poolConfigurator).configureReserveAsCollateral(
            ghoToken,
            80_00,
            85_00,
            105_00
        );
        console.log("  Collateral config set (LTV 80%, LT 85%, LB 105%)");

        // Step 7: Set reserve parameters
        console.log("\nStep 6: Setting reserve parameters...");
        IPoolConfigurator(poolConfigurator).setReserveFactor(ghoToken, 10_00);
        IPoolConfigurator(poolConfigurator).setBorrowCap(ghoToken, 5_000_000);
        console.log("  Reserve factor: 10%, Borrow cap: 5M");

        // Step 8: Enable borrowing
        console.log("\nStep 7: Enabling borrowing...");
        IPoolConfigurator(poolConfigurator).setReserveBorrowing(ghoToken, true);
        console.log("  Borrowing enabled");

        // Step 9: Grant facilitator manager role and add facilitators
        console.log("\nStep 8: Adding facilitators...");
        bytes32 facilitatorManagerRole = IGhoToken(ghoToken).FACILITATOR_MANAGER_ROLE();
        IGhoToken(ghoToken).grantRole(facilitatorManagerRole, deployer);
        console.log("  FACILITATOR_MANAGER_ROLE granted to deployer");

        address ghoAToken = pool.getReserveAToken(ghoToken);
        IGhoToken(ghoToken).addFacilitator(ghoAToken, 'Aave V3 Sepolia Pool', GHO_BUCKET_CAPACITY);
        console.log("  GhoAToken facilitator added (100M capacity)");

        vm.stopBroadcast();

        // Verify
        console.log("\n========================================");
        console.log("=== DEPLOYMENT COMPLETE ===");
        console.log("========================================");
        console.log("GhoToken:                    ", ghoToken);
        console.log("GhoAToken (proxy):           ", ghoAToken);
        console.log("GhoATokenV36Wrapper (impl):  ", ghoATokenImpl);
        console.log("GhoVarDebtV36Wrapper (impl): ", ghoVariableDebtTokenImpl);
        console.log("FlashMinter:                 ", ghoFlashMinter);
        console.log("========================================");

        return ghoReport;
    }

    function _buildMarketReport(
        address protocolDataProvider,
        address aclManager
    ) internal view returns (MarketReport memory marketReport) {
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
        marketReport.defaultInterestRateStrategy = defaultInterestRateStrategy;
    }

    function _logConfig(address protocolDataProvider, address aclManager) internal view {
        console.log("=== Sepolia Aave V3 Configuration ===");
        console.log("Pool Addresses Provider:", POOL_ADDRESSES_PROVIDER);
        console.log("Lending Pool:", LENDING_POOL);
        console.log("Pool Configurator:", poolConfigurator);
        console.log("Protocol Data Provider:", protocolDataProvider);
        console.log("Aave Oracle:", aaveOracle);
        console.log("ACL Manager:", aclManager);
        console.log("Treasury/Collector:", COLLECTOR);
        console.log("Default Interest Rate Strategy:", defaultInterestRateStrategy);
    }

    function _logDeployment(GhoReportTypes.GhoReport memory report) internal view {
        console.log("\n========================================");
        console.log("=== DEPLOYED GHO CONTRACTS ===");
        console.log("========================================");

        console.log("\n--- GHO Token Contracts ---");
        console.log("GhoToken:                    ", report.ghoTokenReport.ghoToken);
        console.log("UpgradeableGhoToken (proxy): ", report.ghoTokenReport.upgradeableGhoToken);

        console.log("\n--- Aave Integration Contracts ---");
        console.log("GhoOracle (deployed):        ", report.ghoAaveListingReport.ghoOracle);
        console.log("Chainlink Oracle (used):     ", CHAINLINK_GHO_USD_ORACLE);
        console.log("GhoATokenV36 (impl):         ", ghoATokenImpl);
        console.log("GhoVarDebtV36 (impl):        ", ghoVariableDebtTokenImpl);
        console.log("GhoDiscountRateStrategy:     ", report.ghoAaveListingReport.ghoDiscountRateStrategy);
        console.log("UiGhoDataProvider:           ", report.ghoAaveListingReport.uiGhoDataProvider);

        console.log("\n--- Flash Minter ---");
        console.log("GhoFlashMinter:              ", report.ghoFlashMinterReport.ghoFlashMinter);

        console.log("\n========================================");
    }
}
