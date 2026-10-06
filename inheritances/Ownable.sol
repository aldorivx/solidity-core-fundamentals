// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;

/**
 * @title Ownable
 * @notice Kontrak kontrol akses kepemilikan dengan pengalihan dua tahap (2-step).
 */
abstract contract Ownable {
    /*//////////////////////////////////////////////////////////////
                                 ERRORS
    //////////////////////////////////////////////////////////////*/

    error Unauthorized();
    error InvalidNewOwner();
    error NotPendingOwner();

    /*//////////////////////////////////////////////////////////////
                                 EVENTS
    //////////////////////////////////////////////////////////////*/

    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /*//////////////////////////////////////////////////////////////
                            STATE VARIABLES
    //////////////////////////////////////////////////////////////*/

    address private s_owner;
    address private s_pendingOwner;

    /*//////////////////////////////////////////////////////////////
                               MODIFIERS
    //////////////////////////////////////////////////////////////*/

    modifier onlyOwner() {
        if (msg.sender != s_owner) revert Unauthorized();
        _;
    }

    /*//////////////////////////////////////////////////////////////
                              CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    constructor() {
        s_owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
    }

    /*//////////////////////////////////////////////////////////////
                               FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    function owner() public view returns (address) {
        return s_owner;
    }

    function pendingOwner() public view returns (address) {
        return s_pendingOwner;
    }

    /**
     * @notice Memulai proses pengalihan kepemilikan ke kandidat pemilik baru.
     * @param _newOwner Alamat penerima kepemilikan baru.
     */
    function transferOwnership(address _newOwner) public virtual onlyOwner {
        if (_newOwner == address(0) || _newOwner == address(this)) revert InvalidNewOwner();
        s_pendingOwner = _newOwner;
        emit OwnershipTransferStarted(s_owner, _newOwner);
    }

    /**
     * @notice Mengonfirmasi penerimaan kepemilikan oleh kandidat pemilik baru.
     */
    function acceptOwnership() public virtual {
        if (msg.sender != s_pendingOwner) revert NotPendingOwner();

        address previousOwner = s_owner;
        s_owner = msg.sender;
        delete s_pendingOwner;

        emit OwnershipTransferred(previousOwner, msg.sender);
    }
}