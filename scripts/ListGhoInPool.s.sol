// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.10;

import {Script, console} from 'forge-std/Script.sol';
import {IPoolAddressesProvider} from 'aave-v3-origin/contracts/interfaces/IPoolAddressesProvider.sol';
import {IPoolConfigurator} from 'aave-v3-origin/contracts/interfaces/IPoolConfigurator.sol';
import {IPool} from 'aave-v3-origin/contracts/interfaces/IPool.sol';
import {IACLManager} from 'aave-v3-origin/contracts/interfaces/IACLManager.sol';
import {IAaveOracle} from 'aave-v3-origin/contracts/interfaces/IAaveOracle.sol';
import {IDefaultInterestRateStrategyV2} from 'aave-v3-origin/contracts/interfaces/IDefaultInterestRateStrategyV2.sol';
import {DataTypes} from 'aave-v3-origin/contracts/protocol/libraries/types/DataTypes.sol';
import {IGhoToken} from 'src/contracts/gho/interfaces/IGhoToken.sol';

import {IV36PoolConfigurator} from 'scripts/interfaces/IV36PoolConfigurator.sol';

/**
 * @title ListGhoToken
 * @notice Script to list a GHO token fork on a v3.6.0 Aave V3 deployment (e.g. Sepolia)
 * @dev Update the GHO_TOKEN, GHO_ORACLE, ATOKEN_IMPL, and VAR_DEBT_TOKEN_IMPL addresses before running.
 *      ATOKEN_IMPL and VAR_DEBT_TOKEN_IMPL must be v3.6.0 wrapper contracts
 *      (GhoATokenV36Wrapper, GhoVariableDebtTokenV36Wrapper).
 */
