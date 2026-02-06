// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import {IPool} from 'aave-v3-origin/contracts/interfaces/IPool.sol';
import {IAaveIncentivesController} from 'aave-v3-origin/contracts/interfaces/IAaveIncentivesController.sol';
import {Errors} from 'aave-v3-origin/contracts/protocol/libraries/helpers/Errors.sol';

import {GhoAToken} from 'src/contracts/facilitators/aave/tokens/GhoAToken.sol';

/**
 * @title GhoATokenV36Wrapper
 * @notice Wrapper around GhoAToken that adapts it for Aave v3.6.0 pool compatibility.
 * @dev The v3.6.0 PoolConfigurator calls initialize with 6 params, but GhoAToken expects 8 params.
 *      This wrapper adds a 6-param initialize overload that supplies treasury and incentivesController
 *      from immutable values set at construction time.
 *      It also adds v3.6.0 function signature overloads for burn and transferOnLiquidation
 *      (both revert, matching GhoAToken behavior but with correct v3.6.0 selectors).
 */
contract GhoATokenV36Wrapper is GhoAToken {
  address private immutable _storedTreasury;
  address private immutable _storedIncentivesController;

  constructor(
    IPool pool,
    address treasury,
    address incentivesController
  ) GhoAToken(pool) {
    _storedTreasury = treasury;
    _storedIncentivesController = incentivesController;
  }

  /**
   * @notice v3.6.0 compatible initialize (6 params).
   * @dev Different function selector from the parent's 8-param initialize.
   *      The PoolConfigurator encodes this selector when creating the proxy.
   *      Treasury and incentivesController are filled from immutables.
   */
  function initialize(
    IPool initializingPool,
    address underlyingAsset,
    uint8 aTokenDecimals,
    string calldata aTokenName,
    string calldata aTokenSymbol,
    bytes calldata params
  ) external initializer {
    require(initializingPool == POOL, Errors.POOL_ADDRESSES_DO_NOT_MATCH);
    _setName(aTokenName);
    _setSymbol(aTokenSymbol);
    _setDecimals(aTokenDecimals);

    _treasury = _storedTreasury;
    _underlyingAsset = underlyingAsset;
    _incentivesController = IAaveIncentivesController(_storedIncentivesController);

    _domainSeparator = _calculateDomainSeparator();

    emit Initialized(
      underlyingAsset,
      address(POOL),
      _storedTreasury,
      _storedIncentivesController,
      aTokenDecimals,
      aTokenName,
      aTokenSymbol,
      params
    );
  }

  /**
   * @notice v3.6.0 burn signature (5 params). Reverts as GHO AToken does not support burning.
   * @dev The v3.6.0 Pool calls burn with 5 params during aToken-based repayment.
   *      GHO does not support this operation. This overload ensures the correct error
   *      is returned rather than a selector mismatch.
   */
  function burn(
    address,
    address,
    uint256,
    uint256,
    uint256
  ) external virtual onlyPool returns (bool) {
    revert(Errors.OPERATION_NOT_SUPPORTED);
  }

  /**
   * @notice v3.6.0 transferOnLiquidation signature (5 params). Reverts.
   */
  function transferOnLiquidation(
    address,
    address,
    uint256,
    uint256,
    uint256
  ) external virtual onlyPool {
    revert(Errors.OPERATION_NOT_SUPPORTED);
  }
}
