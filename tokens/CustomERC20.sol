// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CustomERC20 {
    error InsufficientBalance(uint256 available, uint256 required);
    error InsufficientAllowance(uint256 currentAllowance, uint256 required);
    error ZeroAddressDetected();
    error MaxSupplyExceeded(uint256 exceededSuppy, uint256 maxSupply);
    error Unauthorized();

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    string public name;
    string public symbol;
    uint8 public constant decimals = 18;
    uint256 private s_totalSuppy;
    uint256 public immutable s_maxSupply;
    address public s_owner;

    mapping (address => uint256) private s_balances;
    mapping (address => mapping (address => uint256)) private s_allowances;

    constructor(string memory _name, string memory _symbol, uint256 _initialSupply, uint256 _maxSupply) {
        name = _name;
        symbol = _symbol;
        _mint(msg.sender, _initialSupply * (10 ** decimals));
        s_maxSupply = _maxSupply * (10 ** decimals);
        s_owner = msg.sender;
    }

    function totalSupply() external view returns(uint256) {
        return s_totalSuppy;
    }

    function balanceOf(address account) external view returns(uint256) {
        return s_balances[account];
    }

    function allowance(address owner, address spender) external view returns(uint256) {
        return s_allowances[owner][spender];
    }
    
    function approve(address spender, uint256 amount) external returns(bool) {
        if(spender == address(0)) revert ZeroAddressDetected();
        s_allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns(bool) {
        _transfer(msg.sender, to, amount);
        return true;
    } 

    function transferFrom(address from, address to, uint256 amount) external returns(bool) {
        uint256 currentAllowance = s_allowances[from][msg.sender];
        if(currentAllowance < amount) revert InsufficientAllowance(currentAllowance, amount);

        s_allowances[from][msg.sender] = currentAllowance - amount;
        emit Approval(from, to, amount);

        _transfer(from, to, amount);
        return true;
    } 

    function _transfer(address from, address to, uint256 amount) internal {
        if(from == address(0) || to == address(0)) revert ZeroAddressDetected();
        if(s_balances[from] < amount) {
            revert InsufficientBalance(s_balances[from], amount);
        } 

        s_balances[from] -= amount;
        s_balances[to] += amount;
        emit Transfer(from, to, amount);
    }

    function mintTokens(address to, uint256 amount) external onlyOwner returns(bool) {
        if((s_totalSuppy + amount) > s_maxSupply) revert MaxSupplyExceeded((s_totalSuppy + amount), s_maxSupply);
        _mint(to, amount);
        return true;
    }

    function _mint(address _to, uint256 amount) internal {
        if(_to == address(0)) revert ZeroAddressDetected();
        s_totalSuppy += amount;
        s_balances[_to] += amount;
        emit Transfer(address(0), _to, amount);
    }

    modifier onlyOwner {
        if(msg.sender != s_owner) revert Unauthorized();
        _;
    }
}