contract ListGhoToken is Script {
    // ============ Sepolia Aave V3 Deployment Addresses ============
    address constant POOL_ADDRESSES_PROVIDER = 0xc183d9509425B9f1e08320AE1612C2Ee7de7EC4D;
    address constant POOL = 0xAf29b85C97B28490E00A090bD1b4B552c69C7559;
    address constant POOL_CONFIGURATOR = 0x888C7478060755Bb3E796D2F8534821202285aF1;
    address constant AAVE_ORACLE = 0xdA55C5b54655819118EeF2c32b8ff3b022a7Cb8c;
    address constant ACL_MANAGER = 0xf5ef7CaF1444a1396e909e07325f3a5Ff99dA69A;
    address constant TREASURY = 0x1Bd0091405f812977774CB91c4c3682118D3409a;

    // ============ GHO Token Configuration - UPDATE THESE ============
    address constant GHO_TOKEN = 0x65474c0ACBeA902E3d0411b8831cC1028571eE49;
    address constant GHO_ORACLE = 0xB0C712f98daE15264c8E26132BCC91C40aD4d5F9;

    // GHO Token v3.6.0 wrapper implementations - UPDATE THESE after deploying wrapper contracts
    address constant ATOKEN_IMPL = 0xeb2Fe364c15Ee4689E0dF8281B58b687e83CBe0a;
    address constant VAR_DEBT_TOKEN_IMPL = 0x9F712B2567940E646a8e798f72a3f1a55454fE27;

    // GHO bucket capacity
    uint128 constant GHO_BUCKET_CAPACITY = 100_000_000 ether;

    function run() external {
        require(GHO_TOKEN != address(0), 'GHO_TOKEN address not set');
        require(GHO_ORACLE != address(0), 'GHO_ORACLE address not set');
        require(ATOKEN_IMPL != address(0), 'ATOKEN_IMPL address not set');
        require(VAR_DEBT_TOKEN_IMPL != address(0), 'VAR_DEBT_TOKEN_IMPL address not set');

        console.log('=== Listing GHO Token (v3.6.0 compatible) ===');
        console.log('');

        IPoolConfigurator configurator = IPoolConfigurator(POOL_CONFIGURATOR);
        IACLManager acl = IACLManager(ACL_MANAGER);
        IAaveOracle oracle = IAaveOracle(AAVE_ORACLE);
        IPool pool = IPool(POOL);

        address deployer = msg.sender;
        console.log('Deployer:', deployer);
        console.log('isPoolAdmin:', acl.isPoolAdmin(deployer));
        console.log('');

        console.log('GHO Token:', GHO_TOKEN);
        console.log('GHO Oracle:', GHO_ORACLE);
        console.log('AToken Impl (v3.6.0 wrapper):', ATOKEN_IMPL);
        console.log('VarDebt Impl (v3.6.0 wrapper):', VAR_DEBT_TOKEN_IMPL);
        console.log('');

        vm.startBroadcast();

        // Step 1: Set oracle source for GHO token
        console.log('Step 1: Setting oracle source...');
        address[] memory assets = new address[](1);
        address[] memory sources = new address[](1);
        assets[0] = GHO_TOKEN;
        sources[0] = GHO_ORACLE;
        oracle.setAssetSources(assets, sources);
        console.log('  Oracle source set');

        // Step 2: Prepare interest rate data for GHO (stablecoin-style rates)
        bytes memory rateData = abi.encode(
            IDefaultInterestRateStrategyV2.InterestRateData({
                optimalUsageRatio: 90_00,
                baseVariableBorrowRate: 0,
                variableRateSlope1: 4_00,
                variableRateSlope2: 75_00
            })
        );

        // Step 3: Initialize GHO reserve using v3.6.0 struct (9 fields)
        console.log('Step 2: Initializing reserve (v3.6.0 struct)...');
        IV36PoolConfigurator.InitReserveInput[] memory input = new IV36PoolConfigurator.InitReserveInput[](1);
        input[0] = IV36PoolConfigurator.InitReserveInput({
            aTokenImpl: ATOKEN_IMPL,
            variableDebtTokenImpl: VAR_DEBT_TOKEN_IMPL,
            underlyingAsset: GHO_TOKEN,
            aTokenName: 'sepUBC AIEN',
            aTokenSymbol: 'sepUBC-AIEN',
            variableDebtTokenName: 'sepUBC Variable Debt AIEN',
            variableDebtTokenSymbol: 'sepUBC-varDebt-AIEN',
            params: bytes(''),
            interestRateData: rateData
        });

        IV36PoolConfigurator(POOL_CONFIGURATOR).initReserves(input);
        console.log('  Reserve initialized');

        // Step 4: Configure GHO as collateral
        console.log('Step 3: Configuring as collateral...');
        configurator.configureReserveAsCollateral(
            GHO_TOKEN,
            80_00,
            85_00,
            105_00
        );
        console.log('  Collateral config set');

        // Step 5: Set reserve parameters
        console.log('Step 4: Setting reserve parameters...');
        configurator.setReserveFactor(GHO_TOKEN, 10_00);
        configurator.setSupplyCap(GHO_TOKEN, 10_000_000);
        configurator.setBorrowCap(GHO_TOKEN, 5_000_000);
        console.log('  Reserve parameters set');

        // Step 6: Enable borrowing
        console.log('Step 5: Enabling borrowing...');
        configurator.setReserveBorrowing(GHO_TOKEN, true);
        console.log('  Borrowing enabled');

        // Step 7: Grant facilitator manager role and add GhoAToken as facilitator
        console.log('Step 6: Adding facilitator...');
        bytes32 facilitatorManagerRole = IGhoToken(GHO_TOKEN).FACILITATOR_MANAGER_ROLE();
        IGhoToken(GHO_TOKEN).grantRole(facilitatorManagerRole, deployer);
        address ghoAToken = pool.getReserveAToken(GHO_TOKEN);
        IGhoToken(GHO_TOKEN).addFacilitator(ghoAToken, 'Aave V3 Sepolia Pool', GHO_BUCKET_CAPACITY);
        console.log('  Facilitator added');

        vm.stopBroadcast();

        // Verify
        console.log('');
        console.log('=== Verification ===');
        console.log('aToken address:', ghoAToken);
        console.log('Reserve listed:', ghoAToken != address(0));
        console.log('');
        console.log('=== GHO Token Listed Successfully! ===');
    }
}
