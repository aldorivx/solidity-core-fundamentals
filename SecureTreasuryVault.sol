// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;

/**
 * @title SecureTreasuryVault
 * @notice Kontrak brankas sederhana untuk menyimpan dan menarik Ether secara aman.
 * @dev Menerapkan pola Checks-Effects-Interactions (CEI) untuk mitigasi serangan reentrancy.
 *      Kontrak ini mengunci dana per alamat pengguna dan tidak menggunakan library pihak ketiga.
 */
contract SecureTreasuryVault {
    /*//////////////////////////////////////////////////////////////
                                 ERRORS
    //////////////////////////////////////////////////////////////*/

    /// @notice Dilempar ketika pengguna mencoba mendepositkan 0 Ether.
    error ZeroDeposit();

    /// @notice Dilempar ketika pengguna memanggil withdraw tetapi tidak memiliki saldo.
    error NoBalanceToWithdraw();

    /// @notice Dilempar ketika transfer Ether tingkat rendah (low-level call) ke pemanggil gagal.
    error TransferFailed();

    /*//////////////////////////////////////////////////////////////
                                 EVENTS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Dipancarkan ketika pengguna berhasil menyetorkan Ether ke brankas.
     * @param account Alamat pengguna yang melakukan deposit.
     * @param amount Jumlah Ether (dalam satuan wei) yang disetorkan.
     */
    event Deposited(address indexed account, uint256 amount);

    /**
     * @notice Dipancarkan ketika pengguna berhasil menarik seluruh saldo Ether mereka.
     * @param account Alamat pengguna yang menerima penarikan.
     * @param amount Jumlah Ether (dalam satuan wei) yang ditarik.
     */
    event Withdrawn(address indexed account, uint256 amount);

    /*//////////////////////////////////////////////////////////////
                            STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    
    /**
     * @notice Menyimpan catatan saldo internal masing-masing pengguna.
     * @dev Pemetaan dari alamat pengguna ke saldo dalam satuan wei.
     *      Visibilitas private membuat fungsi getter `userBalances(address)`.
     */
    mapping(address => uint256) private userBalances;

    /*//////////////////////////////////////////////////////////////
                               FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Menyetorkan Ether ke dalam brankas dan mencatatnya ke saldo pengirim.
     * @dev Memvalidasi `msg.value > 0`, memperbarui state `userBalances`, lalu memancarkan event `Deposited`.
     */
    function deposit() external payable {
        if (msg.value == 0) revert ZeroDeposit();

        userBalances[msg.sender] += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    /**
     * @notice Menarik seluruh saldo Ether milik pemanggil dari brankas.
     * @dev Mengikuti pola Checks-Effects-Interactions (CEI):
     *      1. Checks: Memastikan saldo pemanggil > 0.
     *      2. Effects: Mereset saldo pemanggil menjadi 0 sebelum interaksi eksternal.
     *      3. Interactions: Mengirimkan Ether via low-level `.call{value: ...}("")`.
     *      Jika transfer gagal, seluruh transaksi akan di-revert.
     */
    function withdraw() external {
        // Checks
        uint256 balanceToWithdraw = userBalances[msg.sender];
        if (balanceToWithdraw == 0) revert NoBalanceToWithdraw();

        // Effects
        userBalances[msg.sender] = 0;

        emit Withdrawn(msg.sender, balanceToWithdraw);

        // Interactions
        (bool success, ) = payable(msg.sender).call{value: balanceToWithdraw}("");
        if (!success) revert TransferFailed();
    }
}