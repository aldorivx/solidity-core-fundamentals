// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;

/**
 * @title Abstract TaxableEngine
 */
abstract contract ATaxableEngine  {
    /// @notice 5% Tax
    uint256 public constant TAX_BASIS_POINTS = 500;

    function calculateTax(uint256 _amount) public pure virtual returns(uint256){}
}