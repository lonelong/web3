// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
}

contract TokenSwap {
    IERC20 public token;
    address public owner;
    uint256 public constant EXCHANGE_RATE = 1000; // 1 ETH = 1000 代币
    
    event TokensPurchased(address indexed buyer, uint256 ethAmount, uint256 tokenAmount);
    event TokensSold(address indexed seller, uint256 tokenAmount, uint256 ethAmount);
    event TokensDeposited(uint256 amount);
    event EthWithdrawn(uint256 amount);
    event TokensWithdrawn(uint256 amount);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    constructor(address _tokenAddress) {
        require(_tokenAddress != address(0), "Invalid token address");
        token = IERC20(_tokenAddress);
        owner = msg.sender;
    }
    
    // 内部购买代币逻辑
    function _buyTokens() internal {
        require(msg.value > 0, "ETH amount must be greater than 0");
        
        uint256 tokenAmount = msg.value * EXCHANGE_RATE;
        require(token.balanceOf(address(this)) >= tokenAmount, "Not enough tokens in contract");
        
        require(token.transfer(msg.sender, tokenAmount), "Token transfer failed");
        
        emit TokensPurchased(msg.sender, msg.value, tokenAmount);
    }
    
    // 购买代币 - 用户发送ETH，获得代币
    function buyTokens() external payable {
        _buyTokens();
    }
    
    // 出售代币 - 用户发送代币，获得ETH
    function sellTokens(uint256 tokenAmount) external {
        require(tokenAmount > 0, "Token amount must be greater than 0");
        require(tokenAmount % EXCHANGE_RATE == 0, "Token amount must be divisible by exchange rate");
        
        uint256 ethAmount = tokenAmount / EXCHANGE_RATE;
        require(address(this).balance >= ethAmount, "Not enough ETH in contract");
        
        // 从用户转移代币到合约
        require(token.transferFrom(msg.sender, address(this), tokenAmount), "Token transfer failed");
        
        // 发送ETH给用户
        payable(msg.sender).transfer(ethAmount);
        
        emit TokensSold(msg.sender, tokenAmount, ethAmount);
    }
    
    // 合约所有者存入代币
    function depositTokens(uint256 amount) external onlyOwner {
        require(amount > 0, "Amount must be greater than 0");
        require(token.transferFrom(msg.sender, address(this), amount), "Token transfer failed");
        
        emit TokensDeposited(amount);
    }
    
    // 合约所有者直接转入代币（如果代币已经在所有者账户中）
    function ownerTransferTokens(uint256 amount) external onlyOwner {
        require(amount > 0, "Amount must be greater than 0");
        require(token.transfer(address(this), amount), "Token transfer failed");
        
        emit TokensDeposited(amount);
    }
    
    // 查询合约中的代币余额
    function getTokenBalance() external view returns (uint256) {
        return token.balanceOf(address(this));
    }
    
    // 查询合约中的ETH余额
    function getEthBalance() external view returns (uint256) {
        return address(this).balance;
    }
    
    // 获取代币合约地址
    function getTokenAddress() external view returns (address) {
        return address(token);
    }
    
    // 获取兑换率
    function getExchangeRate() external pure returns (uint256) {
        return EXCHANGE_RATE;
    }
    
    // 计算购买代币需要的ETH数量
    function calculateEthForTokens(uint256 tokenAmount) external pure returns (uint256) {
        return tokenAmount / EXCHANGE_RATE;
    }
    
    // 计算ETH可以购买的代币数量
    function calculateTokensForEth(uint256 ethAmount) external pure returns (uint256) {
        return ethAmount * EXCHANGE_RATE;
    }
    
    // 合约所有者提取ETH
    function withdrawEth(uint256 amount) external onlyOwner {
        require(amount <= address(this).balance, "Insufficient ETH balance");
        payable(owner).transfer(amount);
        
        emit EthWithdrawn(amount);
    }
    
    // 合约所有者提取代币
    function withdrawTokens(uint256 amount) external onlyOwner {
        require(amount <= token.balanceOf(address(this)), "Insufficient token balance");
        require(token.transfer(owner, amount), "Token transfer failed");
        
        emit TokensWithdrawn(amount);
    }
    
    // 合约所有者提取所有资金
    function withdrawAll() external onlyOwner {
        uint256 ethBalance = address(this).balance;
        uint256 tokenBalance = token.balanceOf(address(this));
        
        if (ethBalance > 0) {
            payable(owner).transfer(ethBalance);
            emit EthWithdrawn(ethBalance);
        }
        
        if (tokenBalance > 0) {
            require(token.transfer(owner, tokenBalance), "Token transfer failed");
            emit TokensWithdrawn(tokenBalance);
        }
    }
    
    // 允许合约接收ETH - 自动购买代币
    receive() external payable {
        _buyTokens();
    }
    
    // 备用函数 - 也是购买代币
    fallback() external payable {
        _buyTokens();
    }
}