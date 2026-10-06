// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title CryptoRegistry
 * @dev Define Token struct
 * @dev Define authorized address
 * @dev Map price by symbol
 * @dev Map registered token
 * @dev Count registered token
 */
contract CryptoRegistry {
    error NotAuthorized();

    /// @notice Token information structure
    struct TokenInfo {
        string name;
        string symbol;
        uint256 price;
    }

    /// @notice List of token
    TokenInfo[] public tokenList;

    /** 
     * @notice Map price by symbol (e.g. BTC(input) = 78000(output))
     * @notice Define what address set as authorized
    */
    mapping (string => uint256) public priceBySymbol;
    mapping (address => bool) public authorizedAddress;

    /**
     * @notice First function to executed after deploy
     * @dev Set msg.sender (deployer) as an authorized address
     */
    constructor() {
        authorizedAddress[msg.sender] = true;
    }

    /// @notice Add new token to the list
    function addToken(string memory _name, string memory _symbol, uint256 _priceUSD) public {
        if(!authorizedAddress[msg.sender]) revert NotAuthorized();

        TokenInfo memory token = TokenInfo({
            name: _name,
            symbol: _symbol,
            price: _priceUSD
        });
        tokenList.push(token);
        priceBySymbol[_symbol] = _priceUSD;
    }

    /// @notice Count how many tokens have listed
    function tokensCount() public view returns(uint256) {
        return tokenList.length;
    }

}