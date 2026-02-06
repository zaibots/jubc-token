// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import {IPool} from 'aave-v3-origin/contracts/interfaces/IPool.sol';
import {IAaveIncentivesController} from 'aave-v3-origin/contracts/interfaces/IAaveIncentivesController.sol';
import {Errors} from 'aave-v3-origin/contracts/protocol/libraries/helpers/Errors.sol';
import {WadRayMath} from 'aave-v3-origin/contracts/protocol/libraries/math/WadRayMath.sol';

import {GhoVariableDebtToken} from 'src/contracts/facilitators/aave/tokens/GhoVariableDebtToken.sol';

/**
 * @title GhoVariableDebtTokenV36Wrapper
 * @notice Wrapper around GhoVariableDebtToken that adapts it for Aave v3.6.0 pool compatibility.
 * @dev The v3.6.0 pool has breaking interface changes:
 *      - initialize: 6 params instead of 7 (no incentivesController param)
 *      - mint: 5 params instead of 4 (added scaledAmount), returns uint256 instead of (bool, uint256)
 *      - burn: same 3 params but passes scaledAmount (not unscaled), returns (bool, uint256) instead of uint256
 */
contract GhoVariableDebtTokenV36Wrapper is GhoVariableDebtToken {
  using WadRayMath for uint256;

  constructor(IPool pool) GhoVariableDebtToken(pool) {}

  /**
   * @notice v3.6.0 compatible initialize (6 params).
   * @dev Different selector from parent's 7-param initialize.
   *      Sets incentivesController to address(0) since v3.6.0 handles rewards differently.
   */
  function initialize(
    IPool initializingPool,
    address underlyingAsset,
    uint8 debtTokenDecimals,
    string memory debtTokenName,
    string memory debtTokenSymbol,
    bytes calldata params
  ) external initializer {
    require(initializingPool == POOL, Errors.POOL_ADDRESSES_DO_NOT_MATCH);
    _setName(debtTokenName);
    _setSymbol(debtTokenSymbol);
    _setDecimals(debtTokenDecimals);

    _underlyingAsset = underlyingAsset;
    _incentivesController = IAaveIncentivesController(address(0));

    _domainSeparator = _calculateDomainSeparator();

    emit Initialized(
      underlyingAsset,
      address(POOL),
      address(0),
      debtTokenDecimals,
      debtTokenName,
      debtTokenSymbol,
      params
    );
  }

  /**
   * @notice v3.6.0 compatible mint (5 params, returns uint256).
   * @dev Different selector from parent's 4-param mint due to extra scaledAmount param.
   *      The v3.6.0 Pool passes both amount and scaledAmount. We use the unscaled amount
   *      for GHO's internal logic and ignore the pre-computed scaledAmount.
   * @param user The address performing the borrow (delegatee if credit delegation)
   * @param onBehalfOf The address receiving the debt tokens
   * @param amount The unscaled amount being borrowed
   * @param index The variable debt index of the reserve
   * @return The scaled total supply after mint
   */
  function mint(
    address user,
    address onBehalfOf,
    uint256 amount,
    uint256, /* scaledAmount - unused, GHO computes internally */
    uint256 index
  ) external onlyPool returns (uint256) {
    if (user != onBehalfOf) {
      _decreaseBorrowAllowance(onBehalfOf, user, amount);
    }
    _mintScaled(user, onBehalfOf, amount, index);
    return scaledTotalSupply();
  }

  /**
   * @notice Override burn for v3.6.0 compatibility.
   * @dev Same selector as parent's burn(address,uint256,uint256).
   *      v3.6.0 Pool passes scaledAmount and expects (bool, uint256) return.
   *      GHO's burn expects unscaled amount and returns uint256.
   *      We convert scaledAmount -> amount, then use assembly to return (bool, uint256).
   * @param from The address whose debt is being burned
   * @param scaledAmount The scaled amount of debt to burn (v3.6.0 passes scaled)
   * @param index The variable debt index of the reserve
   * @return The scaled total supply (declared as uint256 to satisfy parent override,
   *         but assembly actually returns (bool isZeroBalance, uint256 scaledTotalSupply))
   */
  function burn(
    address from,
    uint256 scaledAmount,
    uint256 index
  ) external virtual override onlyPool returns (uint256) {
    // v3.6.0 passes scaledAmount; convert back to unscaled for GHO's _burnScaled
    uint256 amount = scaledAmount.rayMul(index);
    _burnScaled(from, address(0), amount, index);

    uint256 _scaledTotalSupply = scaledTotalSupply();
    uint256 scaledBalance = super.balanceOf(from);

    // v3.6.0 Pool expects (bool isZeroBalance, uint256 scaledTotalSupply)
    // Use assembly to return 2 values while satisfying parent's returns(uint256) signature
    assembly {
      let ptr := mload(0x40)
      mstore(ptr, iszero(scaledBalance))
      mstore(add(ptr, 0x20), _scaledTotalSupply)
      return(ptr, 0x40)
    }
  }
}
