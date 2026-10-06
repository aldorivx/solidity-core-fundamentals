// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;

/**
 * @title PaymentProcessor
 */
import "./ATaxableEngine.sol";
contract PaymentProcessor is ATaxableEngine {
    function calculateTax(uint256 _amount) public pure override returns(uint256) {
        return (_amount * TAX_BASIS_POINTS) / 10000;
    }

    function processPayment() external payable returns(uint256 netAmount, uint256 taxAmount) {
        uint256 calculatedTax = calculateTax(msg.value);
        uint256 calculatedNet = msg.value - calculatedTax;

        return (calculatedNet, calculatedTax);
    }
}