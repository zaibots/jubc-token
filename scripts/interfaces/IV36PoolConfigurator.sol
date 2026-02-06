// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

/**
 * @title IV36PoolConfigurator
 * @notice Minimal interface for calling initReserves on a v3.6.0 PoolConfigurator.
 * @dev The v3.6.0 InitReserveInput struct has 9 fields (v3.3.0 has 13).
 *      We define the struct locally so scripts can encode the correct ABI
 *      while the submodule remains at v3.3.0.
 */
interface IV36PoolConfigurator {
  struct InitReserveInput {
    address aTokenImpl;
    address variableDebtTokenImpl;
    address underlyingAsset;
    string aTokenName;
    string aTokenSymbol;
    string variableDebtTokenName;
    string variableDebtTokenSymbol;
    bytes params;
    bytes interestRateData;
  }

  function initReserves(InitReserveInput[] calldata input) external;
}
