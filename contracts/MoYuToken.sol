// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title MoYu Token (MYT)
 * @dev ERC-20代币合约，包含标准功能和增发/销毁机制
 */
contract MoYuToken {
    // 代币基本信息
    string public name = "MoYu";
    string public symbol = "MYT";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    
    // 合约所有者
    address public owner;
    
    // 余额映射
    mapping(address => uint256) public balanceOf;
    
    // 授权映射 (owner => spender => amount)
    mapping(address => mapping(address => uint256)) public allowance;
    
    // 事件定义
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event Mint(address indexed to, uint256 value);
    event Burn(address indexed from, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    
    // 修饰符
    modifier onlyOwner() {
        require(msg.sender == owner, "MYT: caller is not the owner");
        _;
    }
    
    modifier validAddress(address _address) {
        require(_address != address(0), "MYT: invalid address");
        _;
    }
    
    /**
     * @dev 构造函数
     */
    constructor() {
        owner = msg.sender;
        totalSupply = 1000000 * 10**decimals; // 1,000,000 MYT
        balanceOf[msg.sender] = totalSupply;
        emit Transfer(address(0), msg.sender, totalSupply);
    }
    
    /**
     * @dev 转账功能
     * @param _to 接收方地址
     * @param _value 转账金额
     * @return success 是否成功
     */
    function transfer(address _to, uint256 _value) 
        public 
        validAddress(_to) 
        returns (bool success) 
    {
        require(balanceOf[msg.sender] >= _value, "MYT: insufficient balance");
        
        balanceOf[msg.sender] -= _value;
        balanceOf[_to] += _value;
        
        emit Transfer(msg.sender, _to, _value);
        return true;
    }
    
    /**
     * @dev 授权功能 - 允许spender使用指定数量的代币
     * @param _spender 被授权方地址
     * @param _value 授权金额
     * @return success 是否成功
     */
    function approve(address _spender, uint256 _value) 
        public 
        validAddress(_spender) 
        returns (bool success) 
    {
        allowance[msg.sender][_spender] = _value;
        emit Approval(msg.sender, _spender, _value);
        return true;
    }
    
    /**
     * @dev 代理转账功能 - 使用授权额度进行转账
     * @param _from 转出方地址
     * @param _to 接收方地址
     * @param _value 转账金额
     * @return success 是否成功
     */
    function transferFrom(address _from, address _to, uint256 _value) 
        public 
        validAddress(_from) 
        validAddress(_to) 
        returns (bool success) 
    {
        require(balanceOf[_from] >= _value, "MYT: insufficient balance");
        require(allowance[_from][msg.sender] >= _value, "MYT: insufficient allowance");
        
        balanceOf[_from] -= _value;
        balanceOf[_to] += _value;
        allowance[_from][msg.sender] -= _value;
        
        emit Transfer(_from, _to, _value);
        return true;
    }
    
    /**
     * @dev 增发功能 - 只有所有者可以调用
     * @param _to 接收新发行代币的地址
     * @param _amount 增发数量
     */
    function mint(address _to, uint256 _amount) 
        public 
        onlyOwner 
        validAddress(_to) 
    {
        require(_amount > 0, "MYT: mint amount must be greater than 0");
        
        totalSupply += _amount;
        balanceOf[_to] += _amount;
        
        emit Transfer(address(0), _to, _amount);
        emit Mint(_to, _amount);
    }
    
    /**
     * @dev 销毁功能 - 销毁调用者的代币
     * @param _amount 销毁数量
     */
    function burn(uint256 _amount) public {
        require(_amount > 0, "MYT: burn amount must be greater than 0");
        require(balanceOf[msg.sender] >= _amount, "MYT: insufficient balance to burn");
        
        balanceOf[msg.sender] -= _amount;
        totalSupply -= _amount;
        
        emit Transfer(msg.sender, address(0), _amount);
        emit Burn(msg.sender, _amount);
    }
    
    /**
     * @dev 销毁指定地址的代币 - 只有所有者可以调用
     * @param _from 要销毁代币的地址
     * @param _amount 销毁数量
     */
    function burnFrom(address _from, uint256 _amount) 
        public 
        onlyOwner 
        validAddress(_from) 
    {
        require(_amount > 0, "MYT: burn amount must be greater than 0");
        require(balanceOf[_from] >= _amount, "MYT: insufficient balance to burn");
        
        balanceOf[_from] -= _amount;
        totalSupply -= _amount;
        
        emit Transfer(_from, address(0), _amount);
        emit Burn(_from, _amount);
    }
    
    /**
     * @dev 增加授权额度
     * @param _spender 被授权方地址
     * @param _addedValue 增加的授权金额
     * @return success 是否成功
     */
    function increaseAllowance(address _spender, uint256 _addedValue) 
        public 
        validAddress(_spender) 
        returns (bool success) 
    {
        allowance[msg.sender][_spender] += _addedValue;
        emit Approval(msg.sender, _spender, allowance[msg.sender][_spender]);
        return true;
    }
    
    /**
     * @dev 减少授权额度
     * @param _spender 被授权方地址
     * @param _subtractedValue 减少的授权金额
     * @return success 是否成功
     */
    function decreaseAllowance(address _spender, uint256 _subtractedValue) 
        public 
        validAddress(_spender) 
        returns (bool success) 
    {
        uint256 currentAllowance = allowance[msg.sender][_spender];
        require(currentAllowance >= _subtractedValue, "MYT: decreased allowance below zero");
        
        allowance[msg.sender][_spender] = currentAllowance - _subtractedValue;
        emit Approval(msg.sender, _spender, allowance[msg.sender][_spender]);
        return true;
    }
    
    /**
     * @dev 转移所有权
     * @param _newOwner 新所有者地址
     */
    function transferOwnership(address _newOwner) 
        public 
        onlyOwner 
        validAddress(_newOwner) 
    {
        emit OwnershipTransferred(owner, _newOwner);
        owner = _newOwner;
    }
    
    /**
     * @dev 放弃所有权 - 将所有权转移给零地址
     */
    function renounceOwnership() public onlyOwner {
        emit OwnershipTransferred(owner, address(0));
        owner = address(0);
    }
    
    /**
     * @dev 批量转账
     * @param _recipients 接收方地址数组
     * @param _amounts 对应的转账金额数组
     */
    function batchTransfer(address[] calldata _recipients, uint256[] calldata _amounts) 
        external 
        returns (bool success) 
    {
        require(_recipients.length == _amounts.length, "MYT: arrays length mismatch");
        require(_recipients.length > 0, "MYT: empty arrays");
        
        uint256 totalAmount = 0;
        for (uint256 i = 0; i < _amounts.length; i++) {
            totalAmount += _amounts[i];
        }
        
        require(balanceOf[msg.sender] >= totalAmount, "MYT: insufficient balance for batch transfer");
        
        for (uint256 i = 0; i < _recipients.length; i++) {
            require(_recipients[i] != address(0), "MYT: invalid recipient address");
            balanceOf[msg.sender] -= _amounts[i];
            balanceOf[_recipients[i]] += _amounts[i];
            emit Transfer(msg.sender, _recipients[i], _amounts[i]);
        }
        
        return true;
    }
    
    /**
     * @dev 查询代币信息
     */
    function getTokenInfo() external view returns (
        string memory tokenName,
        string memory tokenSymbol,
        uint8 tokenDecimals,
        uint256 tokenTotalSupply,
        address tokenOwner
    ) {
        return (name, symbol, decimals, totalSupply, owner);
    }
}