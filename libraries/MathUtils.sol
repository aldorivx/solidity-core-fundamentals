// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

library MathUtils {
    error BasisPointExceeded(uint256 bp);

    uint256 internal constant BPS_DENOMINATOR = 10000;

    /// @notice Menghitung persentase berdasarkan basis points (1% = 100);
    function applyBasisPoints(uint256 amount, uint256 bps) internal pure returns(uint256) {
        if(bps > BPS_DENOMINATOR) revert BasisPointExceeded(bps);
        return(amount * bps) / BPS_DENOMINATOR;
    }

    /// @notice Mengambil nilai terbesar di antara dua angka
    function max(uint256 a, uint256 b) internal pure returns(uint256) {
        return a >= b ? a : b;
    }

}